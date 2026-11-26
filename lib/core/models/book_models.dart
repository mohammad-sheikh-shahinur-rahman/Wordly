class BookModel {
  final int id;
  final String title;
  final List<String> authors;
  final String? coverUrl;
  final String summary;
  final List<String> subjects;
  final List<String> bookshelves;
  final List<String> languages;
  final int downloadCount;
  final bool? copyright;
  final String? pdfUrl;

  const BookModel({
    required this.id,
    required this.title,
    required this.authors,
    required this.coverUrl,
    required this.summary,
    required this.subjects,
    required this.bookshelves,
    required this.languages,
    required this.downloadCount,
    required this.copyright,
    required this.pdfUrl,
  });

  factory BookModel.fromMap(Map<String, dynamic> map) {
    final formats = <String, String>{};
    final rawFormats = map['formats'];
    if (rawFormats is Map) {
      for (final entry in rawFormats.entries) {
        if (entry.key is String && entry.value is String) {
          formats[entry.key as String] = entry.value as String;
        }
      }
    }
    final rawAuthors = map['authors'];
    final authors = rawAuthors is List
        ? rawAuthors
              .whereType<Map>()
              .map((a) => (a['name'] ?? '').toString())
              .where((n) => n.isNotEmpty)
              .toList()
        : <String>[];
    final pdfUrl = (formats['application/pdf'] ?? '').trim();
    return BookModel(
      id: (map['id'] as num?)?.toInt() ?? 0,
      title: (map['title'] ?? 'Untitled book').toString(),
      authors: authors,
      coverUrl: _firstFormat(formats, const ['image/jpeg', 'image/png']),
      summary: (map['description'] ?? '').toString(),
      subjects: _stringList(map['subjects']),
      bookshelves: _stringList(map['bookshelves']),
      languages: _stringList(map['languages']),
      downloadCount: (map['download_count'] as num?)?.toInt() ?? 0,
      copyright: map['copyright'] is bool ? map['copyright'] as bool : null,
      pdfUrl: pdfUrl.isEmpty ? null : pdfUrl,
    );
  }

  String get authorLabel =>
      authors.isEmpty ? 'Unknown author' : authors.join(', ');

  Map<String, dynamic> toCacheMap() => {
    'id': id,
    'title': title,
    'authors': authors.map((name) => {'name': name}).toList(),
    'description': summary,
    'subjects': subjects,
    'bookshelves': bookshelves,
    'languages': languages,
    'download_count': downloadCount,
    'copyright': copyright,
    'pdf_url': pdfUrl,
  };

  static String? _firstFormat(Map<String, String> formats, List<String> types) {
    for (final type in types) {
      String? url;
      for (final key in formats.keys) {
        if (key.toLowerCase().startsWith(type)) {
          url = formats[key];
          break;
        }
      }
      if (url != null && url.isNotEmpty && !url.contains('zip')) return url;
    }
    return null;
  }

  static List<String> _stringList(Object? value) => value is List
      ? value
            .map((item) => item.toString())
            .where((item) => item.isNotEmpty)
            .toList()
      : <String>[];
}

class BookSearchPage {
  final List<BookModel> books;
  final String? nextUrl;

  const BookSearchPage({required this.books, required this.nextUrl});
}

class DownloadedBookModel {
  final int bookId;
  final String title;
  final String authors;
  final String? coverUrl;
  final String localFilePath;
  final String pdfUrl;
  final String downloadStatus;
  final double downloadProgress;
  final DateTime downloadedAt;
  final int lastReadPosition;
  final bool isFinished;

  const DownloadedBookModel({
    required this.bookId,
    required this.title,
    required this.authors,
    required this.coverUrl,
    required this.localFilePath,
    required this.pdfUrl,
    required this.downloadStatus,
    required this.downloadProgress,
    required this.downloadedAt,
    required this.lastReadPosition,
    required this.isFinished,
  });

  factory DownloadedBookModel.fromMap(Map<String, dynamic> map) =>
      DownloadedBookModel(
        bookId: (map['gutendexBookId'] as num).toInt(),
        title: map['title']?.toString() ?? '',
        authors: map['authors']?.toString() ?? '',
        coverUrl: map['coverUrl']?.toString(),
        localFilePath: map['localFilePath']?.toString() ?? '',
        pdfUrl: map['pdfUrl']?.toString() ?? '',
        downloadStatus: map['downloadStatus']?.toString() ?? 'downloaded',
        downloadProgress: (map['downloadProgress'] as num?)?.toDouble() ?? 1,
        downloadedAt:
            DateTime.tryParse(map['downloadedAt']?.toString() ?? '') ??
            DateTime.now(),
        lastReadPosition: (map['lastReadPosition'] as num?)?.toInt() ?? 0,
        isFinished: (map['isFinished'] as int? ?? 0) == 1,
      );

  Map<String, dynamic> toMap() => {
    'gutendexBookId': bookId,
    'title': title,
    'authors': authors,
    'coverUrl': coverUrl,
    'localFilePath': localFilePath,
    'pdfUrl': pdfUrl,
    'downloadStatus': downloadStatus,
    'downloadProgress': downloadProgress,
    'downloadedAt': downloadedAt.toIso8601String(),
    'lastReadPosition': lastReadPosition,
    'isFinished': isFinished ? 1 : 0,
  };
}
