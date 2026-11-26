import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../../core/models/book_models.dart';
import '../../core/services/book_download_service.dart';
import 'book_reader_screen.dart';

class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({required this.book, super.key});
  final BookModel book;

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  final _downloadService = BookDownloadService();
  DownloadedBookModel? _downloaded;
  double? _progress;
  String? _error;
  bool _bookmarked = false;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final downloaded = await DatabaseHelper.instance.getDownloadedBook(
      widget.book.id,
    );
    final bookmarked = await DatabaseHelper.instance.isBookmarked(
      widget.book.id,
    );
    if (mounted) {
      setState(() {
        _downloaded = downloaded;
        _bookmarked = bookmarked;
      });
    }
  }

  Future<void> _download() async {
    setState(() {
      _progress = 0;
      _error = null;
    });
    try {
      final downloaded = await _downloadService.download(
        widget.book,
        onProgress: (value) {
          if (mounted) setState(() => _progress = value);
        },
      );
      await DatabaseHelper.instance.saveDownloadedBook(downloaded);
      if (mounted)
        setState(() {
          _downloaded = downloaded;
          _progress = null;
        });
    } catch (error) {
      if (mounted)
        setState(() {
          _error = 'ডাউনলোড ব্যর্থ হয়েছে: $error';
          _progress = null;
        });
    }
  }

  Future<void> _delete() async {
    final book = _downloaded;
    if (book == null) return;
    await _downloadService.delete(book);
    await DatabaseHelper.instance.deleteDownloadedBook(book.bookId);
    if (mounted) setState(() => _downloaded = null);
  }

  @override
  void dispose() {
    _downloadService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    return Scaffold(
      appBar: AppBar(title: const Text('Book Details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (book.coverUrl != null)
            Center(
              child: Image.network(
                book.coverUrl!,
                height: 220,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.menu_book, size: 100),
              ),
            ),
          const SizedBox(height: 16),
          Text(book.title, style: Theme.of(context).textTheme.headlineSmall),
          Text(
            book.authorLabel,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Text(book.summary.isEmpty ? 'No summary available.' : book.summary),
          const SizedBox(height: 12),
          Text('Subjects: ${book.subjects.join(', ')}'),
          Text('Bookshelves: ${book.bookshelves.join(', ')}'),
          Text('Language: ${book.languages.join(', ')}'),
          Text('Downloads: ${book.downloadCount}'),
          Text(
            'Copyright status: ${book.copyright == false ? 'Public domain in source metadata' : 'Verify before redistribution'}',
          ),
          const Text('Available format: PDF'),
          const Text('Only the real PDF URL returned by Gutendex is used.'),
          const SizedBox(height: 16),
          const Text('Source: Project Gutenberg'),
          Text('Original source: https://www.gutenberg.org/ebooks/${book.id}'),
          const Text(
            'Availability and copyright status may vary by country. Please verify the source license before redistribution.',
          ),
          const SizedBox(height: 16),
          if (_progress != null) LinearProgressIndicator(value: _progress),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (_downloaded != null) ...[
            OutlinedButton.icon(
              onPressed: () async {
                final next = !_bookmarked;
                await DatabaseHelper.instance.setBookmarked(book.id, next);
                if (mounted) setState(() => _bookmarked = next);
              },
              icon: Icon(_bookmarked ? Icons.bookmark : Icons.bookmark_outline),
              label: Text(_bookmarked ? 'Bookmarked' : 'Bookmark Book'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookReaderScreen(book: _downloaded!),
                ),
              ),
              icon: const Icon(Icons.menu_book),
              label: const Text('Read Offline • অফলাইনে পড়ুন'),
            ),
            OutlinedButton.icon(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete Download • ডাউনলোড মুছুন'),
            ),
          ] else
            FilledButton.icon(
              onPressed: _progress == null ? _download : null,
              icon: const Icon(Icons.download),
              label: const Text('Download for Offline Reading • ডাউনলোড'),
            ),
        ],
      ),
    );
  }
}
