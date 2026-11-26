import 'datamuse_api_service.dart';

/// Single entry-point for word-relation lookups (synonyms, antonyms, related
/// words, spelling suggestions) anywhere in the app.
///
/// WHY THIS WRAPPER EXISTS: the current provider is the Datamuse API, which
/// works keyless today but REQUIRES an API key from 1 February 2027 (per
/// Datamuse's official notice). All Datamuse calls must flow through this
/// class — never call DatamuseApiService directly from UI code — so the
/// future migration (API key, or a different provider entirely) happens in
/// exactly one file without touching any screen.
class WordRelationService {
  WordRelationService._internal();
  static final WordRelationService instance = WordRelationService._internal();

  /// Words with similar meaning — the core IELTS/Writing paraphrase aid.
  Future<List<String>> getSynonyms(String word) async {
    final res = await DatamuseApiService.instance.getSynonyms(word);
    return res.map((w) => w.word).toList();
  }

  /// Opposite-meaning words.
  Future<List<String>> getAntonyms(String word) async {
    final res = await DatamuseApiService.instance.getAntonyms(word);
    return res.map((w) => w.word).toList();
  }

  /// Associated/triggered words — collocation and topic exploration.
  Future<List<String>> getRelatedWords(String word) async {
    final res = await DatamuseApiService.instance.getRelatedWords(word);
    return res.map((w) => w.word).toList();
  }

  /// Spelling correction / word completion suggestions.
  Future<List<String>> getSpellingSuggestions(String word) async {
    final res = await DatamuseApiService.instance.getSpellingSuggestions(word);
    return res.map((w) => w.word).toList();
  }

  /// Fetch all supported relations through the same provider boundary.
  Future<DatamuseBundle> getBundle(String word) async {
    final results = await Future.wait([
      getSynonyms(word),
      getAntonyms(word),
      getRelatedWords(word),
      getSpellingSuggestions(word),
    ]);

    return DatamuseBundle(
      synonyms: results[0]
          .map((value) => DatamuseWord(word: value, score: 0, numSyllables: 0))
          .toList(),
      antonyms: results[1]
          .map((value) => DatamuseWord(word: value, score: 0, numSyllables: 0))
          .toList(),
      related: results[2]
          .map((value) => DatamuseWord(word: value, score: 0, numSyllables: 0))
          .toList(),
      spellingSuggestions: results[3]
          .map((value) => DatamuseWord(word: value, score: 0, numSyllables: 0))
          .toList(),
    );
  }
}
