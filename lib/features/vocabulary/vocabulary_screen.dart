import '../../shared/widgets/liquid_glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/audio/tts_service.dart';
import '../../core/database/database_helper.dart';
import '../../core/providers/learning_mode_provider.dart';
import 'word_enrichment_sheet.dart';
import 'package:wordly/l10n/generated/app_localizations.dart';
import '../../shared/widgets/learning_mode_selector.dart';

class VocabularyScreen extends ConsumerStatefulWidget {
  const VocabularyScreen({super.key});

  @override
  ConsumerState<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends ConsumerState<VocabularyScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _words = [];
  List<dynamic> _grammarLessons = [];
  String _selectedCategory = 'All';
  String _selectedGrammarCategory = 'All';
  bool _favoritesOnly = false;
  bool _dueOnly = false;
  int _currentCardIndex = 0;
  bool _isFlipped = false;
  bool _isLoading = true;
  Map<String, int> _categoryCounts = {};

  final List<String> _categories = [
    'All',
    'Academic English',
    'Business English',
    'Everyday English',
    'Travel English',
    'Technology English',
    'Phrasal Verbs',
    'Idioms'
  ];

  final List<String> _grammarCategories = [
    'All',
    'All 12 Tenses',
    'Core Grammar',
    'Academic Writing & Cohesion'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final allDbWords = await DatabaseHelper.instance.getVocabularyWords();
    final counts = <String, int>{'All': allDbWords.length};
    for (final w in allDbWords) {
      final cat = w['category']?.toString() ?? 'Everyday English';
      counts[cat] = (counts[cat] ?? 0) + 1;
    }

    var words = await DatabaseHelper.instance.getVocabularyWords(
      category: _selectedCategory,
      favoritesOnly: _favoritesOnly,
    );

    if (_dueOnly) {
      final now = DateTime.now();
      words = words.where((w) {
        final reps = (w['repetitions'] as int?) ?? 0;
        final nextReviewStr = w['nextReviewDate']?.toString();
        if (reps == 0 || nextReviewStr == null) return true;
        try {
          final nextReview = DateTime.parse(nextReviewStr);
          return nextReview.isBefore(now);
        } catch (_) {
          return true;
        }
      }).toList();
    }

    final grammar = await DatabaseHelper.instance.loadFullGrammarLessons();

    if (mounted) {
      setState(() {
        _categoryCounts = counts;
        _words = words;
        _grammarLessons = _selectedGrammarCategory == 'All'
            ? grammar
            : grammar.where((g) => g['category'] == _selectedGrammarCategory).toList();
        _currentCardIndex = 0;
        _isFlipped = false;
        _isLoading = false;
      });
    }
  }

  void _onRateWord(int rating) async {
    if (_words.isEmpty) return;
    final currentWord = _words[_currentCardIndex];
    await DatabaseHelper.instance.updateWordSM2Progress(currentWord['id'].toString(), rating);

    setState(() {
      _isFlipped = false;
      if (_currentCardIndex < _words.length - 1) {
        _currentCardIndex++;
      } else {
        _currentCardIndex = 0;
      }
    });
  }

  Future<void> _toggleFavorite() async {
    if (_words.isEmpty) return;
    final currentWord = _words[_currentCardIndex];
    final currentFav = (currentWord['isFavorite'] as int? ?? 0) == 1;
    await DatabaseHelper.instance.toggleWordFavorite(currentWord['id'].toString(), !currentFav);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final learningMode = ref.watch(learningModeProvider);
    final showBengali = learningMode != LearningMode.immersion;

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n?.navLearn ?? 'Learn Academy',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              learningMode == LearningMode.immersion
                  ? 'English Immersion'
                  : (learningMode == LearningMode.bengaliGuided ? 'বাংলা গাইড' : 'Bilingual'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(fontSize: 10.5, color: AppColors.electricBlue),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Search 10,000+ Dictionary & Notebook',
            icon: const Icon(Icons.search_rounded, color: AppColors.electricBlue),
            onPressed: () => context.push('/dictionary-notebook'),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: SizedBox(
              width: 170,
              child: LearningModeSelector(isCompact: true),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.electricBlue,
          labelColor: AppColors.electricBlue,
          unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
          tabs: [
            Tab(icon: const Icon(Icons.style_rounded), text: l10n?.tabVocabulary ?? 'Vocabulary SM-2'),
            Tab(icon: const Icon(Icons.school_rounded), text: 'Complete Grammar (${_grammarLessons.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Vocabulary Flashcards with Favorites & Academic Notes
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              avatar: const Icon(Icons.menu_book_rounded, color: AppColors.electricBlue, size: 16),
                              label: const Text('EN ⇄ BN Dictionary', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              onPressed: () => context.push('/dictionary-notebook'),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              avatar: Icon(
                                _favoritesOnly ? Icons.star_rounded : Icons.star_border_rounded,
                                color: _favoritesOnly ? Colors.white : AppColors.warningOrange,
                                size: 18,
                              ),
                              label: const Text('Favorites'),
                              selected: _favoritesOnly,
                              selectedColor: AppColors.warningOrange,
                              onSelected: (val) {
                                _favoritesOnly = val;
                                _loadData();
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              avatar: Icon(
                                Icons.history_rounded,
                                color: _dueOnly ? Colors.white : AppColors.electricBlue,
                                size: 18,
                              ),
                              label: const Text('Due (SM-2)'),
                              selected: _dueOnly,
                              selectedColor: AppColors.electricBlue,
                              onSelected: (val) {
                                _dueOnly = val;
                                _loadData();
                              },
                            ),
                          ),
                          ..._categories.map((cat) {
                            final isSelected = cat == _selectedCategory;
                            final count = _categoryCounts[cat] ?? 0;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ChoiceChip(
                                label: Text(count > 0 ? '$cat ($count)' : cat),
                                selected: isSelected,
                                selectedColor: AppColors.electricBlue,
                                labelStyle: TextStyle(
                                  color: isSelected ? Colors.white : (isDark ? AppColors.cloudWhite : AppColors.midnightNavy),
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                                onSelected: (selected) {
                                  if (selected) {
                                    _selectedCategory = cat;
                                    _loadData();
                                  }
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _words.isEmpty
                          ? const Center(child: Text('No words found for selected filters.'))
                          : Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                              child: Column(
                                children: [
                                  // Card Progress & Navigation Row
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.arrow_back_ios_rounded, size: 18),
                                          tooltip: 'Previous Card',
                                          onPressed: _currentCardIndex > 0
                                              ? () => setState(() {
                                                    _isFlipped = false;
                                                    _currentCardIndex--;
                                                  })
                                              : null,
                                        ),
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'Card ${_currentCardIndex + 1} of ${_words.length}',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                                color: AppColors.electricBlue,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            SizedBox(
                                              width: 130,
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(4),
                                                child: LinearProgressIndicator(
                                                  value: _words.isEmpty ? 0 : (_currentCardIndex + 1) / _words.length,
                                                  backgroundColor: AppColors.electricBlue.withValues(alpha: 0.15),
                                                  valueColor: const AlwaysStoppedAnimation(AppColors.electricBlue),
                                                  minHeight: 3,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                                          tooltip: 'Next Card',
                                          onPressed: _currentCardIndex < _words.length - 1
                                              ? () => setState(() {
                                                    _isFlipped = false;
                                                    _currentCardIndex++;
                                                  })
                                              : null,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => setState(() => _isFlipped = !_isFlipped),
                                      child: AnimatedSwitcher(
                                        duration: const Duration(milliseconds: 300),
                                        child: _isFlipped ? _buildCardBack(isDark, showBengali) : _buildCardFront(isDark),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  if (_isFlipped)
                                    Row(
                                      children: [
                                        Expanded(child: _RatingButton(label: l10n?.rateAgain ?? 'Again', color: AppColors.errorRed, rating: 1, onTap: _onRateWord)),
                                        const SizedBox(width: 6),
                                        Expanded(child: _RatingButton(label: l10n?.rateHard ?? 'Hard', color: AppColors.warningOrange, rating: 2, onTap: _onRateWord)),
                                        const SizedBox(width: 6),
                                        Expanded(child: _RatingButton(label: l10n?.rateGood ?? 'Good', color: AppColors.electricBlue, rating: 3, onTap: _onRateWord)),
                                        const SizedBox(width: 6),
                                        Expanded(child: _RatingButton(label: l10n?.rateEasy ?? 'Easy', color: AppColors.successGreen, rating: 4, onTap: _onRateWord)),
                                      ],
                                    )
                                  else
                                    Text(
                                      learningMode == LearningMode.immersion
                                          ? 'Tap card to reveal definition & academic usage (English Immersion)'
                                          : (l10n?.tapCardToFlip ?? 'অর্থ ও একাডেমিক ব্যাখ্যা দেখতে কার্ডে ট্যাপ করুন'),
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.hindSiliguri(fontSize: 13),
                                    ),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),

          // Tab 2: Complete Grammar Academy (12 Tenses + Parts of Speech, Articles, Prepositions, Voice, Narration, Conditionals, Right Form of Verbs, Connectors)
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _grammarCategories.length,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemBuilder: (context, idx) {
                          final gCat = _grammarCategories[idx];
                          final isSel = gCat == _selectedGrammarCategory;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(gCat),
                              selected: isSel,
                              selectedColor: AppColors.electricBlue,
                              labelStyle: TextStyle(color: isSel ? Colors.white : null, fontWeight: FontWeight.bold),
                              onSelected: (sel) {
                                if (sel) {
                                  _selectedGrammarCategory = gCat;
                                  _loadData();
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _grammarLessons.length,
                        itemBuilder: (context, index) {
                          final lesson = _grammarLessons[index] as Map<String, dynamic>;
                          final isCompleted = (lesson['isCompleted'] as int? ?? 0) == 1;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isCompleted
                                    ? AppColors.successGreen.withValues(alpha: 0.15)
                                    : AppColors.electricBlue.withValues(alpha: 0.15),
                                child: Icon(
                                  isCompleted ? Icons.check_circle_rounded : Icons.menu_book_rounded,
                                  color: isCompleted ? AppColors.successGreen : AppColors.electricBlue,
                                ),
                              ),
                              title: Text(
                                lesson['title'].toString(),
                                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (showBengali && lesson['titleBn'] != null)
                                    Text(
                                      lesson['titleBn'].toString(),
                                      style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.electricBlue),
                                    ),
                                  Text(
                                    '${lesson['category']} • Level ${lesson['level']} • ${lesson['academicTrack'] ?? 'Academic'}',
                                    style: GoogleFonts.inter(fontSize: 11),
                                  ),
                                ],
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                              onTap: () => _showGrammarLessonDialog(context, lesson, learningMode),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildCardFront(bool isDark) {
    final word = _words[_currentCardIndex];
    final isFav = (word['isFavorite'] as int? ?? 0) == 1;
    return Card(
      key: const ValueKey('front'),
      color: isDark ? AppColors.darkSurface : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.electricBlue.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${word['level']} • ${word['category']}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(color: AppColors.electricBlue, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    isFav ? Icons.star_rounded : Icons.star_border_rounded,
                    color: AppColors.warningOrange,
                    size: 28,
                  ),
                  onPressed: _toggleFavorite,
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 12),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        word['word'].toString(),
                        style: GoogleFonts.plusJakartaSans(fontSize: 34, fontWeight: FontWeight.bold, color: AppColors.electricBlue),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${word['ipa']} • ${word['partOfSpeech']}',
                      style: GoogleFonts.inter(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    IconButton(
                      iconSize: 36,
                      icon: const Icon(Icons.volume_up_rounded, color: AppColors.electricBlue),
                      onPressed: () => TtsService.instance.speak(word['word'].toString()),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardBack(bool isDark, bool showBengali) {
    final word = _words[_currentCardIndex];
    return Card(
      key: const ValueKey('back'),
      color: isDark ? AppColors.darkSurface : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showBengali && word['meaningBn'] != null) ...[
                Text('বাংলা অর্থ', style: GoogleFonts.hindSiliguri(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.successGreen)),
                Text(word['meaningBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.successGreen)),
                if (word['definitionBn'] != null)
                  Text(word['definitionBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 14)),
                const Divider(height: 16),
              ],
              Text('English Definition', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
              const SizedBox(height: 4),
              Text(word['definition'].toString(), style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Text('Example Sentence', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
              const SizedBox(height: 4),
              Text('"${word['example']}"', style: GoogleFonts.inter(fontSize: 14, fontStyle: FontStyle.italic)),
              if (showBengali && word['exampleBn'] != null) ...[
                const SizedBox(height: 4),
                Text('"${word['exampleBn']}"', style: GoogleFonts.hindSiliguri(fontSize: 14, color: AppColors.electricBlue)),
              ],
              if (showBengali && (word['terminologyNoteBn']?.toString().isNotEmpty ?? false)) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.softViolet.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'একাডেমিক ও এক্সাম নোট: ${word['terminologyNoteBn']}',
                    style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.softViolet),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.electricBlue,
                  side: BorderSide(color: AppColors.electricBlue.withValues(alpha: 0.45)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                ),
                icon: const Icon(Icons.travel_explore_rounded, size: 18),
                label: Text(
                  'Online Explorer (ডিকশনারি + সমার্থক)',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                onPressed: () => WordEnrichmentSheet.show(context, word['word'].toString()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showGrammarLessonDialog(BuildContext context, Map<String, dynamic> lesson, LearningMode learningMode) {
    final showBn = learningMode != LearningMode.immersion;
    final rules = (lesson['rules'] as List<dynamic>?) ?? [];
    final rulesBn = (lesson['rulesBn'] as List<dynamic>?) ?? [];
    final examples = (lesson['examples'] as List<dynamic>?) ?? [];
    final examplesBn = (lesson['examplesBn'] as List<dynamic>?) ?? [];
    final mistakes = (lesson['commonMistakes'] as List<dynamic>?) ?? [];
    final terminology = (lesson['terminology'] as List<dynamic>?) ?? [];
    final exercises = (lesson['exercises'] as List<dynamic>?) ?? [];

    Map<int, int> selectedAnswers = {};
    bool quizSubmitted = false;

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.88,
              maxChildSize: 0.95,
              minChildSize: 0.5,
              expand: false,
              builder: (context, scrollController) {
                return Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: ListView(
                    controller: scrollController,
                    children: [
                      Text(
                        lesson['title'].toString(),
                        style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      if (showBn && lesson['titleBn'] != null)
                        Text(
                          lesson['titleBn'].toString(),
                          style: GoogleFonts.hindSiliguri(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.electricBlue),
                        ),
                      const SizedBox(height: 6),
                      Text(
                        'Level ${lesson['level']} • ${lesson['category']} • ${lesson['academicTrack'] ?? 'Academic'}',
                        style: GoogleFonts.inter(color: AppColors.electricBlue, fontWeight: FontWeight.w600, fontSize: 12),
                      ),
                      const Divider(height: 24),

                      // Concept Explanation
                      Text('Concept & Academic Usage', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(lesson['explanation'].toString(), style: GoogleFonts.inter(fontSize: 14)),
                      if (showBn && lesson['explanationBn'] != null) ...[
                        const SizedBox(height: 6),
                        Text(lesson['explanationBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 14, color: AppColors.electricBlue)),
                      ],

                      // Terminology
                      if (terminology.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text('English Terminology & Definitions', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        ...terminology.map((t) {
                          final tm = t as Map<String, dynamic>;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tm['term'].toString(), style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.softViolet)),
                                  Text(tm['definitionEn'].toString(), style: GoogleFonts.inter(fontSize: 12)),
                                  if (showBn && tm['definitionBn'] != null)
                                    Text(tm['definitionBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.successGreen)),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],

                      // Rules & Structures
                      const SizedBox(height: 16),
                      Text('Syntactic Rules & Structures', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      ...List.generate(rules.length, (i) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('• ${rules[i]}', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                              if (showBn && i < rulesBn.length)
                                Text('  বাংলা সূত্র: ${rulesBn[i]}', style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.electricBlue)),
                            ],
                          ),
                        );
                      }),

                      // Examples
                      const SizedBox(height: 16),
                      Text('Examples & Translations', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      ...List.generate(examples.length, (i) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('• "${examples[i]}"', style: GoogleFonts.inter(fontSize: 13, fontStyle: FontStyle.italic)),
                              if (showBn && i < examplesBn.length)
                                Text('  অনুবাদ: "${examplesBn[i]}"', style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.successGreen)),
                            ],
                          ),
                        );
                      }),

                      // Common Mistakes
                      if (mistakes.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text('Common Exam Pitfalls', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.errorRed)),
                        ...mistakes.map((m) => Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('⚠ $m', style: GoogleFonts.inter(fontSize: 12)),
                        )),
                      ],

                      // Model Answer & Exam Strategy
                      if (lesson['modelAnswerEn'] != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.electricBlue.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Exam Application & Model Sentence:', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.electricBlue)),
                              if (lesson['examInstructionEn'] != null)
                                Text(lesson['examInstructionEn'].toString(), style: GoogleFonts.inter(fontSize: 12)),
                              if (showBn && lesson['examInstructionBn'] != null)
                                Text(lesson['examInstructionBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.electricBlue)),
                              const SizedBox(height: 6),
                              Text('Model: "${lesson['modelAnswerEn']}"', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                              if (showBn && lesson['modelAnswerGuidanceBn'] != null)
                                Text(lesson['modelAnswerGuidanceBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.successGreen)),
                            ],
                          ),
                        ),
                      ],

                      // Interactive Exercises
                      if (exercises.isNotEmpty) ...[
                        const Divider(height: 28),
                        Text('Interactive Practice Exercises', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        ...List.generate(exercises.length, (qIdx) {
                          final ex = exercises[qIdx] as Map<String, dynamic>;
                          final opts = (ex['options'] as List<dynamic>?) ?? [];
                          final cIdx = (ex['correctIndex'] as int?) ?? 0;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Q${qIdx + 1}: ${ex['question']}', style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
                                  if (showBn && ex['questionBn'] != null)
                                    Text(ex['questionBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.electricBlue)),
                                  ...List.generate(opts.length, (oIdx) {
                                    return RadioListTile<int>(
                                      dense: true,
                                      contentPadding: EdgeInsets.zero,
                                      value: oIdx,
                                      groupValue: selectedAnswers[qIdx],
                                      title: Text(opts[oIdx].toString(), style: GoogleFonts.inter(fontSize: 13)),
                                      onChanged: (val) {
                                        if (val != null) setModalState(() => selectedAnswers[qIdx] = val);
                                      },
                                    );
                                  }),
                                  if (quizSubmitted) ...[
                                    Text(
                                      selectedAnswers[qIdx] == cIdx ? '✓ Correct!' : '✗ Correct Answer: ${opts[cIdx]}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: selectedAnswers[qIdx] == cIdx ? AppColors.successGreen : AppColors.errorRed,
                                      ),
                                    ),
                                    Text(ex['explanation']?.toString() ?? '', style: GoogleFonts.inter(fontSize: 12)),
                                    if (showBn && ex['explanationBn'] != null)
                                      Text(ex['explanationBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.electricBlue)),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }),
                      ],

                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: Text(quizSubmitted ? 'Lesson Completed (+25 XP)' : 'Check Exercises & Complete Lesson'),
                        onPressed: () async {
                          if (!quizSubmitted) {
                            setModalState(() => quizSubmitted = true);
                            await DatabaseHelper.instance.markGrammarLessonCompleted(lesson['id'].toString(), 100);
                            _loadData();
                          } else {
                            Navigator.pop(context);
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _RatingButton extends StatelessWidget {
  final String label;
  final Color color;
  final int rating;
  final Function(int) onTap;

  const _RatingButton({
    required this.label,
    required this.color,
    required this.rating,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      ),
      onPressed: () => onTap(rating),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
    );
  }
}
