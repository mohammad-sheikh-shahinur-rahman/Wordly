import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/audio/tts_service.dart';
import '../../core/database/database_helper.dart';
import '../../shared/widgets/liquid_glass.dart';

class DictionaryNotebookScreen extends StatefulWidget {
  const DictionaryNotebookScreen({super.key});

  @override
  State<DictionaryNotebookScreen> createState() => _DictionaryNotebookScreenState();
}

class _DictionaryNotebookScreenState extends State<DictionaryNotebookScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _allWords = [];
  List<Map<String, dynamic>> _filteredWords = [];
  bool _isLoading = true;
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Academic English',
    'Business English',
    'Everyday English',
    'Phrasal Verbs',
    'Idioms & Collocations',
    'Travel English',
    'Technology English',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadDictionary();
  }

  Future<void> _loadDictionary() async {
    try {
      final words = await DatabaseHelper.instance.getVocabularyWords();
      if (mounted) {
        setState(() {
          _allWords = words;
          _filteredWords = words;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _allWords = [];
          _filteredWords = [];
          _isLoading = false;
        });
      }
    }
  }

  void _onSearch(String query) {
    final q = query.trim().toLowerCase();
    setState(() {
      _filteredWords = _allWords.where((w) {
        final matchesCat = _selectedCategory == 'All' || w['category'] == _selectedCategory;
        if (!matchesCat) return false;
        if (q.isEmpty) return true;

        final word = (w['word']?.toString() ?? '').toLowerCase();
        final def = (w['definition']?.toString() ?? '').toLowerCase();
        final meaningBn = (w['meaningBn']?.toString() ?? '').toLowerCase();
        return word.contains(q) || def.contains(q) || meaningBn.contains(q);
      }).toList();
    });
  }

  Future<void> _toggleFavorite(Map<String, dynamic> word) async {
    final isFav = (word['isFavorite'] as int? ?? 0) == 1;
    await DatabaseHelper.instance.toggleWordFavorite(word['id'].toString(), !isFav);
    await _loadDictionary();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final notebookWords = _allWords.where((w) => (w['isFavorite'] as int? ?? 0) == 1).toList();

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Vocabulary Master System',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              'EN ⇄ BN Dictionary • Personal Notebook • IPA & Collocations',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(fontSize: 10.5, color: AppColors.electricBlue),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.electricBlue,
          labelColor: AppColors.electricBlue,
          unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
          tabs: [
            Tab(icon: const Icon(Icons.search_rounded), text: 'Lexicon Dictionary (${_filteredWords.length})'),
            Tab(icon: const Icon(Icons.bookmark_rounded), text: 'Personal Notebook (${notebookWords.length})'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: Comprehensive Dictionary Search
                Column(
                  children: [
                    // Search Bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearch,
                        decoration: InputDecoration(
                          hintText: 'Search English word or বাংলা অর্থ...',
                          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.electricBlue),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded),
                                  onPressed: () {
                                    _searchController.clear();
                                    _onSearch('');
                                  },
                                )
                              : null,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          isDense: true,
                        ),
                      ),
                    ),

                    // Category Pill Filters
                    SizedBox(
                      height: 44,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _categories.length,
                        itemBuilder: (context, idx) {
                          final cat = _categories[idx];
                          final isSelected = cat == _selectedCategory;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(cat, style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                              selected: isSelected,
                              selectedColor: AppColors.electricBlue,
                              labelStyle: TextStyle(color: isSelected ? Colors.white : null),
                              onSelected: (_) {
                                setState(() => _selectedCategory = cat);
                                _onSearch(_searchController.text);
                              },
                            ),
                          );
                        },
                      ),
                    ),

                    // Words List
                    Expanded(
                      child: _filteredWords.isEmpty
                          ? Center(
                              child: Text(
                                'No matching vocabulary found.',
                                style: GoogleFonts.inter(fontSize: 14, color: Colors.grey),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _filteredWords.length,
                              itemBuilder: (context, i) => _buildWordCard(_filteredWords[i], isDark),
                            ),
                    ),
                  ],
                ),

                // Tab 2: Personal Vocabulary Notebook & Starred Collection
                notebookWords.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.bookmark_border_rounded, size: 56, color: Colors.grey),
                            const SizedBox(height: 12),
                            Text(
                              'Personal Vocabulary Notebook is empty.',
                              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Star words from the Dictionary or Digital Library to review them here.',
                              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: notebookWords.length,
                        itemBuilder: (context, i) => _buildWordCard(notebookWords[i], isDark),
                      ),
              ],
            ),
    );
  }

  Widget _buildWordCard(Map<String, dynamic> word, bool isDark) {
    final isFav = (word['isFavorite'] as int? ?? 0) == 1;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            word['word']?.toString() ?? '',
                            style: GoogleFonts.plusJakartaSans(fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.electricBlue),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.electricBlue.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${word['level']} • ${word['partOfSpeech']}',
                              style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.electricBlue),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        word['ipa']?.toString() ?? '',
                        style: GoogleFonts.inter(fontSize: 13, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.volume_up_rounded, color: AppColors.electricBlue),
                  onPressed: () => TtsService.instance.speak(word['word'].toString()),
                ),
                IconButton(
                  icon: Icon(
                    isFav ? Icons.star_rounded : Icons.star_border_rounded,
                    color: AppColors.warningOrange,
                  ),
                  onPressed: () => _toggleFavorite(word),
                ),
              ],
            ),
            const Divider(height: 16),
            if (word['meaningBn'] != null) ...[
              Text(
                'বাংলা অর্থ: ${word['meaningBn']}',
                style: GoogleFonts.hindSiliguri(fontSize: 14.5, fontWeight: FontWeight.bold, color: AppColors.successGreen),
              ),
              const SizedBox(height: 4),
            ],
            Text(
              word['definition']?.toString() ?? '',
              style: GoogleFonts.inter(fontSize: 13, height: 1.4),
            ),
            if (word['example'] != null) ...[
              const SizedBox(height: 6),
              Text(
                'Example: "${word['example']}"',
                style: GoogleFonts.inter(fontSize: 12.5, fontStyle: FontStyle.italic, color: AppColors.electricBlue),
              ),
            ],
            if (word['terminologyNoteBn'] != null && word['terminologyNoteBn'].toString().isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.softViolet.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'একাডেমিক নোট: ${word['terminologyNoteBn']}',
                  style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.softViolet),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
