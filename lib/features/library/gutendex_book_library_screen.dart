import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/database/database_helper.dart';
import '../../core/models/book_models.dart';
import '../../core/services/book_repository.dart';
import 'book_details_screen.dart';
import 'book_reader_screen.dart';

class GutendexBookLibraryScreen extends StatefulWidget {
  const GutendexBookLibraryScreen({super.key});

  @override
  State<GutendexBookLibraryScreen> createState() =>
      _GutendexBookLibraryScreenState();
}

class _GutendexBookLibraryScreenState extends State<GutendexBookLibraryScreen> {
  final _searchController = TextEditingController();
  final _repository = BookRepository();
  final _categories = const [
    'Popular',
    'Children’s Literature',
    'Classic',
    'Short Stories',
    'Poetry',
    'Drama',
    'Easy English',
  ];
  List<BookModel> _books = [];
  List<DownloadedBookModel> _downloaded = [];
  String? _nextUrl;
  String? _error;
  bool _loading = true;
  bool _loadingMore = false;
  bool _showDownloaded = false;

  @override
  void initState() {
    super.initState();
    _loadBooks();
    _loadDownloaded();
  }

  Future<void> _loadDownloaded() async {
    final books = await DatabaseHelper.instance.getDownloadedBooks();
    if (mounted) setState(() => _downloaded = books);
  }

  Future<void> _loadBooks({String? query}) async {
    setState(() {
      _loading = true;
      _error = null;
      _nextUrl = null;
    });
    try {
      final page = await _repository.search(
        query: query ?? _searchController.text,
      );
      if (mounted)
        setState(() {
          _books = page.books;
          _nextUrl = page.nextUrl;
          _loading = false;
        });
    } catch (error) {
      if (mounted)
        setState(() {
          _error = 'বই লোড করা যায়নি। ইন্টারনেট সংযোগ পরীক্ষা করুন।';
          _loading = false;
        });
    }
  }

  Future<void> _loadMore() async {
    final next = _nextUrl;
    if (next == null || _loadingMore) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _repository.search(nextUrl: next);
      if (mounted)
        setState(() {
          _books.addAll(page.books);
          _nextUrl = page.nextUrl;
          _loadingMore = false;
        });
    } catch (_) {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  String _categoryQuery(String category) =>
      category == 'Easy English' ? 'easy reader' : category;

  @override
  void dispose() {
    _searchController.dispose();
    _repository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayed = _showDownloaded ? _downloaded : _books;
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Copyright-Free Books'),
            Text(
              'গুটেনবার্গের পাবলিক-ডোমেইন বইয়ের সংগ্রহ',
              style: TextStyle(fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Saved Books',
            icon: const Icon(Icons.download_done_rounded),
            onPressed: () => setState(() => _showDownloaded = !_showDownloaded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _loadBooks(),
              decoration: InputDecoration(
                hintText: 'বই খুঁজুন • Search Books',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search_rounded),
                  onPressed: _loadBooks,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 45,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, index) => ActionChip(
                label: Text(_categories[index]),
                onPressed: () {
                  _searchController.text = _categoryQuery(_categories[index]);
                  setState(() => _showDownloaded = false);
                  _loadBooks();
                },
              ),
            ),
          ),
          Expanded(
            child: _showDownloaded
                ? _downloadedView(displayed.cast<DownloadedBookModel>())
                : _booksView(displayed.cast<BookModel>()),
          ),
        ],
      ),
    );
  }

  Widget _booksView(List<BookModel> books) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _loadBooks,
              child: const Text('আবার চেষ্টা করুন'),
            ),
          ],
        ),
      );
    }
    if (books.isEmpty) {
      return Center(
        child: Text(
          'কোনো বই পাওয়া যায়নি\nঅন্য কোনো title বা author দিয়ে চেষ্টা করুন।',
          textAlign: TextAlign.center,
          style: GoogleFonts.hindSiliguri(),
        ),
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels >
            notification.metrics.maxScrollExtent - 300)
          _loadMore();
        return false;
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: books.length + (_loadingMore ? 1 : 0),
        itemBuilder: (_, index) {
          if (index == books.length)
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          return _bookCard(books[index]);
        },
      ),
    );
  }

  Widget _downloadedView(List<DownloadedBookModel> books) {
    if (books.isEmpty)
      return const Center(child: Text('কোনো বই ডাউনলোড করা হয়নি'));
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: books.length,
      itemBuilder: (_, index) => ListTile(
        leading: const Icon(Icons.menu_book_rounded),
        title: Text(
          books[index].title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          books[index].isFinished ? 'Finished' : 'Read Offline • PDF',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BookReaderScreen(book: books[index]),
          ),
        ),
      ),
    );
  }

  Widget _bookCard(BookModel book) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: book.coverUrl == null
            ? const SizedBox(
                width: 56,
                child: Icon(Icons.menu_book_rounded, size: 36),
              )
            : Image.network(
                book.coverUrl!,
                width: 56,
                height: 78,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.menu_book_rounded, size: 36),
              ),
        title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${book.authorLabel}\n${book.languages.join(', ')} • ${book.downloadCount} downloads',
          maxLines: 2,
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => BookDetailsScreen(book: book)),
          );
          _loadDownloaded();
        },
      ),
    );
  }
}
