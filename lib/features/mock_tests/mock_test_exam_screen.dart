import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/audio/tts_service.dart';
import '../../core/database/database_helper.dart';
import '../../core/mock_test/mock_test_engine.dart';
import '../../core/models/mock_test_models.dart';
import '../../core/services/languagetool_api_service.dart';
import '../../core/utilities/adaptive_learning_engine.dart';
import 'mock_test_result_screen.dart';

class MockTestExamScreen extends StatefulWidget {
  final MockTestMetadata testMetadata;

  const MockTestExamScreen({super.key, required this.testMetadata});

  @override
  State<MockTestExamScreen> createState() => _MockTestExamScreenState();
}

class _MockTestExamScreenState extends State<MockTestExamScreen> {
  bool _isLoading = true;
  List<MockQuestion> _questions = [];
  int _currentIdx = 0;

  // Answers & review states
  final Map<String, dynamic> _userAnswers = {};
  final Set<String> _markedForReview = {};
  final Set<String> _bookmarkedQuestions = {};

  // Controllers for text inputs
  final Map<String, TextEditingController> _textControllers = {};

  // AI Grammar Check (LanguageTool) per long-answer question
  final Map<String, GrammarReport> _grammarReports = {};
  String? _grammarCheckInFlight;

  // Timer states
  late int _remainingSeconds;
  Timer? _timer;
  late DateTime _startedAt;
  bool _isPaused = false;
  double _passageFontSize = 14.0;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.testMetadata.durationMinutes * 60;
    _startedAt = DateTime.now();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final qs = await DatabaseHelper.instance.getMockQuestions(
        widget.testMetadata.id,
      );
      final bookmarked = await DatabaseHelper.instance
          .getBookmarkedQuestionIds();

      if (mounted) {
        setState(() {
          _questions = qs;
          _bookmarkedQuestions.addAll(bookmarked);
          _isLoading = false;
        });
        _startTimer();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPaused) return;

      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer?.cancel();
        _autoSubmitOnTimeout();
      }
    });
  }

  void _autoSubmitOnTimeout() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Time expired! Auto-submitting examination... (সময় শেষ!)',
        ),
        backgroundColor: Colors.redAccent,
      ),
    );
    _processSubmission();
  }

  void _processSubmission() async {
    _timer?.cancel();

    // Sync any text input controllers
    _textControllers.forEach((qId, controller) {
      if (controller.text.trim().isNotEmpty) {
        _userAnswers[qId] = controller.text.trim();
      }
    });

    final completedAt = DateTime.now();
    final attempt = MockTestScorer.scoreAttempt(
      test: widget.testMetadata,
      questions: _questions,
      userAnswers: _userAnswers,
      startedAt: _startedAt,
      completedAt: completedAt,
    );

    await DatabaseHelper.instance.saveMockTestAttempt(attempt);

    // Rule-based adaptive session update (offline): append this attempt's
    // per-question results to the last-N window and re-run the
    // 85%/60% difficulty thresholds + 3-mistake remedial tracking.
    try {
      await const AdaptiveSessionStore().updateWithResults(
        testId: widget.testMetadata.id,
        entries: _questions
            .where((q) => q.correctAnswer.trim().isNotEmpty)
            .map((q) {
              final answer = _userAnswers[q.id]?.toString().trim() ?? '';
              final alternatives = q.correctAnswer.split('|');
              final isCorrect = alternatives.any(
                (alt) => alt.trim().toLowerCase() == answer.toLowerCase(),
              );
              return MapEntry(
                q.topic.trim().isEmpty ? 'General Practice' : q.topic,
                isCorrect,
              );
            }),
      );
    } catch (_) {
      // Adaptive state is best-effort only — never block submission.
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MockTestResultScreen(
            attempt: attempt,
            testMetadata: widget.testMetadata,
          ),
        ),
      );
    }
  }

  void _confirmSubmit() {
    int answered = 0;
    for (final q in _questions) {
      final ans = _userAnswers[q.id];
      if (ans != null && ans.toString().trim().isNotEmpty) {
        answered++;
      }
    }
    final unanswered = _questions.length - answered;
    final markedReview = _markedForReview.length;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Submit Examination?',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Please review your attempt summary before final submission:',
              style: GoogleFonts.inter(fontSize: 13),
            ),
            const SizedBox(height: 12),
            _buildDialogSummaryRow(
              'Total Questions:',
              '${_questions.length}',
              Colors.black87,
            ),
            _buildDialogSummaryRow(
              'Answered:',
              '$answered',
              AppColors.successGreen,
            ),
            _buildDialogSummaryRow(
              'Unanswered:',
              '$unanswered',
              Colors.redAccent,
            ),
            _buildDialogSummaryRow(
              'Marked for Review:',
              '$markedReview',
              Colors.amber.shade800,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Return to Exam'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.electricBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _processSubmission();
            },
            child: const Text('Submit Now'),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogSummaryRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 13)),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _textControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _formatTimer(int totalSecs) {
    final m = totalSecs ~/ 60;
    final s = totalSecs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Examination')),
        body: const Center(
          child: Text('No questions available for this test.'),
        ),
      );
    }

    final currentQ = _questions[_currentIdx];
    final isMarked = _markedForReview.contains(currentQ.id);
    final isBookmarked = _bookmarkedQuestions.contains(currentQ.id);

    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.testMetadata.titleEn,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Q${_currentIdx + 1} of ${_questions.length} • ${currentQ.sectionTitleEn}',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          // Timer Widget
          _buildTimerBadge(),
          // Question Palette Trigger
          IconButton(
            icon: const Icon(Icons.grid_view_rounded),
            tooltip: 'Question Palette',
            onPressed: () => _openQuestionPaletteModal(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Bar
            LinearProgressIndicator(
              value: (_currentIdx + 1) / _questions.length,
              backgroundColor: Colors.grey.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.electricBlue,
              ),
              minHeight: 3,
            ),

            // Scrollable Question Canvas
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Question Meta & Bookmark row
                    _buildQuestionHeaderRow(currentQ, isMarked, isBookmarked),
                    const SizedBox(height: 12),

                    // Context Passage (if available)
                    if (currentQ.contextPassageEn != null &&
                        currentQ.contextPassageEn!.isNotEmpty)
                      _buildContextPassageCard(currentQ, isDark),

                    // Prompt
                    _buildPromptCard(currentQ, isDark),
                    const SizedBox(height: 16),

                    // Interactive Input based on QuestionType
                    _buildAnswerControl(currentQ, isDark),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            // Fixed Bottom CBT Control Bar
            _buildBottomCbtBar(isMarked, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerBadge() {
    final isLowTime = _remainingSeconds <= 300; // <= 5 mins
    final isCriticalTime = _remainingSeconds <= 60; // <= 1 min

    Color badgeColor = AppColors.electricBlue;
    if (isCriticalTime) {
      badgeColor = Colors.redAccent;
    } else if (isLowTime) {
      badgeColor = Colors.amber.shade800;
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, size: 14, color: badgeColor),
          const SizedBox(width: 4),
          Text(
            _formatTimer(_remainingSeconds),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: badgeColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionHeaderRow(
    MockQuestion q,
    bool isMarked,
    bool isBookmarked,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.electricBlue.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            'Q${_currentIdx + 1} • ${q.marks} Marks',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.electricBlue,
            ),
          ),
        ),
        if (q.negativeMarks > 0 ||
            widget.testMetadata.negativeMarkingFactor > 0) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '-${q.negativeMarks > 0 ? q.negativeMarks : widget.testMetadata.negativeMarkingFactor * q.marks} mark',
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
          ),
        ],
        const Spacer(),
        if (isMarked)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.flag_rounded, size: 13, color: Colors.amber),
                const SizedBox(width: 4),
                Text(
                  'Review',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.amber.shade900,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        IconButton(
          icon: Icon(
            isBookmarked
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            color: isBookmarked ? AppColors.electricBlue : Colors.grey,
            size: 22,
          ),
          tooltip: 'Bookmark Question',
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
    );
  }

  Widget _buildContextPassageCard(MockQuestion q, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: isDark ? const Color(0xFF1E2640) : const Color(0xFFF6F8FD),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.menu_book_rounded,
                      size: 16,
                      color: AppColors.electricBlue,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Reading Passage / Reference',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.electricBlue,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.text_fields_rounded, size: 18),
                      tooltip: 'Toggle Font Size',
                      onPressed: () {
                        setState(() {
                          _passageFontSize = _passageFontSize == 14.0
                              ? 16.0
                              : 14.0;
                        });
                      },
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.volume_up_rounded,
                        size: 18,
                        color: AppColors.electricBlue,
                      ),
                      tooltip: 'Read Aloud (Native TTS)',
                      onPressed: () =>
                          TtsService.instance.speak(q.contextPassageEn ?? ''),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 12),
            Text(
              q.contextPassageEn ?? '',
              style: GoogleFonts.inter(fontSize: _passageFontSize, height: 1.5),
            ),
            if (q.contextPassageBn != null &&
                q.contextPassageBn!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                q.contextPassageBn!,
                style: GoogleFonts.hindSiliguri(
                  fontSize: _passageFontSize - 1,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPromptCard(MockQuestion q, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161C2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            q.promptEn,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          if (q.promptBn.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              q.promptBn,
              style: GoogleFonts.hindSiliguri(
                fontSize: 13,
                color: AppColors.electricBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (q.audioScript != null && q.audioScript!.isNotEmpty) ...[
            const SizedBox(height: 10),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricBlue.withValues(alpha: 0.1),
                foregroundColor: AppColors.electricBlue,
                elevation: 0,
              ),
              icon: const Icon(Icons.headphones_rounded, size: 18),
              label: const Text('Listen to Audio Prompt'),
              onPressed: () => TtsService.instance.speak(q.audioScript!),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAnswerControl(MockQuestion q, bool isDark) {
    switch (q.questionType) {
      case QuestionType.singleChoice:
      case QuestionType.readingComprehension:
      case QuestionType.vocabInContext:
      case QuestionType.sentenceCorrection:
      case QuestionType.errorIdentification:
      case QuestionType.listeningComprehension:
        return _buildSingleChoiceOptions(q, isDark);

      case QuestionType.trueFalse:
        return _buildTrueFalseOptions(q, isDark);

      case QuestionType.multiSelect:
        return _buildMultiSelectOptions(q, isDark);

      case QuestionType.fillBlank:
      case QuestionType.sentenceRearrange:
      case QuestionType.matching:
      case QuestionType.writingTask:
      case QuestionType.speakingTask:
        return _buildTextInputControl(q, isDark);
    }
  }

  Widget _buildSingleChoiceOptions(MockQuestion q, bool isDark) {
    final currentAnswer = _userAnswers[q.id]?.toString();

    return Column(
      children: List.generate(q.options.length, (idx) {
        final opt = q.options[idx];
        final isSelected = currentAnswer == opt;

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              setState(() {
                _userAnswers[q.id] = opt;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.electricBlue.withValues(alpha: 0.12)
                    : (isDark ? const Color(0xFF1E2640) : Colors.white),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? AppColors.electricBlue
                      : Colors.grey.withValues(alpha: 0.2),
                  width: isSelected ? 1.8 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? AppColors.electricBlue
                          : Colors.transparent,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.electricBlue
                            : Colors.grey,
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        String.fromCharCode(65 + idx),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? Colors.white
                              : (isDark ? Colors.white70 : Colors.black87),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      opt,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColors.electricBlue
                            : (isDark ? Colors.white : Colors.black87),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTrueFalseOptions(MockQuestion q, bool isDark) {
    final currentAnswer = _userAnswers[q.id]?.toString();
    final options = q.options.isNotEmpty
        ? q.options
        : ['TRUE', 'FALSE', 'NOT GIVEN'];

    return Row(
      children: options.map((opt) {
        final isSelected = currentAnswer == opt;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                setState(() {
                  _userAnswers[q.id] = opt;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.electricBlue
                      : (isDark ? const Color(0xFF1E2640) : Colors.white),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.electricBlue
                        : Colors.grey.withValues(alpha: 0.2),
                  ),
                ),
                child: Center(
                  child: Text(
                    opt,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? Colors.white
                          : (isDark ? Colors.white70 : Colors.black87),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMultiSelectOptions(MockQuestion q, bool isDark) {
    List<String> selectedList = [];
    final current = _userAnswers[q.id];
    if (current is List) {
      selectedList = List<String>.from(current);
    }

    return Column(
      children: List.generate(q.options.length, (idx) {
        final opt = q.options[idx];
        final isSelected = selectedList.contains(opt);

        return CheckboxListTile(
          value: isSelected,
          title: Text(opt, style: GoogleFonts.inter(fontSize: 14)),
          activeColor: AppColors.electricBlue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onChanged: (val) {
            setState(() {
              if (val == true) {
                selectedList.add(opt);
              } else {
                selectedList.remove(opt);
              }
              _userAnswers[q.id] = selectedList;
            });
          },
        );
      }),
    );
  }

  Widget _buildTextInputControl(MockQuestion q, bool isDark) {
    if (!_textControllers.containsKey(q.id)) {
      _textControllers[q.id] = TextEditingController(
        text: _userAnswers[q.id]?.toString() ?? '',
      );
    }
    final controller = _textControllers[q.id]!;

    final isLongText =
        q.questionType == QuestionType.writingTask ||
        q.questionType == QuestionType.speakingTask;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isLongText
              ? 'Write your response below (মৌলিক উত্তর লিখুন):'
              : 'Type your answer (সঠিক উত্তরটি লিখুন):',
          style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: isLongText ? 6 : 1,
          decoration: InputDecoration(
            hintText: isLongText
                ? 'Draft your formal response here...'
                : 'Enter word or phrase...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            filled: true,
            fillColor: isDark ? const Color(0xFF1E2640) : Colors.white,
          ),
          onChanged: (val) {
            _userAnswers[q.id] = val;
            if (isLongText)
              _grammarReports.remove(
                q.id,
              ); // stale AI report invalidates on edit
          },
        ),
        if (isLongText) ..._buildGrammarCheckControls(q, controller, isDark),
      ],
    );
  }

  /// LanguageTool-powered AI Grammar Check for open-ended writing/speaking
  /// answers. Advisory only — it NEVER changes exam scoring; full marking
  /// stays human/AI-rubric validated as declared in the question rubric.
  List<Widget> _buildGrammarCheckControls(
    MockQuestion q,
    TextEditingController controller,
    bool isDark,
  ) {
    final isChecking = _grammarCheckInFlight == q.id;
    final report = _grammarReports[q.id];

    return [
      const SizedBox(height: 10),
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.electricBlue,
          side: BorderSide(
            color: AppColors.electricBlue.withValues(alpha: 0.45),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        ),
        icon: isChecking
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.auto_fix_high_rounded, size: 16),
        label: Text(
          isChecking ? 'Checking...' : 'AI Grammar Check (LanguageTool)',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        onPressed: isChecking || (controller.text.trim().isEmpty)
            ? null
            : () => _runGrammarCheck(q.id, controller),
      ),
      if (report != null)
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.warningOrange.withValues(alpha: 0.07),
            border: Border.all(
              color: AppColors.warningOrange.withValues(alpha: 0.3),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '🤖 ${report.headerBn}',
                style: GoogleFonts.hindSiliguri(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.warningOrange,
                ),
              ),
              const SizedBox(height: 4),
              if (report.linesBn.isEmpty)
                Text(
                  'কোনো বানান বা ব্যাকরণগত সমস্যা ধরা পড়েনি। চমৎকার!',
                  style: GoogleFonts.hindSiliguri(fontSize: 12, height: 1.4),
                )
              else
                ...report.linesBn.map(
                  (line) => Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      '• $line',
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                'এটি শুধু পরামর্শমূলক চেক — পূর্ণ স্কোর মানব/AI রুব্রিক অনুযায়ী প্রমাণিত হয়।',
                style: GoogleFonts.hindSiliguri(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
    ];
  }

  Future<void> _runGrammarCheck(
    String questionId,
    TextEditingController controller,
  ) async {
    setState(() => _grammarCheckInFlight = questionId);
    final result = await LanguageToolApiService.instance.checkGrammar(
      controller.text,
    );
    if (!mounted) return;

    final lines = <String>[];
    for (final issue in result.issues.take(8)) {
      final label = issue.labelBn;
      final repl = issue.replacements.isNotEmpty
          ? ' (সংশোধন: ${issue.replacements.take(3).join(', ')})'
          : '';
      final snippet = issue.length > 0 && issue.offset >= 0
          ? ' "${controller.text.substring(issue.offset.clamp(0, controller.text.length), (issue.offset + issue.length).clamp(0, controller.text.length)).trim()}"'
          : '';
      lines.add('$label: ${issue.message}$snippet$repl');
    }

    String header;
    if (result.error == 'cooldown') {
      header =
          'একটু অপেক্ষা করুন — পাবলিক API-র limit (২০ বার/মিনিট) মানতে কিছুক্ষণ পর পর চেক করুন।';
      lines.clear();
    } else if (result.error != null && lines.isEmpty) {
      header = 'গ্রামার চেক করা গেল না — ইন্টারনেট সংযোগ পরীক্ষা করুন।';
    } else {
      header = result.issues.isEmpty
          ? 'AI Report: No issues'
          : 'AI Report: ${result.issues.length} suggestion(s)';
    }

    setState(() {
      _grammarReports[questionId] = GrammarReport(
        headerBn: header,
        linesBn: lines,
      );
      _grammarCheckInFlight = null;
    });
  }

  Widget _buildBottomCbtBar(bool isMarked, bool isDark) {
    final currentQ = _questions[_currentIdx];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14192A) : Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Mark for Review toggle
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: isMarked
                      ? Colors.amber.shade800
                      : Colors.grey,
                  side: BorderSide(
                    color: isMarked
                        ? Colors.amber
                        : Colors.grey.withValues(alpha: 0.3),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                ),
                icon: Icon(
                  isMarked ? Icons.flag_rounded : Icons.outlined_flag_rounded,
                  size: 16,
                ),
                label: Text(
                  isMarked ? 'Marked' : 'Review',
                  style: const TextStyle(fontSize: 12),
                ),
                onPressed: () {
                  setState(() {
                    if (isMarked) {
                      _markedForReview.remove(currentQ.id);
                    } else {
                      _markedForReview.add(currentQ.id);
                    }
                  });
                },
              ),
              const SizedBox(width: 8),

              // Clear Response
              TextButton(
                onPressed: () {
                  setState(() {
                    _userAnswers.remove(currentQ.id);
                    if (_textControllers.containsKey(currentQ.id)) {
                      _textControllers[currentQ.id]!.clear();
                    }
                  });
                },
                child: Text(
                  'Clear',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                ),
              ),

              const Spacer(),

              // Previous Button
              if (_currentIdx > 0) ...[
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  onPressed: () {
                    setState(() => _currentIdx--);
                  },
                  child: const Text('Prev', style: TextStyle(fontSize: 13)),
                ),
                const SizedBox(width: 8),
              ],

              // Next / Submit Button
              if (_currentIdx < _questions.length - 1)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.electricBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  onPressed: () {
                    setState(() => _currentIdx++);
                  },
                  child: const Text(
                    'Next',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                )
              else
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.successGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  onPressed: _confirmSubmit,
                  child: const Text(
                    'Submit',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _openQuestionPaletteModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question Palette (${_questions.length} Questions)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Legend
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  _buildLegendItem(AppColors.successGreen, 'Answered'),
                  _buildLegendItem(Colors.grey.shade400, 'Unanswered'),
                  _buildLegendItem(Colors.amber.shade700, 'Marked for Review'),
                  _buildLegendItem(AppColors.electricBlue, 'Current'),
                ],
              ),
              const Divider(height: 20),
              // Grid of questions
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  itemCount: _questions.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.2,
                  ),
                  itemBuilder: (context, idx) {
                    final q = _questions[idx];
                    final isAns =
                        _userAnswers.containsKey(q.id) &&
                        _userAnswers[q.id].toString().trim().isNotEmpty;
                    final isRev = _markedForReview.contains(q.id);
                    final isCur = idx == _currentIdx;

                    Color bg = Colors.grey.shade300;
                    if (isAns) bg = AppColors.successGreen;
                    if (isRev) bg = Colors.amber.shade700;

                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        setState(() => _currentIdx = idx);
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(10),
                          border: isCur
                              ? Border.all(
                                  color: AppColors.electricBlue,
                                  width: 2.5,
                                )
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            '${idx + 1}',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: isAns || isRev
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.electricBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _confirmSubmit();
                  },
                  child: const Text(
                    'Proceed to Submit Exam',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.inter(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}

/// Rendered LanguageTool report summary for one question.
class GrammarReport {
  final String headerBn;
  final List<String> linesBn;

  const GrammarReport({required this.headerBn, required this.linesBn});
}
