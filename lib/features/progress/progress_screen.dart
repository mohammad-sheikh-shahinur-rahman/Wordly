import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/database/database_helper.dart';
import '../../shared/widgets/liquid_glass.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  Map<String, dynamic> _streakData = {};
  List<Map<String, dynamic>> _quizResults = [];
  List<dynamic> _learningLevels = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgressData();
  }

  Future<void> _loadProgressData() async {
    final streak = await DatabaseHelper.instance.getUserStreak();
    final results = await DatabaseHelper.instance.getQuizResults();
    final pathways = await DatabaseHelper.instance.loadAcademicPathways();

    if (mounted) {
      setState(() {
        _streakData = streak;
        _quizResults = results;
        _learningLevels = (pathways['learningLevels'] as List<dynamic>?) ?? [];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final xp = (_streakData['xpPoints'] as int?) ?? 120;

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Text(
          'Learning Progress & Achievements',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'Open O/A Level & Exam Hub',
            onPressed: () => context.push('/academic'),
            icon: const Icon(Icons.account_balance_rounded, color: AppColors.electricBlue),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 600 ? 4 : 2;
                      return GridView.count(
                        crossAxisCount: cols,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: constraints.maxWidth < 360 ? 1.35 : 1.55,
                        children: [
                          GlassStatPanel(
                            title: 'Total XP Earned',
                            value: '$xp XP',
                            icon: Icons.bolt_rounded,
                            color: AppColors.softViolet,
                          ),
                          GlassStatPanel(
                            title: 'Words Reviewed',
                            value: '${_streakData['wordsLearnedCount'] ?? 0}',
                            icon: Icons.style_rounded,
                            color: AppColors.electricBlue,
                          ),
                          GlassStatPanel(
                            title: 'Current Streak',
                            value: '${_streakData['currentStreak'] ?? 1} Days',
                            icon: Icons.local_fire_department_rounded,
                            color: AppColors.warningOrange,
                          ),
                          GlassStatPanel(
                            title: 'Active Pathway',
                            value: '${_streakData['selectedAcademicTrack'] ?? 'O Level'}',
                            icon: Icons.workspace_premium_rounded,
                            color: AppColors.successGreen,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Achievements Gallery
                  Text(
                    'Liquid Glass Scholar Achievements',
                    style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  const GlassAchievementCard(
                    title: 'Bilingual Pioneer',
                    subtitle: 'Completed initial English + Bengali academic setup',
                    icon: Icons.emoji_events_rounded,
                    isUnlocked: true,
                    color: AppColors.electricBlue,
                  ),
                  const SizedBox(height: 8),
                  GlassAchievementCard(
                    title: 'O/A Level & Grammar Scholar',
                    subtitle: 'Earn 200+ XP across Grammar, SM-2 & Syllabus Checklists',
                    icon: Icons.military_tech_rounded,
                    isUnlocked: xp >= 200,
                    color: AppColors.softViolet,
                  ),
                  const SizedBox(height: 20),

                  // Personalized Revision Plan
                  GlassCard(
                    tintColor: AppColors.electricBlue,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Weakness Identification & Personalized Revision Plan',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: AppColors.electricBlue,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '• O/A Level Summary & Directed Writing: Practice nominalization (Module g13) and concessive connectors (Module g20).\n'
                          '• SAT & University Grammar: Review Subject-Verb Agreement across intervening phrases (Module g19) and Inverted Third Conditionals (Module g18).\n'
                          '• IELTS Band 8+ Lexicon: Review C1/C2 academic verbs via SM-2 flashcards.',
                          style: GoogleFonts.inter(fontSize: 12.5, height: 1.45),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 12 Learning Levels Progression
                  Text(
                    '12 Learning Levels (CEFR A1–C2 & Separate Board Tracks)',
                    style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  ..._learningLevels.map((lvl) {
                    final l = lvl as Map<String, dynamic>;
                    final reqXp = (l['xpRequired'] as int?) ?? 0;
                    final unlocked = xp >= reqXp;
                    return GlassCard(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(
                            unlocked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
                            color: unlocked ? AppColors.successGreen : Colors.grey,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${l['name']} (${l['cefr']}) — ${l['track']}',
                                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13.5),
                                ),
                                Text(
                                  '${l['focus']} • Required: $reqXp XP',
                                  style: GoogleFonts.inter(fontSize: 11.5),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 20),
                  Text(
                    'Examination Results & Mock Score Log',
                    style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  if (_quizResults.isEmpty)
                    GlassCard(
                      child: Text(
                        'No mock examinations completed yet. Open the O/A Level & Exam Prep Hub to take a timed mock test!',
                        style: GoogleFonts.inter(fontSize: 13),
                      ),
                    )
                  else
                    ..._quizResults.map((res) {
                      final score = res['score'] as int? ?? 0;
                      final total = res['totalQuestions'] as int? ?? 1;
                      final percent = ((score / total) * 100).round();
                      return GlassCard(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(res['quizTitle']?.toString() ?? 'Assessment',
                                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14)),
                                  Text('Score: $score / $total', style: GoogleFonts.inter(fontSize: 12)),
                                ],
                              ),
                            ),
                            Chip(
                              label: Text('$percent%',
                                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 12)),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}
