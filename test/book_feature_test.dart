import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wordly/core/models/book_models.dart';
import 'package:wordly/core/services/book_api_service.dart';

void main() {
  test('Gutendex book JSON parsing prefers supported formats', () {
    final book = BookModel.fromMap({
      'id': 11,
      'title': 'Alice',
      'authors': [
        {'name': 'Lewis Carroll'},
      ],
      'languages': ['en'],
      'download_count': 123,
      'copyright': false,
      'formats': {
        'application/pdf': 'https://example.test/alice.pdf',
        'image/jpeg': 'https://example.test/alice.jpg',
      },
    });
    expect(book.id, 11);
    expect(book.authorLabel, 'Lewis Carroll');
    expect(book.pdfUrl, 'https://example.test/alice.pdf');
  });

  test('BookApiService parses search results and pagination', () async {
    final api = BookApiService(
      client: MockClient(
        (request) async => http.Response(
          jsonEncode({
            'count': 1,
            'next': 'https://gutendex.com/books?page=2',
            'results': [
              {
                'id': 11,
                'title': 'Alice',
                'authors': [],
                'languages': ['en'],
                'formats': {'text/plain': 'https://example.test/alice.txt'},
              },
            ],
          }),
          200,
        ),
      ),
    );
    final page = await api.search(query: 'alice');
    expect(page.books.single.title, 'Alice');
    expect(page.nextUrl, contains('page=2'));
    api.dispose();
  });

  test(
    'BookApiService handles empty results and failures explicitly',
    () async {
      final emptyApi = BookApiService(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({'count': 0, 'next': null, 'results': []}),
            200,
          ),
        ),
      );
      expect((await emptyApi.search()).books, isEmpty);
      emptyApi.dispose();

      final failingApi = BookApiService(
        client: MockClient((_) async => http.Response('offline', 503)),
      );
      expect(() => failingApi.search(), throwsException);
      failingApi.dispose();
    },
  );
}
