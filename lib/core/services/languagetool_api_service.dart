import 'dart:convert';
import 'package:http/http.dart' as http;

/// LanguageTool Public API — grammar, spelling, punctuation & style checking.
/// Docs / fair-use limits: https://dev.languagetool.org/public-http-api.html
///
/// Public API limits honoured by this service:
///  - ~20 requests per minute per IP  → enforced locally with a cooldown.
///  - 20 KB text per request          → text longer than that is truncated.
///
/// IMPORTANT: output is ADVISORY ONLY. Wordly's official mock exam scoring is
/// human/rubric validated — LanguageTool results never alter marks.
class LanguageToolApiService {
  LanguageToolApiService._internal();
  static final LanguageToolApiService instance = LanguageToolApiService._internal();

  static const _checkUrl = 'https://api.languagetool.org/v2/check';
  static const Duration _timeout = Duration(seconds: 20);
  static const int _maxTextBytes = 20000; // 20 KB request limit
  static const int _cooldownMs = 3500; // ~17 req/min safe, under the 20 limit

  DateTime _lastRequestAt = DateTime(0);
  bool _inFlight = false;

  /// Returns false when the request should be skipped (cooldown or in-flight).
  bool _canSendNow() {
    if (_inFlight) return false;
    final elapsed = DateTime.now().difference(_lastRequestAt).inMilliseconds;
    return elapsed >= _cooldownMs;
  }

  /// Checks text and returns a list of issues. Empty list can mean both
  /// "no issues found" and "network/offline/limit failure" (check [usedNetwork]).
  Future<LanguageToolResult> checkGrammar(String rawText, {String language = 'en-US'}) async {
    final text = rawText.trim();
    if (text.isEmpty) {
      return const LanguageToolResult(issues: [], usedNetwork: false, error: 'empty');
    }
    if (!_canSendNow()) {
      return const LanguageToolResult(issues: [], usedNetwork: false, error: 'cooldown');
    }

    _inFlight = true;
    _lastRequestAt = DateTime.now();
    try {
      // UTF-8 bytes may exceed 20 KB even under 20k chars — truncate by bytes.
      var safeText = text;
      while (utf8.encode(safeText).length > _maxTextBytes) {
        safeText = safeText.substring(0, safeText.length - 500);
      }

      final res = await http
          .post(
            Uri.parse(_checkUrl),
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
            body: {'text': safeText, 'language': language},
          )
          .timeout(_timeout);

      if (res.statusCode != 200) {
        return LanguageToolResult(issues: const [], usedNetwork: true, error: 'http_${res.statusCode}');
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        return const LanguageToolResult(issues: [], usedNetwork: true, error: 'bad_body');
      }

      final matches = decoded['matches'];
      final issues = <GrammarIssue>[];
      if (matches is List) {
        for (final m in matches) {
          if (m is! Map<String, dynamic>) continue;
          final issue = GrammarIssue.fromMap(m);
          if (issue.message.isNotEmpty) issues.add(issue);
        }
      }
      return LanguageToolResult(issues: issues, usedNetwork: true);
    } catch (_) {
      return const LanguageToolResult(issues: [], usedNetwork: true, error: 'network');
    } finally {
      _inFlight = false;
    }
  }
}

class LanguageToolResult {
  final List<GrammarIssue> issues;
  final bool usedNetwork;
  final String? error;

  const LanguageToolResult({required this.issues, required this.usedNetwork, this.error});
}

class GrammarIssue {
  final int offset;
  final int length;
  final String message; // English explanation shown to user
  final String issueType; // spelling / grammar / punctuation / style / typos / other
  final List<String> replacements;

  const GrammarIssue({
    required this.offset,
    required this.length,
    required this.message,
    required this.issueType,
    required this.replacements,
  });

  factory GrammarIssue.fromMap(Map<String, dynamic> map) {
    final replacements = <String>[];
    final rawRepl = map['replacements'];
    if (rawRepl is List) {
      for (final r in rawRepl.take(5)) {
        if (r is Map<String, dynamic> && r['value'] != null) {
          replacements.add(r['value'].toString());
        }
      }
    }

    return GrammarIssue(
      offset: (map['offset'] is num) ? (map['offset'] as num).toInt() : 0,
      length: (map['length'] is num) ? (map['length'] as num).toInt() : 0,
      message: (map['message'] ?? '').toString(),
      issueType: (map['type']?['typeName'] ?? map['issueType'] ?? 'other').toString().toLowerCase(),
      replacements: replacements,
    );
  }

  /// Bengali category label for UI rendering (Wordly is Bengali-first).
  String get labelBn {
    switch (issueType) {
      case 'spelling':
      case 'typo':
      case 'misspelling':
        return 'বানান';
      case 'grammar':
        return 'ব্যাকরণ';
      case 'punctuation':
        return 'যতিচিহ্ন';
      case 'style':
        return 'স্টাইল';
      case 'inconsistency':
        return 'অসঙ্গতি';
      case 'wordiness':
        return 'শব্দ-খুন'
            'সুলতানি (অতিরিক্ত শব্দ)';
      case 'locale-politeness':
        return 'ভদ্রতা';
      case 'casual':
        return 'অনানুষ্ঠানিক ভঙ্গি';
      default:
        return 'অন্যান্য';
    }
  }
}
