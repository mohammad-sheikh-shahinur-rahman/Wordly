import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import '../models/ielts_book_model.dart';

class IeltsPdfDownloadService {
  IeltsPdfDownloadService({Dio? dio}) : _dio = dio ?? Dio();
  final Dio _dio;

  Future<String> download(IeltsBookModel book, {void Function(double)? onProgress}) async {
    if (!book.allowsDownload) throw StateError('This IELTS material is source-link only');
    final uri = Uri.tryParse(book.fileUrl);
    if (uri?.scheme != 'https' || uri?.host.isEmpty == true) throw const FormatException('Invalid PDF URL');
    final directory = await getApplicationDocumentsDirectory();
    final file = File(path.join(directory.path, 'wordly_ielts_${book.id}.pdf'));
    await _dio.download(
      book.fileUrl,
      file.path,
      options: Options(responseType: ResponseType.bytes, validateStatus: (status) => status == 200),
      onReceiveProgress: (received, total) {
        if (total > 0) onProgress?.call(received / total);
      },
    );
    final header = await file.openRead(0, 5).fold<List<int>>([], (bytes, chunk) => bytes..addAll(chunk));
    if (String.fromCharCodes(header) != '%PDF-') {
      await file.delete();
      throw const FormatException('Downloaded file is not a PDF');
    }
    onProgress?.call(1);
    return file.path;
  }

  Future<void> delete(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) await file.delete();
  }

  void dispose() => _dio.close(force: true);
}
