import 'dart:io';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../../core/database/database_helper.dart';
import '../../core/models/book_models.dart';

class BookReaderScreen extends StatefulWidget {
  const BookReaderScreen({required this.book, super.key});
  final DownloadedBookModel book;

  @override
  State<BookReaderScreen> createState() => _BookReaderScreenState();
}

class _BookReaderScreenState extends State<BookReaderScreen> {
  final _pdfController = PdfViewerController();
  bool _missing = false;

  @override
  void initState() {
    super.initState();
    _checkFile();
  }

  Future<void> _checkFile() async {
    final exists = await File(widget.book.localFilePath).exists();
    if (mounted) setState(() => _missing = !exists);
  }

  Future<void> _markFinished() async {
    await DatabaseHelper.instance.updateBookReadingProgress(
      widget.book.bookId,
      position: _pdfController.pageNumber,
      finished: true,
    );
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Book marked as finished')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_missing) {
      return Scaffold(
        appBar: AppBar(title: const Text('PDF Reader')),
        body: const Center(child: Text('Downloaded PDF file is missing.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.book.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Mark as finished',
            onPressed: _markFinished,
            icon: const Icon(Icons.check_circle_outline),
          ),
        ],
      ),
      body: SfPdfViewer.file(
        File(widget.book.localFilePath),
        controller: _pdfController,
        onPageChanged: (details) {
          DatabaseHelper.instance.updateBookReadingProgress(
            widget.book.bookId,
            position: details.newPageNumber,
          );
        },
      ),
    );
  }
}
