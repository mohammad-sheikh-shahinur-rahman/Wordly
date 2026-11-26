import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book_models.dart';

class BookApiService {
  BookApiService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static const _baseUrl = 'https://gutendex.com/books/';

  Future<BookSearchPage> search({String query = '', String? nextUrl}) async {
    final uri = Uri.parse(nextUrl ?? _baseUrl).replace(
      queryParameters: nextUrl == null
          ? {
              'languages': 'en',
              'copyright': 'false',
              'mime_type': 'application/pdf',
              'sort': 'popular',
              if (query.trim().isNotEmpty) 'search': query.trim(),
            }
          : null,
    );
    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200)
      throw Exception('Gutendex returned ${response.statusCode}');
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map)
      throw const FormatException('Invalid Gutendex response');
    final results = decoded['results'];
    return BookSearchPage(
      books: results is List
          ? results
                .whereType<Map>()
                .map(
                  (item) => BookModel.fromMap(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
      nextUrl: decoded['next']?.toString(),
    );
  }

  Future<BookModel> getBook(int id) async {
    final response = await _client
        .get(Uri.parse('$_baseUrl$id'))
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200)
      throw Exception('Book unavailable (${response.statusCode})');
    final book = BookModel.fromMap(
      Map<String, dynamic>.from(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map,
      ),
    );
    if (book.pdfUrl == null) {
      throw const FormatException(
        'Gutendex book does not contain application/pdf',
      );
    }
    return book;
  }

  void dispose() => _client.close();
}
