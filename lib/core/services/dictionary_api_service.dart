import 'dart:convert';
import 'package:http/http.dart' as http;

/// FREE Dictionary API (dictionaryapi.dev) — no API key required.
/// Docs: https://dictionaryapi.dev/
/// Fetches definitions, phonetics, example sentences and pronunciation audio
/// for vocabulary enrichment. All responses are optional online extras —
/// the app stays fully offline-first when this fails.
class DictionaryApiService {
  DictionaryApiService._internal();
  static final DictionaryApiService instance = DictionaryApiService._internal();

  static const _baseUrl = 'https://api.dictionaryapi.dev/api/v2/entries/en';
  static const Duration _timeout = Duration(seconds: 10);

  /// Fetches a single-word entry. Returns null when the word is unknown
  /// (404) or the network fails — callers must treat this as optional data.
  Future<DictionaryEntry?> fetchWord(String wordRaw) async {
    final word = wordRaw.trim();
    if (word.isEmpty) return null;
    try {
      final uri = Uri.parse('$_baseUrl/${Uri.encodeComponent(word)}');
      final res = await http.get(uri, headers: {'Accept': 'application/json'}).timeout(_timeout);
      if (res.statusCode != 200) return null;

      final body = jsonDecode(utf8.decode(res.bodyBytes));
      if (body is! List || body.isEmpty) return null;

      for (final rawEntry in body) {
        if (rawEntry is! Map<String, dynamic>) continue;
        final entry = DictionaryEntry.fromApiMap(rawEntry, requestedWord: word);
        if (entry.meanings.isNotEmpty || entry.phonetic.isNotEmpty) return entry;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}

class DictionaryEntry {
  final String word;
  final String phonetic;
  final String audioUrl;
  final List<DictionaryPhonetic> phonetics;
  final List<DictionaryMeaning> meanings;

  const DictionaryEntry({
    required this.word,
    required this.phonetic,
    required this.audioUrl,
    required this.phonetics,
    required this.meanings,
  });

  factory DictionaryEntry.fromApiMap(
    Map<String, dynamic> map, {
    String? requestedWord,
  }) {
    final phonetics = <DictionaryPhonetic>[];
    final rawPhonetics = map['phonetics'];
    if (rawPhonetics is List) {
      for (final p in rawPhonetics) {
        if (p is Map<String, dynamic>) phonetics.add(DictionaryPhonetic.fromMap(p));
      }
    }

    // First audio URL found across phonetics (API surface quirk: audio sometimes at root)
    String audio = '';
    for (final p in phonetics) {
      if (p.audio.trim().isNotEmpty) {
        audio = p.audio.trim();
        break;
      }
    }

    final meanings = <DictionaryMeaning>[];
    final rawMeanings = map['meanings'];
    if (rawMeanings is List) {
      for (final m in rawMeanings) {
        if (m is Map<String, dynamic>) meanings.add(DictionaryMeaning.fromMap(m));
      }
    }

    return DictionaryEntry(
      word: (map['word'] ?? requestedWord ?? '').toString(),
      phonetic: (map['phonetic'] ?? '').toString(),
      audioUrl: audio,
      phonetics: phonetics,
      meanings: meanings,
    );
  }
}

class DictionaryPhonetic {
  final String text;
  final String audio;
  const DictionaryPhonetic({required this.text, required this.audio});

  factory DictionaryPhonetic.fromMap(Map<String, dynamic> map) {
    return DictionaryPhonetic(
      text: (map['text'] ?? '').toString(),
      audio: (map['audio'] ?? '').toString(),
    );
  }
}

class DictionaryMeaning {
  final String partOfSpeech;
  final List<DictionaryDefinition> definitions;
  final List<String> synonyms;
  final List<String> antonyms;

  const DictionaryMeaning({
    required this.partOfSpeech,
    required this.definitions,
    required this.synonyms,
    required this.antonyms,
  });

  factory DictionaryMeaning.fromMap(Map<String, dynamic> map) {
    final definitions = <DictionaryDefinition>[];
    final rawDefs = map['definitions'];
    if (rawDefs is List) {
      for (final d in rawDefs.take(10)) {
        if (d is Map<String, dynamic>) definitions.add(DictionaryDefinition.fromMap(d));
      }
    }

    return DictionaryMeaning(
      partOfSpeech: (map['partOfSpeech'] ?? '').toString(),
      definitions: definitions,
      synonyms: toStringList(map['synonyms']),
      antonyms: toStringList(map['antonyms']),
    );
  }

  static List<String> toStringList(Object? raw) {
    if (raw is List) return raw.map((e) => e.toString()).take(10).toList();
    return const [];
  }
}

class DictionaryDefinition {
  final String definition;
  final String example;
  const DictionaryDefinition({required this.definition, required this.example});

  factory DictionaryDefinition.fromMap(Map<String, dynamic> map) {
    return DictionaryDefinition(
      definition: (map['definition'] ?? '').toString(),
      example: (map['example'] ?? '').toString(),
    );
  }
}
