import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ielts_book_model.dart';

class IeltsCatalogService {
  IeltsCatalogService({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = (baseUrl ?? const String.fromEnvironment('WORDLY_API_BASE_URL')).trim();

  final http.Client _client;
  final String _baseUrl;
  static const _cacheKey = 'ielts.catalog.cache.v1';

  bool get isConfigured => _baseUrl.isNotEmpty;

  Future<List<IeltsBookModel>> fetchCatalog({
    String? testType,
    String? skill,
    String? level,
  }) async {
    if (!isConfigured) {
      throw StateError('IELTS catalog backend is not configured');
    }
    final uri = Uri.parse('$_baseUrl/api/v1/ielts-books').replace(
      queryParameters: {
        if (testType != null && testType.isNotEmpty) 'testType': testType,
        if (skill != null && skill.isNotEmpty) 'skill': skill,
        if (level != null && level.isNotEmpty) 'level': level,
      },
    );
    try {
      final response = await _client.get(uri, headers: {'Accept': 'application/json'}).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) throw Exception('IELTS catalog returned ${response.statusCode}');
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final rawItems = decoded is List ? decoded : decoded is Map ? (decoded['items'] ?? decoded['results']) : null;
      if (rawItems is! List) throw const FormatException('Invalid IELTS catalog response');
      final books = <IeltsBookModel>[];
      for (final item in rawItems) {
        if (item is Map) {
          try {
            books.add(IeltsBookModel.fromMap(Map<String, dynamic>.from(item)));
          } on FormatException {
            continue;
          }
        }
      }
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_cacheKey, jsonEncode(rawItems));
      return books;
    } catch (error) {
      final preferences = await SharedPreferences.getInstance();
      final cached = preferences.getString(_cacheKey);
      if (cached == null) rethrow;
      final rawItems = jsonDecode(cached);
      if (rawItems is! List) rethrow;
      return rawItems.whereType<Map>().map((item) {
        try {
          return IeltsBookModel.fromMap(Map<String, dynamic>.from(item));
        } on FormatException {
          return null;
        }
      }).whereType<IeltsBookModel>().toList();
    }
  }

  Future<IeltsBookModel> getBook(String id) async {
    if (!isConfigured) throw StateError('IELTS catalog backend is not configured');
    final response = await _client.get(Uri.parse('$_baseUrl/api/v1/ielts-books/${Uri.encodeComponent(id)}')).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) throw Exception('IELTS book returned ${response.statusCode}');
    return IeltsBookModel.fromMap(Map<String, dynamic>.from(jsonDecode(utf8.decode(response.bodyBytes)) as Map));
  }

  void dispose() => _client.close();
}
