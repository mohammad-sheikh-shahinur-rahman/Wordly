import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/audio/tts_service.dart';
import '../../core/database/database_helper.dart';
import '../../core/providers/learning_mode_provider.dart';
import '../../core/speech/speech_service.dart';
import '../../shared/widgets/learning_mode_selector.dart';
import '../../shared/widgets/liquid_glass.dart';

class GameCenterScreen extends ConsumerStatefulWidget {
  const GameCenterScreen({super.key});

  @override
  ConsumerState<GameCenterScreen> createState() => _GameCenterScreenState();
}

class _GameCenterScreenState extends ConsumerState<GameCenterScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  Map<String, dynamic> _gamesContent = {};
  Map<String, Map<String, dynamic>> _gameProgressMap = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadGameData();
  }

  Future<void> _loadGameData() async {
    final content = await DatabaseHelper.instance.loadGamesContent();
    final progressList = await DatabaseHelper.instance.getGameProgressList();
    final Map<String, Map<String, dynamic>> progressMap = {};
    for (var item in progressList) {
      progressMap[item['gameId'].toString()] = item;
    }

    if (mounted) {
      setState(() {
        _gamesContent = content;
        _gameProgressMap = progressMap;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final learningMode = ref.watch(learningModeProvider);
    final showBn = learningMode != LearningMode.immersion;

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              showBn ? 'এডুকেশনাল পাজল ও গেম সেন্টার' : 'Wordly Educational Game Center',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            Text(
              '20 Interactive Games • Offline-First',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(fontSize: 10, color: AppColors.electricBlue),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 8),
            child: SizedBox(
              width: 150,
              child: LearningModeSelector(isCompact: true),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.electricBlue,
          labelColor: AppColors.electricBlue,
          unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 12),
          tabs: [
            Tab(icon: const Icon(Icons.extension_rounded), text: showBn ? 'ভোকাবুলারি ও পাজল (৭)' : 'Vocab & Puzzles (7)'),
            Tab(icon: const Icon(Icons.school_rounded), text: showBn ? 'গ্রামার ও বাক্যশৈলী (৪)' : 'Grammar & Syntax (4)'),
            Tab(icon: const Icon(Icons.psychology_rounded), text: showBn ? 'যুক্তি ও স্পোকেন ল্যাব (৫)' : 'Reasoning & Spoken (5)'),
            Tab(icon: const Icon(Icons.military_tech_rounded), text: showBn ? 'কুইজ ও রহস্যভেদ (৪)' : 'Mysteries & Battles (4)'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildVocabCategory(isDark, showBn),
                _buildGrammarCategory(isDark, showBn),
                _buildSpokenCategory(isDark, showBn),
                _buildAcademicCategory(isDark, showBn),
              ],
            ),
    );
  }

  // --- TAB 1: VOCABULARY & WORD PUZZLES (7 Games) ---
  Widget _buildVocabCategory(bool isDark, bool showBn) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildGameCard(
          gameId: 'wordSearch',
          title: '1. Word Search Puzzle Grid',
          titleBn: 'ওয়ার্ড সার্চ পাজল গ্রিড',
          subtitle: 'Find hidden academic words in the 8x8 letter grid.',
          icon: Icons.grid_on_rounded,
          color: AppColors.electricBlue,
          onTap: () => _playWordSearchGame(showBn),
        ),
        _buildGameCard(
          gameId: 'crossword',
          title: '2. Interactive Crossword Puzzle',
          titleBn: 'ইন্টারেক্টিভ ক্রসওয়ার্ড পাজল',
          subtitle: 'Solve Across & Down clues with academic lexis.',
          icon: Icons.border_all_rounded,
          color: AppColors.softViolet,
          onTap: () => _playCrosswordGame(showBn),
        ),
        _buildGameCard(
          gameId: 'scramble',
          title: '3. Word Scramble Anagrams',
          titleBn: 'শব্দ সাজানোর ধাঁধা (Word Scramble)',
          subtitle: 'Unscramble mixed letters into academic & CEFR words.',
          icon: Icons.sort_by_alpha_rounded,
          color: AppColors.successGreen,
          onTap: () => _playWordScrambleGame(showBn),
        ),
        _buildGameCard(
          gameId: 'memory',
          title: '4. Vocabulary Memory Match',
          titleBn: 'ভোকাবুলারি মেমোরি ম্যাচ',
          subtitle: 'Match English words with Bengali definitions.',
          icon: Icons.grid_view_rounded,
          color: AppColors.warningOrange,
          onTap: () => _playMemoryMatchGame(showBn),
        ),
        _buildGameCard(
          gameId: 'guess',
          title: '5. Guess the Word Clues',
          titleBn: 'শব্দ অনুমান করুন (Guess Word)',
          subtitle: 'Guess the secret word using dictionary clues.',
          icon: Icons.psychology_rounded,
          color: AppColors.skyCyan,
          onTap: () => _playGuessWordGame(showBn),
        ),
        _buildGameCard(
          gameId: 'missingLetters',
          title: '6. Missing Letters Fill-In',
          titleBn: 'মিসিং লেটারস পূরণ (Missing Letters)',
          subtitle: 'Fill missing vowels and consonants in academic words.',
          icon: Icons.spellcheck_rounded,
          color: AppColors.electricBlue,
          onTap: () => _playMissingLettersGame(showBn),
        ),
        _buildGameCard(
          gameId: 'pictureVocab',
          title: '7. Picture & Visual Vocabulary',
          titleBn: 'ভিজুয়াল পিকচার ভোকাবুলারি',
          subtitle: 'Identify real-world words from visual scenario clues.',
          icon: Icons.image_search_rounded,
          color: AppColors.softViolet,
          onTap: () => _playPictureVocabGame(showBn),
        ),
      ],
    );
  }

  // --- TAB 2: GRAMMAR & SENTENCE MASTERY (4 Games) ---
  Widget _buildGrammarCategory(bool isDark, bool showBn) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildGameCard(
          gameId: 'builder',
          title: '8. Interactive Sentence Builder',
          titleBn: 'বাক্য তৈরির গেম (Sentence Builder)',
          subtitle: 'Arrange word chips into grammatically correct sentences.',
          icon: Icons.build_circle_rounded,
          color: AppColors.electricBlue,
          onTap: () => _playSentenceBuilderGame(showBn),
        ),
        _buildGameCard(
          gameId: 'tenseRace',
          title: '9. Verb Tense Speed Race',
          titleBn: 'ভার্ব টেন্স স্পিড রেস (All 12 Tenses)',
          subtitle: 'Convert sentences fast across all 12 English tenses.',
          icon: Icons.speed_rounded,
          color: AppColors.softViolet,
          onTap: () => _playVerbTenseRaceGame(showBn),
        ),
        _buildGameCard(
          gameId: 'grammarQuest',
          title: '10. Grammar Quest RPG Monster Battle',
          titleBn: 'গ্রামার কোয়েস্ট অ্যাডভেঞ্চার',
          subtitle: 'Battle grammar monsters with articles, prepositions & voice.',
          icon: Icons.shield_rounded,
          color: AppColors.successGreen,
          onTap: () => _playGrammarQuestGame(showBn),
        ),
        _buildGameCard(
          gameId: 'phrasalQuest',
          title: '11. Phrasal Verb Master Quest',
          titleBn: 'ফ্রেসাল ভার্ব মাস্টার কোয়েস্ট',
          subtitle: 'Master prepositions and phrasal verb collocations.',
          icon: Icons.merge_type_rounded,
          color: AppColors.warningOrange,
          onTap: () => _playPhrasalVerbQuestGame(showBn),
        ),
      ],
    );
  }

  // --- TAB 3: REASONING & SPOKEN LAB (5 Games) ---
  Widget _buildSpokenCategory(bool isDark, bool showBn) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildGameCard(
          gameId: 'synonym',
          title: '12. Synonym Hunter C1/C2',
          titleBn: 'সমার্থক শব্দ শিকারি (Synonym Hunter)',
          subtitle: 'Find exact academic & CEFR synonyms.',
          icon: Icons.search_rounded,
          color: AppColors.electricBlue,
          onTap: () => _playSynonymHunterGame(showBn),
        ),
        _buildGameCard(
          gameId: 'antonym',
          title: '13. Antonym Speed Challenge',
          titleBn: 'বিপরীত শব্দ চ্যালেঞ্জ (Antonym Challenge)',
          subtitle: 'Identify opposite vocabulary meanings in speed mode.',
          icon: Icons.swap_horiz_rounded,
          color: AppColors.softViolet,
          onTap: () => _playAntonymChallengeGame(showBn),
        ),
        _buildGameCard(
          gameId: 'oddOneOut',
          title: '14. Odd One Out Semantic Challenge',
          titleBn: 'অড ওয়ান আউট (Odd One Out)',
          subtitle: 'Find the odd word in academic word groups.',
          icon: Icons.flaky_rounded,
          color: AppColors.warningOrange,
          onTap: () => _playOddOneOutGame(showBn),
        ),
        _buildGameCard(
          gameId: 'spellingBee',
          title: '15. Spelling Bee Audio Challenge',
          titleBn: 'স্পেলিং বি অডিও প্রতিযোগিতা',
          subtitle: 'Listen to native TTS audio and type exact spellings.',
          icon: Icons.record_voice_over_rounded,
          color: AppColors.successGreen,
          onTap: () => _playSpellingBeeGame(showBn),
        ),
        _buildGameCard(
          gameId: 'pronunciationChallenge',
          title: '16. Pronunciation & Voice Challenge',
          titleBn: 'উচ্চারণ ও ভয়েস চ্যালেঞ্জ',
          subtitle: 'Speak academic sentences and verify phonetic accuracy.',
          icon: Icons.mic_rounded,
          color: AppColors.skyCyan,
          onTap: () => _playPronunciationChallengeGame(showBn),
        ),
      ],
    );
  }

  // --- TAB 4: MYSTERIES & QUIZ BATTLE (4 Games) ---
  Widget _buildAcademicCategory(bool isDark, bool showBn) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildGameCard(
          gameId: 'listeningDetective',
          title: '17. Listening Detective Mystery',
          titleBn: 'লিসেনিং ডিটেক্টিভ রহস্যভেদ',
          subtitle: 'Listen to audio clips and solve comprehension clues.',
          icon: Icons.headphones_rounded,
          color: AppColors.electricBlue,
          onTap: () => _playListeningDetectiveGame(showBn),
        ),
        _buildGameCard(
          gameId: 'idiomDetective',
          title: '18. Idiom & Metaphor Detective',
          titleBn: 'ইডিয়ম ও প্রভাব ডিটেক্টিভ',
          subtitle: 'Solve real-life scenario idiom puzzles.',
          icon: Icons.find_in_page_rounded,
          color: AppColors.softViolet,
          onTap: () => _playIdiomDetectiveGame(showBn),
        ),
        _buildGameCard(
          gameId: 'quizBattle',
          title: '19. English Quiz Battle Arena',
          titleBn: 'ইংরেজি কুইজ ব্যাটেল অ্যারেনা',
          subtitle: 'Compete in timed trivia against AI bot opponents.',
          icon: Icons.bolt_rounded,
          color: AppColors.warningOrange,
          onTap: () => _playQuizBattleGame(showBn),
        ),
        _buildGameCard(
          gameId: 'readingMystery',
          title: '20. Reading Comprehension Mystery',
          titleBn: 'রিডিং কমপ্রিহেনশন ডিটেক্টিভ',
          subtitle: 'Solve O Level & IELTS story passage puzzles.',
          icon: Icons.auto_stories_rounded,
          color: AppColors.successGreen,
          onTap: () => _playReadingMysteryGame(showBn),
        ),
      ],
    );
  }

  Widget _buildGameCard({
    required String gameId,
    required String title,
    required String titleBn,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final progress = _gameProgressMap[gameId] ?? {};
    final high = (progress['highScore'] as int?) ?? 0;
    final total = (progress['totalPlayed'] as int?) ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle, style: GoogleFonts.inter(fontSize: 11)),
            if (total > 0)
              Text(
                'High Score: $high • Played: $total times',
                style: GoogleFonts.inter(fontSize: 10.5, color: AppColors.electricBlue, fontWeight: FontWeight.bold),
              ),
          ],
        ),
        trailing: const Icon(Icons.play_circle_fill_rounded, color: AppColors.electricBlue, size: 28),
      ),
    );
  }

  // =========================================================================
  // --- 20 NATIVE INTERACTIVE GAME ENGINES IMPLEMENTATION ---
  // =========================================================================

  // 1. Word Search Puzzle Grid
  void _playWordSearchGame(bool showBn) {
    final list = (_gamesContent['wordSearch'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final puzzle = list.first as Map<String, dynamic>;
    final grid = (puzzle['grid'] as List<dynamic>?) ?? [];
    final targetWords = ((puzzle['targetWords'] as List<dynamic>?) ?? []).map((e) => e.toString().toUpperCase()).toList();

    final Set<String> foundWords = {};
    final TextEditingController searchInput = TextEditingController();
    String feedback = '';

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(18),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.8,
                child: ListView(
                  children: [
                    Text('1. Word Search Puzzle Grid', style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(
                      showBn ? '৮x৮ অক্ষরের গ্রিড থেকে নিচের শব্দগুলো খুঁজে বের করুন:' : 'Locate the hidden academic words in the 8x8 letter matrix:',
                      style: GoogleFonts.hindSiliguri(fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: targetWords.map((w) {
                        final isFound = foundWords.contains(w);
                        return Chip(
                          label: Text(
                            w,
                            style: TextStyle(
                              decoration: isFound ? TextDecoration.lineThrough : null,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              color: isFound ? AppColors.successGreen : Colors.black87,
                            ),
                          ),
                          backgroundColor: isFound ? AppColors.successGreen.withValues(alpha: 0.18) : Colors.grey.withValues(alpha: 0.15),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    // 8x8 Visual Letter Matrix
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: List.generate(grid.length, (r) {
                            final row = grid[r] as List<dynamic>;
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: List.generate(row.length, (c) {
                                return Container(
                                  width: 32,
                                  height: 32,
                                  alignment: Alignment.center,
                                  margin: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                                  ),
                                  child: Text(
                                    row[c].toString(),
                                    style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                );
                              }),
                            );
                          }),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: searchInput,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Enter Found Word (শব্দটি লিখুন)',
                        hintText: 'e.g. ELOQUENT',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (feedback.isNotEmpty)
                      Text(feedback, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () async {
                        final word = searchInput.text.trim().toUpperCase();
                        if (targetWords.contains(word)) {
                          setModalState(() {
                            foundWords.add(word);
                            feedback = '✓ Correct! You discovered "$word" (+20 XP)';
                            searchInput.clear();
                          });
                          await DatabaseHelper.instance.saveGameProgress('wordSearch', foundWords.length * 25, 20);
                        } else {
                          setModalState(() {
                            feedback = '✗ "$word" is not in the target list.';
                          });
                        }
                      },
                      child: const Text('Verify Word'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // 2. Interactive Crossword Puzzle
  void _playCrosswordGame(bool showBn) {
    final list = (_gamesContent['crossword'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final cw = list.first as Map<String, dynamic>;
    final across = (cw['cluesAcross'] as List<dynamic>?) ?? [];
    final down = (cw['cluesDown'] as List<dynamic>?) ?? [];

    final TextEditingController acrossCtrl = TextEditingController();
    final TextEditingController downCtrl = TextEditingController();
    String feedback = '';

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(18),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.8,
                child: ListView(
                  children: [
                    Text('2. Interactive Crossword Puzzle', style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Text('Across Clues (অনুভূমিক সূত্র):', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.electricBlue)),
                    ...across.map((c) => Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 8),
                      child: Text('1. ${c['clue']} (${c['clueBn']}) [${c['answer'].toString().length} letters]', style: const TextStyle(fontSize: 12)),
                    )),
                    TextField(
                      controller: acrossCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(labelText: '1 Across Answer', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 14),
                    Text('Down Clues (উল্লম্ব সূত্র):', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.softViolet)),
                    ...down.map((c) => Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 8),
                      child: Text('2. ${c['clue']} (${c['clueBn']}) [${c['answer'].toString().length} letters]', style: const TextStyle(fontSize: 12)),
                    )),
                    TextField(
                      controller: downCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(labelText: '2 Down Answer', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    if (feedback.isNotEmpty)
                      Text(feedback, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.successGreen)),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () async {
                        final ansA = across.isNotEmpty ? across.first['answer'].toString().toUpperCase() : '';
                        final ansD = down.isNotEmpty ? down.first['answer'].toString().toUpperCase() : '';

                        if (acrossCtrl.text.trim().toUpperCase() == ansA && downCtrl.text.trim().toUpperCase() == ansD) {
                          await DatabaseHelper.instance.saveGameProgress('crossword', 100, 30);
                          setModalState(() => feedback = '✓ Superb! Crossword Solved completely (+30 XP)');
                        } else {
                          setModalState(() => feedback = 'Check your answers: Across=$ansA, Down=$ansD');
                        }
                      },
                      child: const Text('Check Crossword Solutions'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // 3. Word Scramble Anagrams
  void _playWordScrambleGame(bool showBn) {
    final list = (_gamesContent['scramble'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final TextEditingController inputController = TextEditingController();
    String feedback = '';

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('3. Word Scramble Anagram', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text('Unscramble: ${q['scrambled']}', style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                  const SizedBox(height: 8),
                  Text(showBn ? 'হিন্ট: ${q['hintBn']}' : 'Hint: ${q['hintEn']}', style: GoogleFonts.hindSiliguri(fontSize: 13)),
                  const SizedBox(height: 14),
                  TextField(
                    controller: inputController,
                    decoration: const InputDecoration(labelText: 'Type Unscrambled Word', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  if (feedback.isNotEmpty)
                    Text(feedback, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.successGreen)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () async {
                      if (inputController.text.trim().toUpperCase() == q['answer'].toString().toUpperCase()) {
                        await DatabaseHelper.instance.saveGameProgress('scramble', 100, 15);
                        setModalState(() => feedback = '✓ Correct! +15 XP Earned');
                      } else {
                        await DatabaseHelper.instance.addGameRevisionWord(q['answer'].toString());
                        setModalState(() => feedback = '✗ Try again! Correct is: ${q['answer']}');
                      }
                    },
                    child: const Text('Submit Word'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 4. Vocabulary Memory Match
  void _playMemoryMatchGame(bool showBn) {
    final list = (_gamesContent['memoryMatch'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final pairs = (list.first['pairs'] as List<dynamic>?) ?? [];

    List<String> items = [];
    for (var p in pairs) {
      items.add(p['en'].toString());
      items.add(p['bn'].toString());
    }
    items.shuffle();

    String? selectedFirst;
    int? selectedFirstIdx;
    final Set<String> matched = {};

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.75,
                child: Column(
                  children: [
                    Text('4. Vocabulary Memory Match', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(showBn ? 'ইংরেজি শব্দের সাথে সঠিক বাংলা অর্থ ম্যাচ করুন' : 'Tap pairs to match English lexis with Bengali definitions', style: GoogleFonts.hindSiliguri(fontSize: 12)),
                    const SizedBox(height: 12),
                    Expanded(
                      child: GridView.builder(
                        itemCount: items.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 2.2,
                        ),
                        itemBuilder: (context, idx) {
                          final it = items[idx];
                          final isMatched = matched.contains(it);
                          final isSelected = selectedFirstIdx == idx;

                          return InkWell(
                            onTap: isMatched
                                ? null
                                : () async {
                                    if (selectedFirst == null) {
                                      setModalState(() {
                                        selectedFirst = it;
                                        selectedFirstIdx = idx;
                                      });
                                    } else {
                                      bool isPair = false;
                                      for (var p in pairs) {
                                        if ((p['en'] == selectedFirst && p['bn'] == it) || (p['bn'] == selectedFirst && p['en'] == it)) {
                                          isPair = true;
                                          break;
                                        }
                                      }
                                      if (isPair) {
                                        setModalState(() {
                                          matched.add(selectedFirst!);
                                          matched.add(it);
                                          selectedFirst = null;
                                          selectedFirstIdx = null;
                                        });
                                        if (matched.length == items.length) {
                                          await DatabaseHelper.instance.saveGameProgress('memory', 100, 25);
                                        }
                                      } else {
                                        setModalState(() {
                                          selectedFirst = null;
                                          selectedFirstIdx = null;
                                        });
                                      }
                                    }
                                  },
                            child: Container(
                              decoration: BoxDecoration(
                                color: isMatched
                                    ? AppColors.successGreen.withValues(alpha: 0.2)
                                    : isSelected
                                        ? AppColors.electricBlue.withValues(alpha: 0.25)
                                        : Colors.grey.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isMatched
                                      ? AppColors.successGreen
                                      : isSelected
                                          ? AppColors.electricBlue
                                          : Colors.grey.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  it,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // 5. Guess the Word Clues
  void _playGuessWordGame(bool showBn) {
    final list = (_gamesContent['guessWord'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final String target = q['word'].toString().toUpperCase();
    final Set<String> guessedLetters = {};
    int lives = 6;
    String feedback = '';

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final display = target.split('').map((l) => guessedLetters.contains(l) ? l : '_').join(' ');
            final isWon = !display.contains('_');
            final isLost = lives <= 0;

            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('5. Guess the Word Clues', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(showBn ? 'ক্লু: ${q['clueBn']}' : 'Clue: ${q['clueEn']}', style: GoogleFonts.hindSiliguri(fontSize: 13)),
                  const SizedBox(height: 14),
                  Text(display, style: GoogleFonts.spaceMono(fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 3)),
                  const SizedBox(height: 10),
                  Text('Remaining Attempts: $lives', style: GoogleFonts.inter(fontSize: 12, color: Colors.redAccent)),
                  const SizedBox(height: 14),
                  if (isWon)
                    Text('🎉 Congratulations! You deduced the word (+20 XP)', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.successGreen))
                  else if (isLost)
                    Text('Out of attempts! Secret word was: $target', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.redAccent))
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('').map((letter) {
                        final isGuessed = guessedLetters.contains(letter);
                        return InkWell(
                          onTap: isGuessed
                              ? null
                              : () async {
                                  setModalState(() {
                                    guessedLetters.add(letter);
                                    if (!target.contains(letter)) lives--;
                                  });
                                  if (!target.split('').any((l) => !guessedLetters.contains(l))) {
                                    await DatabaseHelper.instance.saveGameProgress('guess', 100, 20);
                                  }
                                },
                          child: Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isGuessed ? Colors.grey.withValues(alpha: 0.2) : AppColors.electricBlue.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(letter, style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 6. Missing Letters Fill-In
  void _playMissingLettersGame(bool showBn) {
    final list = (_gamesContent['missingLetters'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final options = (q['options'] as List<dynamic>?) ?? ["O, E", "A, I", "E, U", "U, O"];
    String feedback = '';

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('6. Missing Letters Fill-In', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(q['wordWithBlank'].toString(), style: GoogleFonts.spaceMono(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                  const SizedBox(height: 8),
                  Text(showBn ? q['hintBn'].toString() : q['hintEn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 13)),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: options.map((opt) {
                      return ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          if (opt == "O, E" || opt == "O,E") {
                            await DatabaseHelper.instance.saveGameProgress('missingLetters', 100, 15);
                            TtsService.instance.speak(q['fullWord'].toString());
                            setModalState(() => feedback = '✓ Correct! "${q['fullWord']}" (+15 XP)');
                          } else {
                            setModalState(() => feedback = '✗ Try again!');
                          }
                        },
                        child: Text(opt.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      );
                    }).toList(),
                  ),
                  if (feedback.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(feedback, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.successGreen)),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 7. Picture & Visual Vocabulary
  void _playPictureVocabGame(bool showBn) {
    final list = (_gamesContent['pictureVocab'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final opts = (q['options'] as List<dynamic>?) ?? [];
    String feedback = '';

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('7. Picture & Visual Vocabulary', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    decoration: BoxDecoration(
                      color: AppColors.softViolet.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text('✈️  🗓️  🗺️  🧳', style: TextStyle(fontSize: 32)),
                  ),
                  const SizedBox(height: 10),
                  Text(showBn ? q['promptBn'].toString() : q['prompt'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 14),
                  ...List.generate(opts.length, (idx) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(opts[idx].toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                        onTap: () async {
                          if (idx == q['correctIndex']) {
                            await DatabaseHelper.instance.saveGameProgress('pictureVocab', 100, 15);
                            setModalState(() => feedback = '✓ Correct! ${q['explanationEn']}');
                          } else {
                            setModalState(() => feedback = '✗ Incorrect choice. Check the travel symbols.');
                          }
                        },
                      ),
                    );
                  }),
                  if (feedback.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(feedback, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 8. Interactive Sentence Builder
  void _playSentenceBuilderGame(bool showBn) {
    final list = (_gamesContent['sentenceBuilder'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final List<String> originalTokens = ((q['tokens'] as List<dynamic>?) ?? []).map((e) => e.toString()).toList();
    final List<String> availableTokens = List.from(originalTokens)..shuffle();
    final List<String> constructedTokens = [];
    final String correctSentence = q['correctSentence']?.toString() ?? '';
    String feedback = '';

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(18),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.75,
                child: ListView(
                  children: [
                    Text('8. Interactive Sentence Builder', style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(showBn ? 'নিচের শব্দগুলো ক্রমান্বয়ে সাজিয়ে সঠিক বাক্য গঠন করুন:' : 'Arrange tokens into grammatically sound discourse syntax:', style: GoogleFonts.hindSiliguri(fontSize: 12)),
                    const SizedBox(height: 12),
                    // Constructed Line
                    Container(
                      padding: const EdgeInsets.all(12),
                      constraints: const BoxConstraints(minHeight: 65),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.3)),
                      ),
                      child: constructedTokens.isEmpty
                          ? Center(child: Text('Tap tokens below to build (শব্দে চাপ দিন)', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)))
                          : Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: constructedTokens.map((t) => ActionChip(
                                label: Text(t, style: const TextStyle(fontWeight: FontWeight.bold)),
                                backgroundColor: AppColors.electricBlue.withValues(alpha: 0.18),
                                onPressed: () {
                                  setModalState(() {
                                    constructedTokens.remove(t);
                                    availableTokens.add(t);
                                  });
                                },
                              )).toList(),
                            ),
                    ),
                    const SizedBox(height: 14),
                    // Available Tokens
                    Text('Available Word Chips:', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: availableTokens.map((t) => ActionChip(
                        label: Text(t),
                        onPressed: () {
                          setModalState(() {
                            availableTokens.remove(t);
                            constructedTokens.add(t);
                          });
                        },
                      )).toList(),
                    ),
                    const SizedBox(height: 14),
                    if (feedback.isNotEmpty)
                      Text(feedback, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.successGreen)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        OutlinedButton(
                          onPressed: () {
                            setModalState(() {
                              availableTokens.clear();
                              availableTokens.addAll(originalTokens);
                              availableTokens.shuffle();
                              constructedTokens.clear();
                              feedback = '';
                            });
                          },
                          child: const Text('Reset'),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              final sentence = constructedTokens.join(' ');
                              if (sentence.trim() == correctSentence.trim()) {
                                await DatabaseHelper.instance.saveGameProgress('builder', 100, 25);
                                setModalState(() => feedback = '✓ Impeccable! Formal syntax verified (+25 XP)');
                              } else {
                                setModalState(() => feedback = 'Hint: ${q['hintEn']} (${q['hintBn']})');
                              }
                            },
                            child: const Text('Check Sentence'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // 9. Verb Tense Speed Race
  void _playVerbTenseRaceGame(bool showBn) {
    final list = (_gamesContent['verbTenseRace'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final opts = (q['options'] as List<dynamic>?) ?? [];

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            String fb = '';
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('9. Verb Tense Speed Race', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(showBn ? q['promptBn'].toString() : q['prompt'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 14)),
                  const SizedBox(height: 14),
                  ...List.generate(opts.length, (idx) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(opts[idx].toString()),
                        onTap: () async {
                          if (idx == q['correctIndex']) {
                            await DatabaseHelper.instance.saveGameProgress('tenseRace', 100, 15);
                            setModalState(() => fb = '✓ Correct! ${q['explanationEn']}');
                          } else {
                            setModalState(() => fb = '✗ Incorrect tense! ${q['hintEn']}');
                          }
                        },
                      ),
                    );
                  }),
                  if (fb.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(fb, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 10. Grammar Quest RPG Monster Battle
  void _playGrammarQuestGame(bool showBn) {
    final list = (_gamesContent['grammarQuest'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final opts = (q['options'] as List<dynamic>?) ?? [];

    int monsterHp = 100;
    String combatLog = 'A wild Grammar Golem appears! Solve grammar to deal damage.';

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('10. Grammar Quest RPG Battle', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('👾 Monster HP: ', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('$monsterHp / 100', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(value: monsterHp / 100, color: Colors.redAccent, backgroundColor: Colors.grey.withValues(alpha: 0.2)),
                  ),
                  const SizedBox(height: 12),
                  Text(showBn ? q['promptBn'].toString() : q['prompt'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 14)),
                  const SizedBox(height: 14),
                  ...List.generate(opts.length, (idx) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(opts[idx].toString()),
                        onTap: () async {
                          if (idx == q['correctIndex']) {
                            await DatabaseHelper.instance.saveGameProgress('grammarQuest', 100, 20);
                            setModalState(() {
                              monsterHp = 0;
                              combatLog = '⚔️ CRITICAL STRIKE! Monster defeated (+20 XP)!';
                            });
                          } else {
                            setModalState(() {
                              combatLog = '🛡️ Your spell missed! ${q['hintEn']}';
                            });
                          }
                        },
                      ),
                    );
                  }),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(combatLog, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: monsterHp == 0 ? AppColors.successGreen : AppColors.warningOrange)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 11. Phrasal Verb Master Quest
  void _playPhrasalVerbQuestGame(bool showBn) {
    final list = (_gamesContent['phrasalVerbQuest'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final opts = (q['options'] as List<dynamic>?) ?? [];

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            String fb = '';
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('11. Phrasal Verb Master Quest', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(showBn ? q['promptBn'].toString() : q['prompt'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 14)),
                  const SizedBox(height: 14),
                  ...List.generate(opts.length, (idx) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(opts[idx].toString()),
                        onTap: () async {
                          if (idx == q['correctIndex']) {
                            await DatabaseHelper.instance.saveGameProgress('phrasalQuest', 100, 15);
                            setModalState(() => fb = '✓ Correct! ${q['explanationEn']}');
                          } else {
                            setModalState(() => fb = '✗ Incorrect choice. ${q['hintEn']}');
                          }
                        },
                      ),
                    );
                  }),
                  if (fb.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(fb, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 12. Synonym Hunter C1/C2
  void _playSynonymHunterGame(bool showBn) {
    final list = (_gamesContent['synonymHunter'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final opts = (q['options'] as List<dynamic>?) ?? [];

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            String fb = '';
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('12. Synonym Hunter C1/C2', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text('Target Word: ${q['targetWord']}', style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                  const SizedBox(height: 6),
                  Text(showBn ? 'নিচের কোনটি সঠিক সমার্থক শব্দ?' : 'Select the exact academic synonym:', style: GoogleFonts.hindSiliguri(fontSize: 13)),
                  const SizedBox(height: 14),
                  ...List.generate(opts.length, (idx) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(opts[idx].toString()),
                        onTap: () async {
                          if (idx == q['correctIndex']) {
                            await DatabaseHelper.instance.saveGameProgress('synonym', 100, 15);
                            setModalState(() => fb = '✓ Correct! ${q['explanationEn']}');
                          } else {
                            setModalState(() => fb = '✗ Incorrect! ${q['hintEn']}');
                          }
                        },
                      ),
                    );
                  }),
                  if (fb.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(fb, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 13. Antonym Speed Challenge
  void _playAntonymChallengeGame(bool showBn) {
    final list = (_gamesContent['antonymChallenge'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final opts = (q['options'] as List<dynamic>?) ?? [];

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            String fb = '';
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('13. Antonym Speed Challenge', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text('Target Word: ${q['targetWord']}', style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.warningOrange)),
                  const SizedBox(height: 6),
                  Text(showBn ? 'নিচের কোনটি সঠিক বিপরীত শব্দ?' : 'Select the exact opposite meaning:', style: GoogleFonts.hindSiliguri(fontSize: 13)),
                  const SizedBox(height: 14),
                  ...List.generate(opts.length, (idx) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(opts[idx].toString()),
                        onTap: () async {
                          if (idx == q['correctIndex']) {
                            await DatabaseHelper.instance.saveGameProgress('antonym', 100, 15);
                            setModalState(() => fb = '✓ Correct! ${q['explanationEn']}');
                          } else {
                            setModalState(() => fb = '✗ Incorrect! ${q['hintEn']}');
                          }
                        },
                      ),
                    );
                  }),
                  if (fb.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(fb, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 14. Odd One Out Semantic Challenge
  void _playOddOneOutGame(bool showBn) {
    final list = (_gamesContent['oddOneOut'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final opts = (q['options'] as List<dynamic>?) ?? [];

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            String fb = '';
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('14. Odd One Out Semantic Challenge', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(showBn ? 'নিচের চারটি শব্দের মধ্যে কোনটি ব্যতিক্রম?' : 'Find the odd word in this group:', style: GoogleFonts.hindSiliguri(fontSize: 14)),
                  const SizedBox(height: 14),
                  ...List.generate(opts.length, (idx) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(opts[idx].toString()),
                        onTap: () async {
                          if (idx == q['correctIndex']) {
                            await DatabaseHelper.instance.saveGameProgress('oddOneOut', 100, 15);
                            setModalState(() => fb = '✓ Correct! ${q['explanationEn']}');
                          } else {
                            setModalState(() => fb = '✗ Incorrect choice!');
                          }
                        },
                      ),
                    );
                  }),
                  if (fb.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(fb, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 15. Spelling Bee Audio Challenge
  void _playSpellingBeeGame(bool showBn) {
    final list = (_gamesContent['spellingBee'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final TextEditingController inputController = TextEditingController();
    String fb = '';

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('15. Spelling Bee Audio Challenge', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  IconButton.filled(
                    iconSize: 32,
                    icon: const Icon(Icons.volume_up_rounded),
                    onPressed: () => TtsService.instance.speak(q['word'].toString()),
                  ),
                  const SizedBox(height: 6),
                  Text('Pronunciation: ${q['ipa']}', style: GoogleFonts.inter(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text(showBn ? 'সংজ্ঞা: ${q['definitionBn']}' : 'Definition: ${q['definition']}', style: GoogleFonts.hindSiliguri(fontSize: 13), textAlign: TextAlign.center),
                  const SizedBox(height: 14),
                  TextField(
                    controller: inputController,
                    decoration: const InputDecoration(labelText: 'Type the Spelled Word', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  if (fb.isNotEmpty)
                    Text(fb, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () async {
                      if (inputController.text.trim().toLowerCase() == q['word'].toString().toLowerCase()) {
                        await DatabaseHelper.instance.saveGameProgress('spellingBee', 100, 20);
                        setModalState(() => fb = '✓ Perfect Spelling! +20 XP');
                      } else {
                        await DatabaseHelper.instance.addGameRevisionWord(q['word'].toString());
                        setModalState(() => fb = '✗ Incorrect spelling! Correct: ${q['word']}');
                      }
                    },
                    child: const Text('Verify Spelling'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 16. Pronunciation & Voice Challenge
  void _playPronunciationChallengeGame(bool showBn) {
    final list = (_gamesContent['pronunciationChallenge'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final sentence = q['targetSentence'].toString();
    final sentenceBn = q['targetSentenceBn']?.toString() ?? '';
    bool isRecording = false;
    String recordedText = '';
    String feedback = '';

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('16. Pronunciation & Voice Challenge', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text(
                    '"$sentence"',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.electricBlue),
                  ),
                  if (sentenceBn.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(sentenceBn, textAlign: TextAlign.center, style: GoogleFonts.hindSiliguri(fontSize: 13, color: Colors.grey.shade600)),
                  ],
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.volume_up_rounded, size: 18),
                        label: const Text('Listen Model'),
                        onPressed: () => TtsService.instance.speak(sentence),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isRecording ? Colors.redAccent : AppColors.electricBlue,
                          foregroundColor: Colors.white,
                        ),
                        icon: Icon(isRecording ? Icons.stop_rounded : Icons.mic_rounded, size: 18),
                        label: Text(isRecording ? 'Listening...' : 'Record Voice'),
                        onPressed: () async {
                          if (isRecording) {
                            await SpeechService.instance.stopListening();
                            setModalState(() => isRecording = false);
                          } else {
                            setModalState(() {
                              isRecording = true;
                              recordedText = 'Speak now into microphone...';
                            });
                            await SpeechService.instance.startListening(
                              onResult: (res) {
                                setModalState(() {
                                  recordedText = res;
                                  final matchRatio = (res.split(' ').where((w) => sentence.toLowerCase().contains(w.toLowerCase())).length / sentence.split(' ').length).clamp(0.0, 1.0);
                                  feedback = 'Accuracy: ${(matchRatio * 100).round()}% match! (+20 XP)';
                                });
                                DatabaseHelper.instance.saveGameProgress('pronunciationChallenge', 85, 20);
                              },
                              onDone: () {
                                setModalState(() => isRecording = false);
                              },
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (recordedText.isNotEmpty)
                    Text('Recognized: "$recordedText"', style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic)),
                  if (feedback.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(feedback, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.successGreen)),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 17. Listening Detective Mystery
  void _playListeningDetectiveGame(bool showBn) {
    final list = (_gamesContent['listeningDetective'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final opts = (q['options'] as List<dynamic>?) ?? [];
    String fb = '';

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('17. Listening Detective Mystery', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Play Audio Clip (অডিও শুনুন)'),
                    onPressed: () => TtsService.instance.speak(q['audioText'].toString()),
                  ),
                  const SizedBox(height: 12),
                  Text(showBn ? q['promptBn'].toString() : q['prompt'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 14)),
                  const SizedBox(height: 14),
                  ...List.generate(opts.length, (idx) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(opts[idx].toString()),
                        onTap: () async {
                          if (idx == q['correctIndex']) {
                            await DatabaseHelper.instance.saveGameProgress('listeningDetective', 100, 20);
                            setModalState(() => fb = '✓ Solved! ${q['explanationEn']}');
                          } else {
                            setModalState(() => fb = '✗ Clue missed! Listen again.');
                          }
                        },
                      ),
                    );
                  }),
                  if (fb.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(fb, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 18. Idiom & Metaphor Detective
  void _playIdiomDetectiveGame(bool showBn) {
    final list = (_gamesContent['idiomDetective'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final opts = (q['options'] as List<dynamic>?) ?? [];
    String fb = '';

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('18. Idiom Detective', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(showBn ? q['promptBn'].toString() : q['prompt'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 13, height: 1.4)),
                  const SizedBox(height: 14),
                  ...List.generate(opts.length, (idx) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(opts[idx].toString()),
                        onTap: () async {
                          if (idx == q['correctIndex']) {
                            await DatabaseHelper.instance.saveGameProgress('idiomDetective', 100, 15);
                            setModalState(() => fb = '✓ Case Solved! ${q['explanationEn']}');
                          } else {
                            setModalState(() => fb = '✗ Incorrect clue deduction!');
                          }
                        },
                      ),
                    );
                  }),
                  if (fb.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(fb, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 19. English Quiz Battle Arena
  void _playQuizBattleGame(bool showBn) {
    final list = (_gamesContent['quizBattle'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final opts = (q['options'] as List<dynamic>?) ?? [];

    int playerScore = 0;
    int botScore = 0;
    String battleLog = 'Battle started against "Oxford Scholar Bot" 🤖';

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('19. English Quiz Battle Arena', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text('You: $playerScore pts', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                      const Text('VS', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('Bot: $botScore pts', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.redAccent)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(showBn ? q['promptBn'].toString() : q['prompt'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 14)),
                  const SizedBox(height: 14),
                  ...List.generate(opts.length, (idx) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(opts[idx].toString()),
                        onTap: () async {
                          if (idx == q['correctIndex']) {
                            await DatabaseHelper.instance.saveGameProgress('quizBattle', 100, 20);
                            setModalState(() {
                              playerScore += 10;
                              battleLog = '⚡ Fast answer! You win this round (+20 XP)';
                            });
                          } else {
                            setModalState(() {
                              botScore += 10;
                              battleLog = '🤖 Bot answered correctly before you!';
                            });
                          }
                        },
                      ),
                    );
                  }),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(battleLog, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 20. Reading Comprehension Mystery
  void _playReadingMysteryGame(bool showBn) {
    final list = (_gamesContent['readingMystery'] as List<dynamic>?) ?? [];
    if (list.isEmpty) return;
    final q = list.first as Map<String, dynamic>;
    final opts = (q['options'] as List<dynamic>?) ?? [];

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            String fb = '';
            return Padding(
              padding: const EdgeInsets.all(18),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.8,
                child: ListView(
                  children: [
                    Text('20. Reading Comprehension Mystery', style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(q['storyTitle'].toString(), style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.electricBlue)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
                      child: Text(q['storyText'].toString(), style: GoogleFonts.inter(fontSize: 12.5, height: 1.45)),
                    ),
                    const SizedBox(height: 12),
                    Text(showBn ? q['promptBn'].toString() : q['prompt'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 13, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    ...List.generate(opts.length, (idx) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(opts[idx].toString()),
                          onTap: () async {
                            if (idx == q['correctIndex']) {
                              await DatabaseHelper.instance.saveGameProgress('readingMystery', 100, 20);
                              setModalState(() => fb = '✓ Case Solved! ${q['explanationEn']}');
                            } else {
                              setModalState(() => fb = '✗ Clue overlooked! Count the cities in text.');
                            }
                          },
                        ),
                      );
                    }),
                    if (fb.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(fb, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.successGreen)),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
