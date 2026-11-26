import 'dart:convert';
import 'package:http/http.dart' as http;

/// Datamuse API — synonyms, antonyms, related words and spelling suggestions.
/// Docs: https://www.datamuse.com/api/
///
/// NOTE: The public API currently works without a key; per Datamuse's
/// announcement, an API key becomes REQUIRED from 1 February 2027.
/// Set [DatamuseApiService.apiKey] once keys are issued — the service will
/// automatically append it to every request.
class DatamuseApiService {
  DatamuseApiService._internal();
  static final DatamuseApiService instance = DatamuseApiService._internal();

  /// Empty for now (free-tier, keyless). Fill this in before 1 Feb 2027.
  static String apiKey = '';

  static const _baseUrl = 'https://api.datamuse.com';
  static const Duration _timeout = Duration(seconds: 10);

  Future<List<DatamuseWord>> _query(Map<String, String> params) async {
    try {
      final query = <String, String>{...params, 'max': '15'};
      if (apiKey.isNotEmpty) query['key'] = apiKey;
      final uri = Uri.parse(_baseUrl).replace(path: '/words', queryParameters: query);
      final res = await http.get(uri, headers: {'Accept': 'application/json'}).timeout(_timeout);
      if (res.statusCode != 200) return const [];

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map((m) => DatamuseWord.fromMap(m))
          .where((w) => w.word.trim().isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// rel_syn — words with similar meaning (IELTS Writing paraphrase aid)
  Future<List<DatamuseWord>> getSynonyms(String word) =>
      _query({'rel_syn': word.trim()});

  /// rel_ant — opposite meaning words
  Future<List<DatamuseWord>> getAntonyms(String word) =>
      _query({'rel_ant': word.trim()});

  /// rel_trg — triggered/associated words (collocation & topic exploration)
  Future<List<DatamuseWord>> getRelatedWords(String word) =>
      _query({'rel_trg': word.trim()});

  /// sp param — spelling correction / word completion suggestions
  Future<List<DatamuseWord>> getSpellingSuggestions(String word) =>
      _query({'sp': word.trim()});

  /// Convenience: fetch synonyms + related words + antonyms in one call round.
  Future<DatamuseBundle> getBundle(String word) async {
    final syn = getSynonyms(word);
    final ant = getAntonyms(word);
    final rel = getRelatedWords(word);
    final spelling = getSpellingSuggestions(word);
    final results = await Future.wait([syn, ant, rel, spelling]);
    return DatamuseBundle(
      synonyms: results[0],
      antonyms: results[1],
      related: results[2],
      spellingSuggestions: results[3],
    );
  }
}

class DatamuseBundle {
  final List<DatamuseWord> synonyms;
  final List<DatamuseWord> antonyms;
  final List<DatamuseWord> related;
  final List<DatamuseWord> spellingSuggestions;

  const DatamuseBundle({
    required this.synonyms,
    required this.antonyms,
    required this.related,
    required this.spellingSuggestions,
  });
}

class DatamuseWord {
  final String word;
  final int score;
  final int numSyllables;

  const DatamuseWord({
    required this.word,
    required this.score,
    required this.numSyllables,
  });

  factory DatamuseWord.fromMap(Map<String, dynamic> map) {
    return DatamuseWord(
      word: (map['word'] ?? '').toString(),
      score: (map['score'] is num) ? (map['score'] as num).toInt() : 0,
      numSyllables: (map['numSyllables'] is num) ? (map['numSyllables'] as num).toInt() : 0,
    );
  }
}
