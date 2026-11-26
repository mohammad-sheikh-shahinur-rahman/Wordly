import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book_models.dart';
import 'book_api_service.dart';

class BookRepository {
  BookRepository({BookApiService? api}) : _api = api ?? BookApiService();
  final BookApiService _api;
  static const _cacheKey = 'digital-library.book-search-cache';

  Future<BookSearchPage> search({String query = '', String? nextUrl}) async {
    if (nextUrl != null) return _api.search(nextUrl: nextUrl);
    try {
      final page = await _api.search(query: query);
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        _cacheKey,
        jsonEncode({
          'query': query,
          'next': page.nextUrl,
          'books': page.books.map((book) => book.toCacheMap()).toList(),
        }),
      );
      return page;
    } catch (error) {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(_cacheKey);
      if (raw == null) rethrow;
      final cached = jsonDecode(raw);
      if (cached is! Map || cached['books'] is! List) rethrow;
      return BookSearchPage(
        books: (cached['books'] as List)
            .whereType<Map>()
            .map((item) => BookModel.fromMap(Map<String, dynamic>.from(item)))
            .where((book) => book.pdfUrl != null)
            .toList(),
        nextUrl: cached['next']?.toString(),
      );
    }
  }

  Future<BookModel> getBook(int id) => _api.getBook(id);

  void dispose() => _api.dispose();
}
