import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

enum ContentPackStatus { notDownloaded, downloading, downloaded, failed }

class ContentPackMetadata {
  final String packId;
  final String title;
  final String level;
  final int version;
  final int sizeBytes;
  final int questionCount;
  final String? downloadUrl;

  const ContentPackMetadata({
    required this.packId,
    required this.title,
    required this.level,
    required this.version,
    required this.sizeBytes,
    required this.questionCount,
    this.downloadUrl,
  });
}

class ContentPackState {
  final ContentPackMetadata metadata;
  final ContentPackStatus status;
  final int downloadedBytes;
  final String? error;

  const ContentPackState({
    required this.metadata,
    required this.status,
    this.downloadedBytes = 0,
    this.error,
  });

  double get progress => metadata.sizeBytes <= 0
      ? 0
      : (downloadedBytes / metadata.sizeBytes).clamp(0, 1);
}

class ContentPackService {
  final http.Client _client;
  final Future<String> Function() _directoryProvider;

  ContentPackService({
    http.Client? client,
    Future<String> Function()? directoryProvider,
  }) : _client = client ?? http.Client(),
       _directoryProvider = directoryProvider ?? _defaultDirectory;

  static Future<String> _defaultDirectory() async {
    final directory = await getDatabasesPath();
    return path.join(directory, 'content_packs');
  }

  static const _bundleBase = 'assets/content/packs/';

  /// True when a bundled copy of this pack ships with the app APK
  /// (assets/content/packs/<packId>.json) — enables fully offline install.
  Future<bool> hasBundle(String packId) async {
    try {
      await rootBundle.loadString('$_bundleBase$packId.json');
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Installs the bundled copy of a pack: copies the asset into the packs
  /// directory and records its version. Returns the decoded pack JSON so the
  /// caller can hand it to DatabaseHelper.installContentPack.
  Future<Map<String, dynamic>> installBundle(
    ContentPackMetadata metadata,
  ) async {
    final raw = await rootBundle.loadString('$_bundleBase${metadata.packId}.json');
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid bundled pack JSON');
    }
    final directory = await _directoryProvider();
    await Directory(directory).create(recursive: true);
    await File(
      path.join(directory, '${metadata.packId}.json'),
    ).writeAsString(raw, flush: true);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(
      'pack.${metadata.packId}.version',
      metadata.version,
    );
    return decoded;
  }

  Future<ContentPackState> getState(ContentPackMetadata metadata) async {
    final preferences = await SharedPreferences.getInstance();
    final directory = await _directoryProvider();
    final file = File(path.join(directory, '${metadata.packId}.json'));
    final storedVersion = preferences.getInt('pack.${metadata.packId}.version');
    final downloaded =
        file.existsSync() &&
        storedVersion == metadata.version &&
        (metadata.sizeBytes <= 0 || file.lengthSync() == metadata.sizeBytes);
    if (downloaded) {
      return ContentPackState(
        metadata: metadata,
        status: ContentPackStatus.downloaded,
        downloadedBytes: file.lengthSync(),
      );
    }
    return ContentPackState(
      metadata: metadata,
      status: ContentPackStatus.notDownloaded,
      downloadedBytes: file.existsSync() ? file.lengthSync() : 0,
    );
  }

  Future<ContentPackState> download(
    ContentPackMetadata metadata, {
    int maxRetries = 3,
  }) async {
    final url = metadata.downloadUrl;
    if (url == null || url.trim().isEmpty) {
      throw StateError('No download URL configured for ${metadata.packId}');
    }

    final directory = await _directoryProvider();
    await Directory(directory).create(recursive: true);
    final file = File(path.join(directory, '${metadata.packId}.json'));
    var existingBytes = file.existsSync() ? file.lengthSync() : 0;
    var lastError = 'Download failed';

    for (var attempt = 0; attempt < maxRetries; attempt++) {
      try {
        final headers = <String, String>{'Accept': 'application/json'};
        if (existingBytes > 0) headers['Range'] = 'bytes=$existingBytes-';
        final response = await _client
            .send(http.Request('GET', Uri.parse(url))..headers.addAll(headers))
            .timeout(const Duration(seconds: 30));
        if (response.statusCode != 200 && response.statusCode != 206) {
          throw HttpException('Pack server returned ${response.statusCode}');
        }

        final supportsResume = response.statusCode == 206 && existingBytes > 0;
        final sink = file.openWrite(
          mode: supportsResume ? FileMode.append : FileMode.write,
        );
        if (!supportsResume) existingBytes = 0;
        await response.stream.pipe(sink);
        final actualBytes = file.lengthSync();
        if (metadata.sizeBytes > 0 && actualBytes != metadata.sizeBytes) {
          throw const FormatException(
            'Downloaded pack size does not match metadata',
          );
        }
        final bytes = await file.readAsBytes();
        final decoded = jsonDecode(utf8.decode(bytes));
        if (decoded is! Map && decoded is! List) {
          throw const FormatException('Downloaded pack must contain JSON data');
        }
        final preferences = await SharedPreferences.getInstance();
        await preferences.setInt(
          'pack.${metadata.packId}.version',
          metadata.version,
        );
        return ContentPackState(
          metadata: metadata,
          status: ContentPackStatus.downloaded,
          downloadedBytes: actualBytes,
        );
      } catch (error) {
        lastError = error.toString();
        existingBytes = file.existsSync() ? file.lengthSync() : 0;
        if (attempt + 1 < maxRetries) {
          await Future<void>.delayed(
            Duration(milliseconds: 250 * (attempt + 1)),
          );
        }
      }
    }

    return ContentPackState(
      metadata: metadata,
      status: ContentPackStatus.failed,
      downloadedBytes: existingBytes,
      error: lastError,
    );
  }

  Future<Uint8List> read(ContentPackMetadata metadata) async {
    final state = await getState(metadata);
    if (state.status != ContentPackStatus.downloaded) {
      throw StateError('Pack ${metadata.packId} is not downloaded');
    }
    final directory = await _directoryProvider();
    return File(path.join(directory, '${metadata.packId}.json')).readAsBytes();
  }

  void dispose() => _client.close();
}

class ContentValidationReport {
  final List<String> issues;

  const ContentValidationReport(this.issues);

  bool get isValid => issues.isEmpty;
}

class ContentValidationService {
  const ContentValidationService();

  ContentValidationReport validateQuestionPack(Map<String, dynamic> pack) {
    final issues = <String>[];
    final questions = pack['questions'];
    if (questions is! List || questions.isEmpty) {
      return const ContentValidationReport(['Pack must contain questions']);
    }
    final ids = <String>{};
    final prompts = <String>{};
    for (var index = 0; index < questions.length; index++) {
      final raw = questions[index];
      if (raw is! Map) {
        issues.add('Question $index is not an object');
        continue;
      }
      final question = Map<String, dynamic>.from(raw);
      final id = question['id']?.toString() ?? '';
      final prompt = question['promptEn']?.toString().trim() ?? '';
      final options = question['options'] is List
          ? (question['options'] as List)
                .map((value) => value.toString())
                .toList()
          : const <String>[];
      if (id.isEmpty || !ids.add(id)) {
        issues.add('Duplicate or missing ID at $index');
      }
      if (prompt.isEmpty || !prompts.add(prompt.toLowerCase())) {
        issues.add('Duplicate or missing prompt at $id');
      }
      if (options.length < 2 ||
          options.map((value) => value.trim().toLowerCase()).toSet().length !=
              options.length) {
        issues.add('Invalid options at $id');
      }
      if (!options.contains(question['correctAnswer']?.toString())) {
        issues.add('Correct answer is not an option at $id');
      }
      if ((question['explanationEn']?.toString().trim() ?? '').isEmpty ||
          (question['explanationBn']?.toString().trim() ?? '').isEmpty) {
        issues.add('Missing bilingual explanation at $id');
      }
    }
    return ContentValidationReport(issues);
  }
}
