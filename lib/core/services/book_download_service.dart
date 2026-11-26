import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import '../models/book_models.dart';

class BookDownloadService {
  BookDownloadService({Dio? client}) : _client = client ?? Dio();
  final Dio _client;

  Future<DownloadedBookModel> download(
    BookModel book, {
    void Function(double progress)? onProgress,
  }) async {
    final url = book.pdfUrl;
    if (url == null || url.isEmpty) {
      throw StateError('This book has no application/pdf URL');
    }
    final directory = await getApplicationDocumentsDirectory();
    final file = File(path.join(directory.path, 'wordly_book_${book.id}.pdf'));
    await _client.download(
      url,
      file.path,
      options: Options(
        responseType: ResponseType.bytes,
        validateStatus: (status) => status == 200,
      ),
      onReceiveProgress: (received, total) {
        if (total > 0) onProgress?.call(received / total);
      },
    );
    onProgress?.call(1);
    return DownloadedBookModel(
      bookId: book.id,
      title: book.title,
      authors: book.authorLabel,
      coverUrl: book.coverUrl,
      localFilePath: file.path,
      pdfUrl: url,
      downloadStatus: 'downloaded',
      downloadProgress: 1,
      downloadedAt: DateTime.now(),
      lastReadPosition: 0,
      isFinished: false,
    );
  }

  Future<void> delete(DownloadedBookModel book) async {
    final file = File(book.localFilePath);
    if (await file.exists()) await file.delete();
  }

  void dispose() => _client.close(force: true);
}
