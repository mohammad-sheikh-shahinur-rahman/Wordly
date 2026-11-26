import '../../shared/widgets/liquid_glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/audio/tts_service.dart';
import '../../core/database/database_helper.dart';
import '../../core/providers/learning_mode_provider.dart';
import '../../core/speech/speech_service.dart';

class PracticeHubScreen extends ConsumerStatefulWidget {
  const PracticeHubScreen({super.key});

  @override
  ConsumerState<PracticeHubScreen> createState() => _PracticeHubScreenState();
}

class _PracticeHubScreenState extends ConsumerState<PracticeHubScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;

  List<dynamic> _dialogues = [];
  List<dynamic> _passages = [];
  Map<String, dynamic> _writingData = {};
  List<dynamic> _quizzes = [];

  // Speaking State
  bool _isListening = false;
  String _recognizedSpeech = '';
  int _selectedDialogueIdx = 0;
  String _targetSentence = "While generative tools accelerate literature discovery, critical reading remains vital.";

  // Sentence Builder State
  int _currentSbIdx = 0;
  List<String> _builtTokens = [];
  String _sbFeedback = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadPracticeAssets();
  }

  Future<void> _loadPracticeAssets() async {
    final dialogues = await DatabaseHelper.instance.loadDialogues();
    final passages = await DatabaseHelper.instance.loadPassages();
    final writing = await DatabaseHelper.instance.loadWritingData();
    final quizzes = await DatabaseHelper.instance.loadQuizzes();

    if (mounted) {
      setState(() {
        _dialogues = dialogues;
        _passages = passages;
        _writingData = writing;
        _quizzes = quizzes;
        _isLoading = false;
      });
    }
  }

  void _toggleSpeechRecognition() async {
    if (_isListening) {
      await SpeechService.instance.stopListening();
      setState(() => _isListening = false);
    } else {
      setState(() {
        _isListening = true;
        _recognizedSpeech = 'Listening... Speak clearly into the microphone.';
      });

      await SpeechService.instance.startListening(
        onResult: (text) {
          setState(() => _recognizedSpeech = text);
        },
        onDone: () {
          setState(() => _isListening = false);
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final learningMode = ref.watch(learningModeProvider);
    final showBn = learningMode != LearningMode.immersion;

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Text(
          showBn ? 'প্র্যাকটিস ল্যাব (Practice Lab)' : 'Multi-Skill Practice Lab',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'Educational Game Center (20 Native Games)',
            onPressed: () => context.push('/games'),
            icon: const Icon(Icons.sports_esports_rounded, color: AppColors.warningOrange),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.electricBlue,
          labelColor: AppColors.electricBlue,
          unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 12),
          tabs: const [
            Tab(icon: Icon(Icons.mic_rounded), text: 'Spoken & Role-Play'),
            Tab(icon: Icon(Icons.headphones_rounded), text: 'Listening Lab'),
            Tab(icon: Icon(Icons.menu_book_rounded), text: 'Reading & Craft'),
            Tab(icon: Icon(Icons.extension_rounded), text: 'Sentence & Writing'),
            Tab(icon: Icon(Icons.quiz_rounded), text: 'Quizzes & Placement'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildSpeakingTab(isDark, showBn),
                _buildListeningTab(isDark, showBn),
                _buildReadingTab(isDark, showBn),
                _buildWritingAndBuilderTab(isDark, showBn),
                _buildQuizzesTab(isDark, showBn),
              ],
            ),
    );
  }

  Widget _buildSpeakingTab(bool isDark, bool showBn) {
    final activeDialogue = _dialogues.isNotEmpty ? _dialogues[_selectedDialogueIdx] as Map<String, dynamic> : null;
    final dailySentences = (activeDialogue?['dailySentences'] as List<dynamic>?) ?? [];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // AI Conversation Partner Launch Banner
        Card(
          color: AppColors.electricBlue.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.record_voice_over_rounded, color: AppColors.electricBlue, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Conversation Partner',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.electricBlue),
                      ),
                      Text(
                        showBn ? 'জব ইন্টারভিউ ও রিয়েল-লাইফ কথপোকথন ভয়েস পার্টনার' : 'Interactive role-play for Job Interviews & Travel',
                        style: GoogleFonts.hindSiliguri(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () => context.push('/conversation-partner'),
                  child: const Text('Start'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'Pronunciation & Fluency Evaluator',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.electricBlue),
                ),
                const SizedBox(height: 8),
                Text(
                  '"$_targetSentence"',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => TtsService.instance.speak(_targetSentence),
                      icon: const Icon(Icons.volume_up_rounded),
                      label: const Text('Listen Native TTS'),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isListening ? AppColors.errorRed : AppColors.softViolet,
                      ),
                      onPressed: _toggleSpeechRecognition,
                      icon: Icon(_isListening ? Icons.stop_rounded : Icons.mic_rounded),
                      label: Text(_isListening ? 'Stop' : 'Speak Now'),
                    ),
                  ],
                ),
                if (_recognizedSpeech.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('Recognized: $_recognizedSpeech', style: GoogleFonts.inter(fontSize: 13)),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          showBn ? 'ডেইলি কনভারসেশন ও স্পোকেন ফ্রেজ (ট্যাপ করে শুনুন)' : 'Daily Spoken & Academic Phrases (Tap to Practice)',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        const SizedBox(height: 8),
        ...dailySentences.map((ds) {
          final d = ds as Map<String, dynamic>;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(d['en'].toString(), style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14)),
              subtitle: showBn ? Text(d['bn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.electricBlue)) : null,
              trailing: IconButton(
                icon: const Icon(Icons.play_circle_fill_rounded, color: AppColors.electricBlue),
                onPressed: () {
                  setState(() => _targetSentence = d['en'].toString());
                  TtsService.instance.speak(d['en'].toString());
                },
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildListeningTab(bool isDark, bool showBn) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _dialogues.length,
      itemBuilder: (context, index) {
        final dlg = _dialogues[index] as Map<String, dynamic>;
        final script = (dlg['script'] as List<dynamic>?) ?? [];
        final questions = (dlg['questions'] as List<dynamic>?) ?? [];

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(dlg['title'].toString(), style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    const SizedBox(width: 8),
                    Chip(label: Text('${dlg['level']} • ${dlg['category']}', style: const TextStyle(fontSize: 11))),
                  ],
                ),
                if (showBn && dlg['titleBn'] != null)
                  Text(dlg['titleBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 14, color: AppColors.electricBlue)),
                const Divider(height: 18),
                ...script.map((line) {
                  final l = line as Map<String, dynamic>;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.volume_up_rounded, color: AppColors.electricBlue, size: 20),
                          onPressed: () => TtsService.instance.speak(l['text'].toString()),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${l['speaker']}: ${l['text']}', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
                              if (showBn && l['textBn'] != null)
                                Text(l['textBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.successGreen)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                if (questions.isNotEmpty) ...[
                  const Divider(),
                  Text('Listening Comprehension Check:', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13)),
                  ...questions.map((q) {
                    final qm = q as Map<String, dynamic>;
                    final opts = (qm['options'] as List<dynamic>?) ?? [];
                    final cIdx = (qm['correctIndex'] as int?) ?? 0;
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ${qm['question']}', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                          Text('  Answer: ${opts[cIdx]} (${qm['explanation']})', style: GoogleFonts.inter(fontSize: 12, color: AppColors.electricBlue)),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReadingTab(bool isDark, bool showBn) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AppColors.softViolet.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.local_library_rounded, color: AppColors.softViolet, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Interactive Digital Library',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.softViolet),
                      ),
                      Text(
                        showBn ? 'শব্দে ট্যাপ করে তাৎক্ষণিক অর্থ, উচ্চারণ ও ডিকশনারি নোটবুক' : 'Tap any word for instant meaning, IPA & audio',
                        style: GoogleFonts.hindSiliguri(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.softViolet),
                  onPressed: () => context.push('/digital-library'),
                  child: const Text('Open'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        ..._passages.map((passage) {
          final p = passage as Map<String, dynamic>;
          final questions = (p['questions'] as List<dynamic>?) ?? [];
          final words = (p['highlightedWords'] as List<dynamic>?) ?? [];

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${p['level']} • ${p['academicTrack'] ?? 'Academic Reading'}', style: GoogleFonts.inter(fontSize: 12, color: AppColors.electricBlue, fontWeight: FontWeight.bold)),
                  Text(p['title'].toString(), style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                  if (showBn && p['titleBn'] != null)
                    Text(p['titleBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 14, color: AppColors.electricBlue)),
                  const Divider(height: 18),
                  Text(p['content'].toString(), style: GoogleFonts.inter(fontSize: 14, height: 1.55)),
                  if (showBn && p['summaryBn'] != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.successGreen.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
                      child: Text('বাংলা সারসংক্ষেপ: ${p['summaryBn']}', style: GoogleFonts.hindSiliguri(fontSize: 13)),
                    ),
                  ],
                  if (p['modelAnalysisEn'] != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.softViolet.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p['modelAnalysisEn'].toString(), style: GoogleFonts.inter(fontSize: 12)),
                          if (showBn && p['modelAnalysisBn'] != null)
                            Text(p['modelAnalysisBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.electricBlue)),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    children: words.map((w) => Chip(label: Text(w.toString(), style: const TextStyle(fontSize: 11)))).toList(),
                  ),
                  const Divider(height: 20),
                  Text('Comprehension Questions:', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14)),
                  ...questions.map((q) {
                    final qm = q as Map<String, dynamic>;
                    final opts = (qm['options'] as List<dynamic>?) ?? [];
                    final cIdx = (qm['correctIndex'] as int?) ?? 0;
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Q: ${qm['question']}', style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
                          if (showBn && qm['questionBn'] != null)
                            Text(qm['questionBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.electricBlue)),
                          Text('✓ ${opts[cIdx]} — ${qm['explanation']}', style: GoogleFonts.inter(fontSize: 12, color: AppColors.successGreen)),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildWritingAndBuilderTab(bool isDark, bool showBn) {
    final builders = (_writingData['sentenceBuilders'] as List<dynamic>?) ?? [];
    final translations = (_writingData['translationPractice'] as List<dynamic>?) ?? [];
    final writingTasks = (_writingData['writingTasks'] as List<dynamic>?) ?? [];

    final safeIdx = builders.isEmpty ? 0 : _currentSbIdx.clamp(0, builders.length - 1);
    final activeSb = builders.isNotEmpty ? builders[safeIdx] as Map<String, dynamic> : null;
    final scrambled = (activeSb?['scrambledWords'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // AI Writing Assistant Launch Card
        Card(
          color: AppColors.electricBlue.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome_rounded, color: AppColors.electricBlue, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Writing Assistant & Evaluator',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.electricBlue),
                      ),
                      Text(
                        showBn ? 'Essay, Paragraph, Letter, Report ও Summary-এর AI মূল্যায়ন' : 'Evaluate Essay, Summary & Letter with Cambridge Rubrics',
                        style: GoogleFonts.hindSiliguri(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () => context.push('/ai-writing-assistant'),
                  child: const Text('Open'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (activeSb != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Interactive Sentence Builder (${safeIdx + 1}/${builders.length})',
                          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.electricBlue),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _builtTokens.clear();
                            _sbFeedback = '';
                            _currentSbIdx = (safeIdx + 1) % builders.length;
                          });
                        },
                        child: const Text('Next Puzzle →'),
                      ),
                    ],
                  ),
                  Text(activeSb['promptBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 14)),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.electricBlue.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      _builtTokens.isEmpty ? 'Tap word chips below to construct the sentence...' : _builtTokens.join(' '),
                      style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: scrambled.map((tok) {
                      return ActionChip(
                        label: Text(tok),
                        onPressed: () {
                          setState(() => _builtTokens.add(tok));
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () => setState(() {
                          _builtTokens.clear();
                          _sbFeedback = '';
                        }),
                        child: const Text('Reset'),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          final built = _builtTokens.join(' ').trim();
                          final target = activeSb['targetSentence'].toString().trim();
                          if (built == target) {
                            await DatabaseHelper.instance.addXp(20);
                            setState(() => _sbFeedback = '✓ Perfect sentence construction! (+20 XP)');
                          } else {
                            final hint = showBn ? activeSb['grammarHintBn'] : activeSb['grammarHintEn'];
                            setState(() => _sbFeedback = 'Target: "$target"\nHint: $hint');
                          }
                        },
                        child: const Text('Check Sentence'),
                      ),
                    ],
                  ),
                  if (_sbFeedback.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(_sbFeedback, style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.electricBlue, fontWeight: FontWeight.w600)),
                  ],
                ],
              ),
            ),
          ),

        const SizedBox(height: 16),
        Text('Bangla-to-English Academic Translation Practice', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        ...translations.map((tr) {
          final t = tr as Map<String, dynamic>;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('বাংলা: ${t['sourceBn']}', style: GoogleFonts.hindSiliguri(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('Model English: "${t['modelEn']}"', style: GoogleFonts.inter(fontSize: 14, color: AppColors.electricBlue, fontWeight: FontWeight.w600)),
                  if (showBn && t['explanationBn'] != null) ...[
                    const SizedBox(height: 4),
                    Text(t['explanationBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.successGreen)),
                  ],
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 16),
        Text('O/A Level Directed Writing, Summary & Essay Studio', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        ...writingTasks.map((wt) {
          final w = wt as Map<String, dynamic>;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${w['category']} • Target: ${w['wordCountTarget']}', style: GoogleFonts.inter(fontSize: 11, color: AppColors.softViolet, fontWeight: FontWeight.bold)),
                  Text(w['title'].toString(), style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.bold)),
                  if (showBn && w['titleBn'] != null)
                    Text(w['titleBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.electricBlue)),
                  const SizedBox(height: 6),
                  Text(w['promptEn'].toString(), style: GoogleFonts.inter(fontSize: 13)),
                  const Divider(),
                  Text('Model Answer Excerpt:', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 12)),
                  Text(w['modelAnswerEn'].toString(), style: GoogleFonts.inter(fontSize: 12)),
                  if (showBn && w['guidanceBn'] != null) ...[
                    const SizedBox(height: 6),
                    Text(w['guidanceBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.successGreen)),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildQuizzesTab(bool isDark, bool showBn) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _quizzes.length + 1,
      itemBuilder: (context, idx) {
        if (idx == 0) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1E2640), const Color(0xFF14192A)]
                    : [const Color(0xFFEBF3FF), const Color(0xFFF2F0FF)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified_rounded, color: AppColors.electricBlue, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Wordly 1,000+ Mock Test Engine',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  showBn
                      ? '১,১৫০+ ফুল-লেংথ মক টেস্ট: ও/এ লেভেল, আইইএলটিএস, টোফেল, ব্যাকরণ ও শব্দভাণ্ডার। নেগেটিভ মার্কিং, টাইমার ও পুঙ্খানুপুঙ্খ বাংলা বিশ্লেষণ।'
                      : '1,150+ Planned Unique Mock Tests: Cambridge O/A Level, IELTS, TOEFL, Grammar & Vocabulary with Countdown Timers and AI Diagnostics.',
                  style: GoogleFonts.hindSiliguri(fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.electricBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  icon: const Icon(Icons.school_rounded, size: 18),
                  label: Text(
                    showBn ? '১,০০০+ মক টেস্ট সিস্টেমে যান' : 'Enter 1,000+ Mock Tests Hub',
                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  onPressed: () => context.push('/mock-tests'),
                ),
              ],
            ),
          );
        }

        final quiz = _quizzes[idx - 1] as Map<String, dynamic>;
        final questions = (quiz['questions'] as List<dynamic>?) ?? [];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(quiz['topic'].toString(), style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold)),
                if (showBn && quiz['topicBn'] != null)
                  Text(quiz['topicBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 14, color: AppColors.electricBlue)),
                const SizedBox(height: 8),
                Text('${questions.length} Questions • Level: ${quiz['level']}', style: GoogleFonts.inter(fontSize: 12)),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(showBn ? 'কুইজ শুরু করুন' : 'Start Interactive Quiz'),
                  onPressed: () => _runQuizDialog(context, quiz, showBn),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _runQuizDialog(BuildContext context, Map<String, dynamic> quiz, bool showBn) {
    final questions = (quiz['questions'] as List<dynamic>?) ?? [];
    Map<int, int> answers = {};
    bool submitted = false;

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            int score = 0;
            if (submitted) {
              for (int i = 0; i < questions.length; i++) {
                if (answers[i] == questions[i]['correctIndex']) score++;
              }
            }
            return Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.85,
                child: ListView(
                  children: [
                    Text(quiz['topic'].toString(), style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
                    if (submitted)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Result: $score / ${questions.length} (+${score * 10} XP)',
                          style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.successGreen),
                        ),
                      ),
                    const Divider(),
                    ...List.generate(questions.length, (i) {
                      final q = questions[i] as Map<String, dynamic>;
                      final opts = (q['options'] as List<dynamic>?) ?? [];
                      final cIdx = (q['correctIndex'] as int?) ?? 0;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Q${i + 1}: ${q['question']}', style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
                              if (showBn && q['questionBn'] != null)
                                Text(q['questionBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.electricBlue)),
                              ...List.generate(opts.length, (oIdx) {
                                return RadioListTile<int>(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  value: oIdx,
                                  groupValue: answers[i],
                                  title: Text(opts[oIdx].toString(), style: GoogleFonts.inter(fontSize: 13)),
                                  onChanged: submitted ? null : (val) => setModalState(() => answers[i] = val!),
                                );
                              }),
                              if (submitted)
                                Text(
                                  '✓ ${opts[cIdx]} — ${q['explanation']}',
                                  style: GoogleFonts.inter(fontSize: 12, color: AppColors.electricBlue),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                    ElevatedButton(
                      onPressed: () async {
                        if (!submitted) {
                          int s = 0;
                          for (int i = 0; i < questions.length; i++) {
                            if (answers[i] == questions[i]['correctIndex']) s++;
                          }
                          await DatabaseHelper.instance.saveQuizResult(quiz['topic'].toString(), s, questions.length);
                          setModalState(() => submitted = true);
                        } else {
                          Navigator.pop(context);
                        }
                      },
                      child: Text(submitted ? 'Close Quiz' : 'Submit Answers'),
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
