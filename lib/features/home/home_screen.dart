import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/audio/tts_service.dart';
import '../../core/database/database_helper.dart';
import '../../core/providers/learning_mode_provider.dart';
import '../../core/providers/user_profile_provider.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/learning_mode_selector.dart';
import '../../shared/widgets/liquid_glass.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Map<String, dynamic>? _todaysWord;
  Map<String, dynamic> _streakData = {
    'currentStreak': 1,
    'bestStreak': 1,
    'wordsLearnedCount': 0,
    'xpPoints': 120,
    'selectedLevel': 'Intermediate (B1)',
    'selectedAcademicTrack': 'O Level (1123)',
    'selectedBoard': 'Cambridge International',
    'selectedSession': 'May/June 2026',
    'dailyGoalMinutes': 20,
  };
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final words = await DatabaseHelper.instance.getVocabularyWords();
    final streak = await DatabaseHelper.instance.getUserStreak();

    if (mounted) {
      setState(() {
        if (words.isNotEmpty) {
          _todaysWord = words.first;
        }
        _streakData = streak;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final learningMode = ref.watch(learningModeProvider);
    final showBn = learningMode != LearningMode.immersion;
    final xp = (_streakData['xpPoints'] as int?) ?? 120;
    final wordsCount = (_streakData['wordsLearnedCount'] as int?) ?? 0;
    final dailyProgress = ((xp % 200) / 200.0).clamp(0.15, 1.0);

    final userProfile = ref.watch(userProfileProvider);
    final shortName = userProfile.name.split(' ').first;

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.midnightNavy,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.electricBlue.withValues(alpha: 0.4),
                  width: 1.5,
                ),
              ),
              child: Image.asset(
                'assets/brand/wordly-symbol.png',
                width: 24,
                height: 24,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n?.appTitle ?? 'Wordly',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 19,
                    ),
                  ),
                  Text(
                    'Learn Beyond Words. • IT Amadersomaj Inc.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(fontSize: 10.5, color: AppColors.electricBlue),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Educational Game Center (20 Native Games)',
            onPressed: () => context.push('/games'),
            icon: const Icon(Icons.sports_esports_rounded, color: AppColors.warningOrange),
          ),
          IconButton(
            tooltip: 'Academic & O/A Level Hub',
            onPressed: () => context.push('/academic'),
            icon: const Icon(Icons.account_balance_rounded, color: AppColors.electricBlue),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.warningOrange.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: AppColors.warningOrange.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.local_fire_department_rounded,
                        color: AppColors.warningOrange, size: 16),
                    const SizedBox(width: 3),
                    Text(
                      '${_streakData['currentStreak'] ?? 1}d',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: AppColors.warningOrange,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Personalized Greeting & Learning Mode Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Hello, $shortName! ${userProfile.avatarEmoji}',
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Flexible(
                        child: LearningModeSelector(isCompact: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 2. Continue Learning + Daily Learning Goal & Streak Glass Hero Card
                  GlassCard(
                    enableBlur: true,
                    tintColor: AppColors.electricBlue,
                    borderRadius: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _GlassPill(label: 'Level: ${_streakData['selectedLevel'] ?? 'B1'}'),
                            _GlassPill(label: 'Syllabus: ${_streakData['selectedAcademicTrack'] ?? 'O Level 1123'}'),
                            _GlassPill(label: '$xp XP'),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          showBn
                              ? 'স্কুল, কেমব্রিজ O/A Level এবং IELTS/TOEFL পূর্ণাঙ্গ প্রস্তুতি'
                              : 'Complete Academic & International English Mastery',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          showBn
                              ? 'আপনার দৈনিক লক্ষ্য এবং সিলেবাস অনুযায়ী অধ্যায়গুলো অনুশীলন চালিয়ে যান।'
                              : 'Continue your personalized syllabus pathway, grammar mastery, and timed mock assessments.',
                          style: GoogleFonts.hindSiliguri(fontSize: 13),
                        ),
                        const SizedBox(height: 14),
                        GlassProgressBar(
                          progress: dailyProgress,
                          label: showBn ? 'দৈনিক শিক্ষা লক্ষ্য (Daily Learning Goal)' : 'Daily Learning Goal (20 mins)',
                          trailingText: '${(dailyProgress * 100).round()}% Complete',
                          color: AppColors.electricBlue,
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            GlassButton(
                              icon: Icons.play_arrow_rounded,
                              label: l10n?.continueLearning ?? 'Continue Learning',
                              onPressed: () => context.go('/learn'),
                            ),
                            GlassButton(
                              icon: Icons.auto_awesome_rounded,
                              label: 'AI Writing Assistant',
                              color: AppColors.softViolet,
                              isOutlined: true,
                              onPressed: () => context.push('/ai-writing-assistant'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 2.1 Start Your Zero-to-Hero Journey (Bangla Speakers Foundation)
                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6), Color(0xFF6366F1)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.electricBlue.withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 22),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    showBn ? 'শূন্য থেকে হিরো: মৌলিক ইংরেজি যাত্রা' : 'Start Your Zero-to-Hero Journey',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    'Start from Zero. Become Fluent.',
                                    style: GoogleFonts.inter(fontSize: 11, color: Colors.white70),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          showBn
                              ? 'ইংরেজি বর্ণমালা (A-Z) থেকে শুরু করে ফনিক্স, উচ্চারণ, ১০০টি প্রাত্যহিক বাক্য এবং CEFR A1-C2 সম্পূর্ণ মাস্টার ক্লাস।'
                              : 'From English Alphabet A-Z to Phonics, Pronunciation, Sight Words & 9-Stage CEFR A0 to C2 Fluency Roadmap.',
                          style: GoogleFonts.hindSiliguri(fontSize: 13, color: Colors.white.withValues(alpha: 0.95), height: 1.4),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF1E3A8A),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                          ),
                          icon: const Icon(Icons.school_rounded, size: 18),
                          label: Text(
                            showBn ? 'শূন্য থেকে স্টুডিও শুরু করুন' : 'Enter Zero-to-Hero Studio',
                            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          onPressed: () => context.push('/zero-to-hero'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 2.5 Personalized Learning Engine & Exam Countdown Card
                  GlassCard(
                    padding: const EdgeInsets.all(14),
                    tintColor: AppColors.softViolet,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.psychology_rounded, color: AppColors.softViolet, size: 22),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                showBn ? 'পার্সোনালাইজড লার্নিং ইঞ্জিন ও উইকনেস অ্যানালাইসিস' : 'Personalized Learning Engine & Weakness Diagnosis',
                                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.softViolet),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          showBn
                              ? '• শিক্ষার্থীর দুর্বলতা: Subject-Verb Agreement, Inverted Conditionals ও Summary Word Limit\n'
                                '• আজকের প্রেসক্রিপশন: Conditional Sentences লেসন + ৫টি SM-2 ফ্ল্যাশকার্ড রিভিশন\n'
                                '• লক্ষ্যমাত্রা পরীক্ষা: Cambridge O Level (1123) May/June 2026 (বাকি ১৭৬ দিন)'
                              : '• Diagnosed Focus: Inverted Conditionals, Relative Clauses & Summary Length Discipline\n'
                                '• Daily Prescription: 1 Core Lesson + 5 Overdue SM-2 Vocabulary Flashcards\n'
                                '• Target Exam: Cambridge O/A Level May/June 2026 (~176 Days Remaining)',
                          style: GoogleFonts.inter(fontSize: 12.5, height: 1.5),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.school_rounded, size: 16),
                          label: Text(showBn ? 'নির্ধারিত রিভিশন শুরু করুন' : 'Begin Prescribed Revision'),
                          onPressed: () => context.go('/learn'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 3. Learning Progress Summary Stat Panels
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 600 ? 4 : 2;
                      return GridView.count(
                        crossAxisCount: cols,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1.65,
                        children: [
                          GlassStatPanel(
                            title: 'Daily Streak',
                            value: '${_streakData['currentStreak'] ?? 1} Days',
                            icon: Icons.local_fire_department_rounded,
                            color: AppColors.warningOrange,
                            onTap: () => context.go('/progress'),
                          ),
                          GlassStatPanel(
                            title: 'Total XP',
                            value: '$xp XP',
                            icon: Icons.bolt_rounded,
                            color: AppColors.softViolet,
                            onTap: () => context.go('/progress'),
                          ),
                          GlassStatPanel(
                            title: 'Words Mastered',
                            value: '$wordsCount',
                            icon: Icons.style_rounded,
                            color: AppColors.electricBlue,
                            onTap: () => context.go('/learn'),
                          ),
                          GlassStatPanel(
                            title: 'Target Track',
                            value: 'O/A & IELTS',
                            icon: Icons.workspace_premium_rounded,
                            color: AppColors.successGreen,
                            onTap: () => context.push('/academic'),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // 4. Academic Learning, O/A Level & IELTS/TOEFL Shortcuts
                  Text(
                    showBn
                        ? 'একাডেমিক, O/A Level এবং IELTS/TOEFL শর্টকাট'
                        : 'Academic, O/A Level & Exam Prep Shortcuts',
                    style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  GlassCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        _ShortcutRow(
                          icon: Icons.rocket_launch_rounded,
                          title: 'Zero-to-Hero English Studio (A0 - C2)',
                          subtitle: showBn
                              ? 'বর্ণমালা A-Z, ফনিক্স, প্রাত্যহিক সম্ভাষণ ও ৯-ধাপের সম্পূর্ণ শিক্ষা রোডম্যাপ'
                              : 'Alphabet A-Z, Phonics Lab, Daily Greetings & 9-Stage CEFR Roadmap',
                          color: AppColors.electricBlue,
                          onTap: () => context.push('/zero-to-hero'),
                        ),
                        const Divider(height: 16),
                        _ShortcutRow(
                          icon: Icons.assignment_rounded,
                          title: '1,000+ Mock Test System (Exam Engine)',
                          subtitle: showBn
                              ? '১,১৫০+ ফুল-লেংথ মক টেস্ট, নেগেটিভ মার্কিং, কাউন্টডাউন টাইমার ও এআই রেজাল্ট'
                              : '1,150+ Full-length Tests, Negative Marking, Timed CBT & AI Performance Analytics',
                          color: AppColors.electricBlue,
                          onTap: () => context.push('/mock-tests'),
                        ),
                        const Divider(height: 16),
                        _ShortcutRow(
                          icon: Icons.edit_note_rounded,
                          title: 'AI Writing Assistant & Evaluator',
                          subtitle: showBn
                              ? 'Essay, Paragraph, Letter, Report ও Summary-এর Grammar ও Coherence যাচাই'
                              : 'AI Evaluator for Essay, Letter, Report & Summary with Rubrics & Model Answer',
                          color: AppColors.electricBlue,
                          onTap: () => context.push('/ai-writing-assistant'),
                        ),
                        const Divider(height: 16),
                        _ShortcutRow(
                          icon: Icons.local_library_rounded,
                          title: 'Interactive Digital Library (Tap-to-Define)',
                          subtitle: showBn
                              ? 'ইংরেজি গল্প, প্রবন্ধ ও সংবাদের প্রতিটি শব্দে ট্যাপ করে তাৎক্ষণিক অর্থ দেখা'
                              : 'Classic excerpts, articles & comprehension with interactive word definition',
                          color: AppColors.softViolet,
                          onTap: () => context.push('/digital-library'),
                        ),
                        const Divider(height: 16),
                        _ShortcutRow(
                          icon: Icons.record_voice_over_rounded,
                          title: 'AI Conversation Partner (Spoken & Interview)',
                          subtitle: showBn
                              ? 'জব ইন্টারভিউ, এয়ারপোর্ট, বিজনেস ও রিয়েল-লাইফ কথপোকথন অনুশীলন'
                              : 'Interactive voice role-play for Job Interviews, Travel & Business meetings',
                          color: AppColors.successGreen,
                          onTap: () => context.push('/conversation-partner'),
                        ),
                        const Divider(height: 16),
                        _ShortcutRow(
                          icon: Icons.menu_book_rounded,
                          title: 'Vocabulary Master System & Personal Notebook',
                          subtitle: showBn
                              ? '১০,০০০+ শব্দসম্ভার, English to Bengali ডিকশনারি ও ব্যক্তিগত নোটবুক'
                              : '10,000+ Lexicon, EN ⇄ BN Dictionary & Personal Vocabulary Notebook',
                          color: AppColors.skyCyan,
                          onTap: () => context.push('/dictionary-notebook'),
                        ),
                        const Divider(height: 16),
                        _ShortcutRow(
                          icon: Icons.sports_esports_rounded,
                          title: 'Educational Game Center (20 Native Games)',
                          subtitle: showBn
                              ? '২০টি ইন্টারঅ্যাক্টিভ পাজল, টেন্স রেস, মেমোরি ও কুইজ ব্যাটেল'
                              : '20 Interactive Puzzles, Word Scramble, Tense Race & Quiz Battles',
                          color: AppColors.warningOrange,
                          onTap: () => context.push('/games'),
                        ),
                        const Divider(height: 16),
                        _ShortcutRow(
                          icon: Icons.school_rounded,
                          title: 'O Level (1123) & IGCSE (0500) Dashboard',
                          subtitle: showBn
                              ? 'পেপার ১ কমপ্রিহেনশন, সামারি ও পেপার ২ ডিরেক্টেড রাইটিং'
                              : 'Paper 1 Comprehension & Summary • Paper 2 Directed Writing & Composition',
                          color: AppColors.electricBlue,
                          onTap: () => context.push('/academic'),
                        ),
                        const Divider(height: 16),
                        _ShortcutRow(
                          icon: Icons.account_balance_rounded,
                          title: 'AS & A Level (9093 / 9695) & Edexcel IAL',
                          subtitle: showBn
                              ? 'টেক্সট অ্যানালাইসিস, স্টাইলিস্টিক কমেন্টারি ও সাহিত্য সমালোচনা'
                              : 'Stylistic Commentary • Text & Discourse Analysis • Literary Interpretation',
                          color: AppColors.softViolet,
                          onTap: () => context.push('/academic'),
                        ),
                        const Divider(height: 16),
                        _ShortcutRow(
                          icon: Icons.timer_rounded,
                          title: 'IELTS, TOEFL iBT, PTE, Duolingo & Digital SAT',
                          subtitle: showBn
                              ? 'টাইমড মক টেস্ট, রাইটিং রুব্রিক এবং ব্যান্ড ৮.৫+ মডেল উত্তর'
                              : 'Timed Mock Tests • Assessment Rubrics • Band 8.5+ Model Responses',
                          color: AppColors.successGreen,
                          onTap: () => context.push('/academic'),
                        ),
                        const Divider(height: 16),
                        _ShortcutRow(
                          icon: Icons.construction_rounded,
                          title: 'Additional Learning Tools & OCR Scanner',
                          subtitle: showBn
                              ? 'ক্যামেরা ওসিআর ডিকশনারি, ক্লিপবোর্ড লুকআপ, টাইপিং স্পিড ও ব্যক্তিগত নোটবুক'
                              : 'Camera OCR Scanner, Instant Clipboard Dictionary, Typing Speed & Personal Notes',
                          color: AppColors.warningOrange,
                          onTap: () => context.push('/additional-tools'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 5. Vocabulary of the Day (with GlassAudioPlayer)
                  Text(
                    l10n?.wordOfTheDay ?? 'Vocabulary of the Day',
                    style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  if (_todaysWord != null)
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _todaysWord!['word'].toString(),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.electricBlue,
                                      ),
                                    ),
                                    Text(
                                      '${_todaysWord!['ipa']} • ${_todaysWord!['partOfSpeech']} • ${_todaysWord!['level']}',
                                      style: GoogleFonts.inter(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              Chip(
                                label: Text(
                                  _todaysWord!['category'].toString(),
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                          if (showBn && _todaysWord!['meaningBn'] != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              'বাংলা অর্থ: ${_todaysWord!['meaningBn']}',
                              style: GoogleFonts.hindSiliguri(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.successGreen,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Text(_todaysWord!['definition'].toString(), style: GoogleFonts.inter(fontSize: 13.5)),
                          const SizedBox(height: 6),
                          Text(
                            '"${_todaysWord!['example']}"',
                            style: GoogleFonts.inter(fontSize: 12.5, fontStyle: FontStyle.italic),
                          ),
                          if (showBn && _todaysWord!['exampleBn'] != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'অনুবাদ: "${_todaysWord!['exampleBn']}"',
                              style: GoogleFonts.hindSiliguri(fontSize: 12.5, color: AppColors.electricBlue),
                            ),
                          ],
                          const SizedBox(height: 12),
                          GlassAudioPlayer(
                            title: 'Pronounce "${_todaysWord!['word']}"',
                            subtitle: 'Native English TTS Audio Engine',
                            onPlay: () => TtsService.instance.speak(_todaysWord!['word'].toString()),
                            onStop: () => TtsService.instance.stop(),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),

                  // 6. Quick Practice & Recommended Lessons
                  Text(
                    showBn ? 'দ্রুত অনুশীলন ও প্রস্তাবিত লেসন' : 'Quick Practice & Recommended Lessons',
                    style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isVerySmall = constraints.maxWidth < 340;
                      return Row(
                        children: [
                          Expanded(
                            child: GlassCard(
                              padding: EdgeInsets.symmetric(horizontal: isVerySmall ? 6 : 10, vertical: 12),
                              onTap: () => context.go('/learn'),
                              child: Column(
                                children: [
                                  const Icon(Icons.auto_stories_rounded, color: AppColors.electricBlue, size: 24),
                                  const SizedBox(height: 6),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text('20 Grammar', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 12.5)),
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text('Tenses & Clauses', style: GoogleFonts.inter(fontSize: 10.5)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: GlassCard(
                              padding: EdgeInsets.symmetric(horizontal: isVerySmall ? 6 : 10, vertical: 12),
                              onTap: () => context.go('/practice'),
                              child: Column(
                                children: [
                                  const Icon(Icons.mic_rounded, color: AppColors.softViolet, size: 24),
                                  const SizedBox(height: 6),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text('Spoken Lab', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 12.5)),
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text('Role-Play & TTS', style: GoogleFonts.inter(fontSize: 10.5)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: GlassCard(
                              padding: EdgeInsets.symmetric(horizontal: isVerySmall ? 6 : 10, vertical: 12),
                              onTap: () => context.go('/practice'),
                              child: Column(
                                children: [
                                  const Icon(Icons.extension_rounded, color: AppColors.successGreen, size: 24),
                                  const SizedBox(height: 6),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text('Writing Lab', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 12.5)),
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text('Sentence Builder', style: GoogleFonts.inter(fontSize: 10.5)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  final String label;
  const _GlassPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.electricBlue.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.electricBlue,
        ),
      ),
    );
  }
}

class _ShortcutRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ShortcutRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.hindSiliguri(fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: AppColors.electricBlue),
          ],
        ),
      ),
    );
  }
}
