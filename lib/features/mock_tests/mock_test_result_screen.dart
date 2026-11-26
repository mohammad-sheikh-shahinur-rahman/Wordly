import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/database/database_helper.dart';
import '../../core/models/mock_test_models.dart';
import '../../core/utilities/adaptive_learning_engine.dart';
import '../../core/utilities/weekly_challenge_engine.dart';
import '../../shared/widgets/liquid_glass.dart';
import 'mock_test_exam_screen.dart';

class MockTestResultScreen extends StatefulWidget {
  final MockTestAttempt attempt;
  final MockTestMetadata testMetadata;

  const MockTestResultScreen({
    super.key,
    required this.attempt,
    required this.testMetadata,
  });

  @override
  State<MockTestResultScreen> createState() => _MockTestResultScreenState();
}

class _MockTestResultScreenState extends State<MockTestResultScreen> {
  bool _isLoading = true;
  List<MockQuestion> _questions = [];
  MockTestAttempt? _previousAttempt;
  final Set<String> _bookmarkedQuestions = {};
  List<String> _remedialTopics = const [];
  bool _isStartingRemedial = false;
  AdaptiveDecision? _adaptiveDecision;
  bool _isStartingNextLevel = false;

  @override
  void initState() {
    super.initState();
    _loadReviewData();
  }

  Future<void> _loadReviewData() async {
    try {
      if (widget.testMetadata.titleEn.startsWith('Weekly Challenge:')) {
        await const WeeklyChallengeStore().recordCompletion(
          date: widget.attempt.completedAt,
          score: widget.attempt.percentage.round(),
          assessment: widget.testMetadata.titleEn.contains('Assessment'),
        );
      }
      final qs = await DatabaseHelper.instance.getMockQuestions(
        widget.testMetadata.id,
      );
      final attempts = await DatabaseHelper.instance.getMockTestAttempts(
        testId: widget.testMetadata.id,
        limit: 5,
      );

      // Find an earlier attempt before this current attempt
      MockTestAttempt? prev;
      for (final a in attempts) {
        if (a.id != null &&
            widget.attempt.id != null &&
            a.id! < widget.attempt.id!) {
          prev = a;
          break;
        } else if (a.completedAt.isBefore(widget.attempt.completedAt)) {
          prev = a;
          break;
        }
      }

      final bookmarks = await DatabaseHelper.instance
          .getBookmarkedQuestionIds();

      // Adaptive decision + remedial topics from the same session store
      AdaptiveDecision? adaptiveDecision;
      List<String> remedialTopics = const [];
      try {
        final adaptive = await const AdaptiveSessionStore().load();
        final mistakes = Map<String, int>.from(
          (adaptive['topicMistakes'] as Map).map(
            (k, v) => MapEntry(k.toString(), (v as num).toInt()),
          ),
        );
        final entries = mistakes.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        remedialTopics = entries
            .where((e) => e.value >= 3 && e.key.trim().isNotEmpty)
            .take(3)
            .map((e) => e.key)
            .toList();
        adaptiveDecision = AdaptiveLearningEngine().decide(
          recentResults: List<bool>.from(
            (adaptive['recentResults'] as List).cast<bool>(),
          ),
          currentDifficulty: (adaptive['difficulty'] as String?) ?? 'beginner',
          topicMistakes: mistakes,
        );
      } catch (_) {}

      if (mounted) {
        setState(() {
          _questions = qs;
          _previousAttempt = prev;
          _bookmarkedQuestions.addAll(bookmarks);
          _remedialTopics = remedialTopics;
          _adaptiveDecision = adaptiveDecision;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m}m ${s}s';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPassed =
        widget.attempt.obtainedMarks >= widget.testMetadata.passMarks;

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Text(
          'Examination Performance & Analytics',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                // 1. Top Scorecard Card
                _buildTopScorecard(isPassed, isDark),
                const SizedBox(height: 14),

                if (widget.testMetadata.examType == 'diagnostic' ||
                    widget.attempt.testId.startsWith('dyn_diag_')) ...[
                  _buildDiagnosticReport(isDark),
                  const SizedBox(height: 14),
                ],

                // 2. Previous Attempt Comparison (if available)
                if (_previousAttempt != null) ...[
                  _buildPreviousAttemptComparison(isDark),
                  const SizedBox(height: 14),
                ],

                // 3. KPI Metrics Grid
                _buildKpiMetricsGrid(isDark),
                const SizedBox(height: 14),

                // 4. Section-wise Performance Breakdown
                _buildSectionBreakdownCard(isDark),
                const SizedBox(height: 14),

                // 5. Weak Topic Detection & AI Guidance
                if (widget.attempt.weakTopics.isNotEmpty) ...[
                  _buildWeakTopicsCard(isDark),
                  const SizedBox(height: 14),
                ],

                // 5b. Adaptive Remedial Lesson (same topic wrong >= 3 times)
                if (_remedialTopics.isNotEmpty) ...[
                  _buildRemedialCard(isDark),
                  const SizedBox(height: 14),
                ],

                // 5c. Adaptive next-step badge (difficulty suggestion)
                if (_adaptiveDecision != null) ...[
                  _buildAdaptiveNextStepCard(isDark),
                  const SizedBox(height: 14),
                ],

                // 6. Detailed Question-by-Question Solution Review
                _buildQuestionSolutionsSection(isDark),
                const SizedBox(height: 30),

                // 7. Retake Exam Button
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.electricBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(
                    'Retake This Mock Exam (পুনরায় পরীক্ষা দিন)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MockTestExamScreen(
                          testMetadata: widget.testMetadata,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
    );
  }

  Widget _buildRemedialCard(bool isDark) {
    final accent = const Color(0xFFF97316);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2117) : const Color(0xFFFFF4EC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.healing_rounded, color: accent, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🩹 Remedial Lesson',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: accent,
                      ),
                    ),
                    Text(
                      'একই টপিকে ৩ বার বা তার বেশি ভুল — ফিরে যাওয়া জরুরি',
                      style: GoogleFonts.hindSiliguri(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _remedialTopics
                .map(
                  (t) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: accent.withOpacity(0.4)),
                    ),
                    child: Text(
                      t,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: _isStartingRemedial
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.medical_services_rounded, size: 18),
              label: Text(
                'Start Remedial Practice (রিমিডিয়াল অনুশীলন শুরু)',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              onPressed: _isStartingRemedial ? null : _startRemedialPractice,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startRemedialPractice() async {
    if (_isStartingRemedial) return;
    setState(() => _isStartingRemedial = true);
    try {
      final remedial = await DatabaseHelper.instance.generateWeakTopicMockTest(
        weakTopics: _remedialTopics,
        titleEn: 'Remedial Lesson: ${_remedialTopics.first}',
        titleBn: 'রিমিডিয়াল লেসন: ${_remedialTopics.first}',
        subCategory: 'Remedial Lesson',
      );
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MockTestExamScreen(testMetadata: remedial),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('রিমিডিয়াল অনুশীলন তৈরি করা যায়নি — আবার চেষ্টা করুন।'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isStartingRemedial = false);
    }
  }

  Widget _buildAdaptiveNextStepCard(bool isDark) {
    final decision = _adaptiveDecision!;
    final accent = const Color(0xFF6366F1);
    final (icon, headlineEn, headlineBn) = switch (decision.action) {
      AdaptiveAction.increaseDifficulty => (
          Icons.trending_up_rounded,
          'Strong run — next set goes harder',
          'ধারাবাহিক ভালো ফলাফল — পরের সেট কঠিন হবে',
        ),
      AdaptiveAction.keepDifficulty => (
          Icons.horizontal_rule_rounded,
          'Steady progress — keeping this level',
          'সামঞ্জস্যপূর্ণ অগ্রগতি — এই স্তরেই ধরে রাখা হচ্ছে',
        ),
      AdaptiveAction.decreaseDifficulty => (
          Icons.trending_down_rounded,
          'Tough patch — next set eases up a bit',
          'কিছুটা কষ্টের সময় — পরের সেট সহজ হবে',
        ),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1F3D) : const Color(0xFFEEF0FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🚀 Adaptive Next Step',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: accent,
                      ),
                    ),
                    Text(
                      headlineBn,
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Next: ${decision.nextDifficulty} • $headlineEn',
            style: GoogleFonts.plusJakartaSans(fontSize: 12.5, height: 1.4),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: _isStartingNextLevel
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.rocket_launch_rounded, size: 18),
              label: Text(
                'Start Next-Level Mock (নতুন স্তরের মক)',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              onPressed: _isStartingNextLevel ? null : _startNextLevelMock,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startNextLevelMock() async {
    final decision = _adaptiveDecision;
    if (decision == null || _isStartingNextLevel) return;
    setState(() => _isStartingNextLevel = true);
    try {
      final mock = await DatabaseHelper.instance.generateDynamicMockTest(
        category: 'general_academic',
        titleEn: 'Next-Level Mock: ${decision.nextDifficulty}',
        titleBn: 'নতুন স্তরের মক: ${decision.nextDifficulty}',
        questionCount: 8,
        durationMinutes: 15,
        difficulty: decision.nextDifficulty,
      );
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MockTestExamScreen(testMetadata: mock),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('নতুন স্তরের মক তৈরি করা যায়নি — আবার চেষ্টা করুন।'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isStartingNextLevel = false);
    }
  }

  Widget _buildDiagnosticReport(bool isDark) {
    final report = const DiagnosticReportBuilder().build(widget.attempt);
    return Card(
      elevation: 0,
      color: isDark ? const Color(0xFF17274E) : const Color(0xFFEAF4FF),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Diagnostic Report',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            _reportRow('Estimated level', report.estimatedLevel),
            _reportRow('Strong area', report.strongestSkill),
            _reportRow('Weak area', report.weakestSkill),
            _reportRow('Recommended path', report.recommendedPath),
          ],
        ),
      ),
    );
  }

  Widget _reportRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildTopScorecard(bool isPassed, bool isDark) {
    final att = widget.attempt;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPassed
              ? [const Color(0xFF1E3A8A), const Color(0xFF0F172A)]
              : [const Color(0xFF581C87), const Color(0xFF1E1B4B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            widget.testMetadata.titleEn,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Obtained Marks',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${att.obtainedMarks} / ${att.totalMarks}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white24),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Percentage',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${att.percentage}%',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: isPassed
                            ? AppColors.successGreen
                            : Colors.amberAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              att.gradeOrBand,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviousAttemptComparison(bool isDark) {
    final prev = _previousAttempt!;
    final current = widget.attempt;
    final delta = current.percentage - prev.percentage;
    final isImproved = delta >= 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isImproved
            ? Colors.green.withValues(alpha: 0.1)
            : Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isImproved
              ? Colors.green.withValues(alpha: 0.3)
              : Colors.orange.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isImproved
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            color: isImproved ? AppColors.successGreen : Colors.orange,
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isImproved
                      ? 'Performance Improvement (+${delta.toStringAsFixed(1)}%)'
                      : 'Score Comparison (${delta.toStringAsFixed(1)}%)',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Last attempt: ${prev.percentage}% (${prev.gradeOrBand}) → Current: ${current.percentage}% (${current.gradeOrBand})',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiMetricsGrid(bool isDark) {
    final att = widget.attempt;

    return Row(
      children: [
        Expanded(
          child: _buildKpiTile(
            Icons.check_circle_rounded,
            '${att.correctCount}',
            'Correct',
            AppColors.successGreen,
            isDark,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildKpiTile(
            Icons.cancel_rounded,
            '${att.incorrectCount}',
            'Incorrect',
            Colors.redAccent,
            isDark,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildKpiTile(
            Icons.help_rounded,
            '${att.unattemptedCount}',
            'Skipped',
            Colors.grey,
            isDark,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildKpiTile(
            Icons.timer_rounded,
            _formatDuration(att.durationSeconds),
            'Time Taken',
            AppColors.electricBlue,
            isDark,
          ),
        ),
      ],
    );
  }

  Widget _buildKpiTile(
    IconData icon,
    String value,
    String label,
    Color color,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2640) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(fontSize: 10, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionBreakdownCard(bool isDark) {
    final sections = widget.attempt.sectionBreakdown;
    if (sections.isEmpty) return const SizedBox.shrink();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.pie_chart_rounded,
                  size: 18,
                  color: AppColors.electricBlue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Section-wise Marks & Accuracy',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            ...sections.entries.map((e) {
              final val = e.value as Map<String, dynamic>;
              final title = val['titleEn']?.toString() ?? e.key;
              final obtained =
                  (val['obtainedMarks'] as num?)?.toDouble() ?? 0.0;
              final total = (val['totalMarks'] as num?)?.toInt() ?? 1;
              final percent = total > 0
                  ? (obtained / total).clamp(0.0, 1.0)
                  : 0.0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${obtained.toStringAsFixed(1)}/$total (${(percent * 100).round()}%)',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: percent,
                        minHeight: 7,
                        backgroundColor: Colors.grey.withValues(alpha: 0.2),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          percent >= 0.75
                              ? AppColors.successGreen
                              : percent >= 0.5
                              ? Colors.amber
                              : Colors.redAccent,
                        ),
                      ),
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

  Widget _buildWeakTopicsCard(bool isDark) {
    final weakList = widget.attempt.weakTopics;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.redAccent,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Diagnosed Weak Topics (দুর্বল অধ্যায়সমূহ)',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'এই পরীক্ষায় নিচের টপিকগুলোতে ভুল হয়েছে। এগুলোতে দক্ষতা অর্জনের জন্য নির্ধারিত লেসন রিভিশন দিন:',
            style: GoogleFonts.hindSiliguri(fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: weakList
                .map(
                  (t) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      t,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.red.shade900,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionSolutionsSection(bool isDark) {
    final answers = widget.attempt.userAnswers;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Detailed Answer Review with Bengali Analysis',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'প্রতিটি প্রশ্নের পুঙ্খানুপুঙ্খ ব্যাখ্যা ও সঠিক উত্তরের যুক্তি নিচে দেখুন:',
          style: GoogleFonts.hindSiliguri(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 12),
        ...List.generate(_questions.length, (idx) {
          final q = _questions[idx];
          final userAns = answers[q.id]?.toString() ?? 'Unanswered';
          final isCorrect =
              userAns.trim().toLowerCase() ==
              q.correctAnswer.trim().toLowerCase();
          final isSkipped = userAns == 'Unanswered';
          final isBookmarked = _bookmarkedQuestions.contains(q.id);

          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isCorrect
                              ? AppColors.successGreen.withValues(alpha: 0.15)
                              : isSkipped
                              ? Colors.grey.withValues(alpha: 0.15)
                              : Colors.redAccent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isCorrect
                              ? 'Correct (+${q.marks})'
                              : isSkipped
                              ? 'Skipped (0)'
                              : 'Incorrect (-${q.negativeMarks})',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isCorrect
                                ? AppColors.successGreen
                                : isSkipped
                                ? Colors.grey
                                : Colors.redAccent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Q${idx + 1} • ${q.topic}',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: isBookmarked
                              ? AppColors.electricBlue
                              : Colors.grey,
                          size: 20,
                        ),
                        onPressed: () async {
                          await DatabaseHelper.instance.toggleQuestionBookmark(
                            q.id,
                            widget.testMetadata.id,
                          );
                          setState(() {
                            if (isBookmarked) {
                              _bookmarkedQuestions.remove(q.id);
                            } else {
                              _bookmarkedQuestions.add(q.id);
                            }
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Prompt
                  Text(
                    q.promptEn,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  if (q.promptBn.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      q.promptBn,
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 13,
                        color: AppColors.electricBlue,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),

                  // Answers comparison
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E2640)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Your Answer: ',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                userAns,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isCorrect
                                      ? AppColors.successGreen
                                      : Colors.redAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Text(
                              'Correct Answer: ',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                q.correctAnswer,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.successGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Explanations
                  Text(
                    'English Explanation:',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    q.explanationEn,
                    style: GoogleFonts.inter(fontSize: 12, height: 1.4),
                  ),
                  if (q.explanationBn.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'বাংলায় ব্যাখ্যা:',
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.electricBlue,
                      ),
                    ),
                    Text(
                      q.explanationBn,
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 12,
                        color: isDark ? Colors.white70 : Colors.black87,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
