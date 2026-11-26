import 'dart:convert';
import 'dart:math';
import '../models/mock_test_models.dart';

/// Dynamic Examination Board Registry
class MockTestRegistry {
  static final MockTestRegistry instance = MockTestRegistry._internal();
  MockTestRegistry._internal() {
    _registerDefaultBoards();
  }

  final Map<String, ExamBoard> _boards = {};

  void _registerDefaultBoards() {
    registerBoard(
      const ExamBoard(
        id: 'cambridge',
        nameEn: 'Cambridge Assessment International Education (CAIE)',
        nameBn: 'কেমব্রিজ ইন্টারন্যাশনাল এডুকেশন (CAIE)',
        code: 'Cambridge',
        country: 'United Kingdom',
        descriptionEn:
            'Official syllabus-aligned specifications for O Level (1123), IGCSE (0500), and AS & A Level (9093).',
        descriptionBn:
            'ও লেভেল, আইজিসিএসই এবং এ লেভেলের আন্তর্জাতিক সিলেবাস ভিত্তিক পরীক্ষা।',
        scoringType: 'cambridge_grade',
        defaultNegativeMarking: 0.0,
      ),
    );

    registerBoard(
      const ExamBoard(
        id: 'edexcel',
        nameEn: 'Pearson Edexcel International',
        nameBn: 'পিয়ারসন এডেক্সেল ইন্টারন্যাশনাল',
        code: 'Edexcel',
        country: 'United Kingdom',
        descriptionEn:
            'Edexcel International GCSE (4EA1) and International A Level English.',
        descriptionBn: 'এডেক্সেল ইন্টারন্যাশনাল জিসিএসই এবং এ লেভেল সিলেবাস।',
        scoringType: 'cambridge_grade',
        defaultNegativeMarking: 0.0,
      ),
    );

    registerBoard(
      const ExamBoard(
        id: 'ielts_idp_bc',
        nameEn: 'IELTS (British Council / IDP / Cambridge)',
        nameBn: 'আইইএলটিএস (IELTS Academic & General)',
        code: 'IELTS',
        country: 'Global',
        descriptionEn:
            'International English Language Testing System covering Academic and General Training.',
        descriptionBn:
            'আন্তর্জাতিক উচ্চশিক্ষা ও মাইগ্রেশনের জন্য ৪টি মডিউল বিশিষ্ট প্রমিত পরীক্ষা।',
        scoringType: 'band_9',
        defaultNegativeMarking: 0.0,
      ),
    );

    registerBoard(
      const ExamBoard(
        id: 'ets_toefl',
        nameEn: 'ETS TOEFL iBT',
        nameBn: 'ইটিএস টোফেল (TOEFL iBT)',
        code: 'TOEFL',
        country: 'United States',
        descriptionEn:
            'Test of English as a Foreign Language for North American and global university admissions.',
        descriptionBn:
            'আমেরিকান ও আন্তর্জাতিক বিশ্ববিদ্যালয় ভর্তির কম্পিউটার-ভিত্তিক ইংরেজি পরীক্ষা।',
        scoringType: 'percentage',
        defaultNegativeMarking: 0.0,
      ),
    );

    registerBoard(
      const ExamBoard(
        id: 'pearson_pte',
        nameEn: 'Pearson Test of English (PTE Academic)',
        nameBn: 'পিয়ারসন টেস্ট অফ ইংলিশ (PTE Academic)',
        code: 'PTE',
        country: 'Global',
        descriptionEn: 'AI-scored computer-based academic English assessment.',
        descriptionBn:
            'কম্পিউটার ও এআই ভিত্তিক আধুনিক একাডেমিক ইংরেজি পরীক্ষা।',
        scoringType: 'percentage',
        defaultNegativeMarking: 0.0,
      ),
    );

    registerBoard(
      const ExamBoard(
        id: 'duolingo_det',
        nameEn: 'Duolingo English Test (DET)',
        nameBn: 'ডুওলিঙ্গো ইংলিশ টেস্ট (DET)',
        code: 'DET',
        country: 'Global',
        descriptionEn:
            'Computer-adaptive online English proficiency test (Scale: 10–160).',
        descriptionBn:
            'আধুনিক কম্পিউটার-অ্যাডাপ্টিভ অনলাইন ইংরেজি দক্ষতা মূল্যায়ন পরীক্ষা।',
        scoringType: 'percentage',
        defaultNegativeMarking: 0.0,
      ),
    );

    registerBoard(
      const ExamBoard(
        id: 'sat_collegeboard',
        nameEn: 'College Board Digital SAT Reading & Writing',
        nameBn: 'ডিজিটাল স্যাট (Digital SAT Reading & Writing)',
        code: 'SAT',
        country: 'United States',
        descriptionEn:
            'Digital SAT Reading and Writing section practice (Module 1 & 2).',
        descriptionBn:
            'আমেরিকান আন্ডারগ্র্যাজুয়েট ভর্তির জন্য ডিজিটাল স্যাট রিডিং ও রাইটিং।',
        scoringType: 'score_1600',
        defaultNegativeMarking: 0.0,
      ),
    );

    registerBoard(
      const ExamBoard(
        id: 'univ_admission',
        nameEn: 'University Admission Council (Competitive English)',
        nameBn: 'বিশ্ববিদ্যালয় ভর্তি পরীক্ষা (প্রতিযোগিতামূলক ইংরেজি)',
        code: 'Univ Admission',
        country: 'Bangladesh / Global',
        descriptionEn:
            'Competitive admission test English with negative marking (-0.25).',
        descriptionBn:
            'নেগেটিভ মার্কিংযুক্ত পাবলিক ও প্রাইভেট বিশ্ববিদ্যালয় ভর্তি ইংরেজি প্রশ্নব্যাংক।',
        scoringType: 'percentage',
        defaultNegativeMarking: 0.25,
      ),
    );

    registerBoard(
      const ExamBoard(
        id: 'general_cefr',
        nameEn: 'Wordly Global CEFR Standard',
        nameBn: 'ওয়ার্ডলি গ্লোবাল সিইএফআর স্ট্যান্ডার্ড (A1–C2)',
        code: 'CEFR',
        country: 'International',
        descriptionEn:
            'Comprehensive diagnostics across CEFR levels A1, A2, B1, B2, C1, C2.',
        descriptionBn: 'আন্তর্জাতিক সাধারণ ও প্রাতিষ্ঠানিক ইংরেজি মূল্যায়ন।',
        scoringType: 'percentage',
        defaultNegativeMarking: 0.0,
      ),
    );
  }

  void registerBoard(ExamBoard board) {
    _boards[board.id] = board;
  }

  List<ExamBoard> getAllBoards() => _boards.values.toList();

  ExamBoard getBoard(String id) {
    return _boards[id] ??
        _boards['general_cefr'] ??
        const ExamBoard(
          id: 'general_cefr',
          nameEn: 'Global Standard',
          nameBn: 'গ্লোবাল স্ট্যান্ডার্ড',
          code: 'CEFR',
          country: 'International',
          descriptionEn: 'General academic standard',
          descriptionBn: 'সাধারণ একাডেমিক মান',
        );
  }
}

/// Content Validator tool ensuring pristine question quality
class MockTestContentValidator {
  static ValidationResult validateTestBundle(Map<String, dynamic> bundle) {
    final issues = <String>[];

    final testId = bundle['id']?.toString() ?? '';
    if (testId.isEmpty) issues.add('Missing test unique ID');

    final titleEn = bundle['titleEn']?.toString() ?? '';
    if (titleEn.isEmpty) issues.add('Missing English title');

    final rawQuestions = bundle['questions'];
    if (rawQuestions == null || rawQuestions is! List || rawQuestions.isEmpty) {
      issues.add('Test must contain at least one question');
      return ValidationResult(isValid: false, issues: issues);
    }

    final seenIds = <String>{};
    final seenPrompts = <String>{};
    for (int i = 0; i < rawQuestions.length; i++) {
      final rawQuestion = rawQuestions[i];
      if (rawQuestion is! Map) {
        issues.add('Question at index $i must be an object');
        continue;
      }
      final q = Map<String, dynamic>.from(rawQuestion);
      final qId = q['id']?.toString() ?? 'q_$i';
      if (seenIds.contains(qId)) {
        issues.add('Duplicate question ID found: $qId at index $i');
      }
      seenIds.add(qId);

      final promptEn = q['promptEn']?.toString() ?? '';
      if (promptEn.isEmpty) {
        issues.add('Question $qId: Empty promptEn');
      } else {
        final normalizedPrompt = promptEn.trim().toLowerCase().replaceAll(
          RegExp(r'\s+'),
          ' ',
        );
        if (!seenPrompts.add(normalizedPrompt)) {
          issues.add('Duplicate question prompt found: $qId');
        }
      }

      final qTypeStr = q['questionType']?.toString() ?? 'singleChoice';
      final qType = questionTypeFromString(qTypeStr);

      if (qType == QuestionType.singleChoice ||
          qType == QuestionType.multiSelect ||
          qType == QuestionType.trueFalse) {
        final options = q['options'] is List
            ? List<dynamic>.from(q['options'] as List)
            : <dynamic>[];
        if (options.length < 2) {
          issues.add(
            'Question $qId: Multiple choice questions must have at least 2 options',
          );
        }
        final normalizedOptions = options
            .map((option) => option.toString().trim().toLowerCase())
            .toList();
        if (normalizedOptions.toSet().length != normalizedOptions.length) {
          issues.add('Question $qId: Options must be unique');
        }
        final correctAnswer = q['correctAnswer']?.toString() ?? '';
        if (correctAnswer.isEmpty) {
          issues.add('Question $qId: Missing correct answer');
        } else if (qType != QuestionType.trueFalse &&
            !normalizedOptions.contains(correctAnswer.trim().toLowerCase())) {
          issues.add(
            'Question $qId: Correct answer must match one of the options',
          );
        }
      }

      final expEn = q['explanationEn']?.toString() ?? '';
      if (expEn.isEmpty) {
        issues.add('Question $qId: Missing English explanation');
      }
      final expBn = q['explanationBn']?.toString() ?? '';
      if (expBn.isEmpty) {
        issues.add('Question $qId: Missing Bengali explanation');
      }
    }

    return ValidationResult(isValid: issues.isEmpty, issues: issues);
  }
}

class ValidationResult {
  final bool isValid;
  final List<String> issues;
  const ValidationResult({required this.isValid, required this.issues});
}

/// Scoring and Evaluation Engine
class MockTestScorer {
  static MockTestAttempt scoreAttempt({
    required MockTestMetadata test,
    required List<MockQuestion> questions,
    required Map<String, dynamic> userAnswers,
    required DateTime startedAt,
    required DateTime completedAt,
    int? customDurationSeconds,
  }) {
    final board = MockTestRegistry.instance.getBoard(test.boardId);
    final durationSeconds =
        customDurationSeconds ?? completedAt.difference(startedAt).inSeconds;

    int correctCount = 0;
    int incorrectCount = 0;
    int unattemptedCount = 0;
    double rawScore = 0.0;
    int totalPossibleMarks = 0;

    final sectionStats = <String, Map<String, dynamic>>{};
    final topicStats = <String, Map<String, dynamic>>{};
    final weakTopics = <String>{};

    for (final q in questions) {
      totalPossibleMarks += q.marks;

      final sKey = q.sectionTitleEn;
      sectionStats.putIfAbsent(
        sKey,
        () => {
          'titleEn': q.sectionTitleEn,
          'titleBn': q.sectionTitleBn,
          'totalMarks': 0,
          'obtainedMarks': 0.0,
          'correct': 0,
          'incorrect': 0,
          'unattempted': 0,
        },
      );
      sectionStats[sKey]!['totalMarks'] =
          (sectionStats[sKey]!['totalMarks'] as int) + q.marks;

      final tKey = q.topic;
      topicStats.putIfAbsent(
        tKey,
        () => {'topic': tKey, 'total': 0, 'correct': 0},
      );
      topicStats[tKey]!['total'] = (topicStats[tKey]!['total'] as int) + 1;

      final answer = userAnswers[q.id];

      if (answer == null || (answer is String && answer.trim().isEmpty)) {
        unattemptedCount++;
        sectionStats[sKey]!['unattempted'] =
            (sectionStats[sKey]!['unattempted'] as int) + 1;
        continue;
      }

      bool isCorrect = false;

      switch (q.questionType) {
        case QuestionType.singleChoice:
        case QuestionType.trueFalse:
        case QuestionType.sentenceCorrection:
        case QuestionType.errorIdentification:
        case QuestionType.readingComprehension:
        case QuestionType.vocabInContext:
        case QuestionType.listeningComprehension:
          isCorrect =
              answer.toString().trim().toLowerCase() ==
              q.correctAnswer.trim().toLowerCase();
          break;

        case QuestionType.fillBlank:
          // Case-insensitive exact or trimmed substring match
          final cleanedAns = answer.toString().trim().toLowerCase();
          final validAnswers = q.correctAnswer
              .split('|')
              .map((e) => e.trim().toLowerCase())
              .toList();
          isCorrect = validAnswers.contains(cleanedAns);
          break;

        case QuestionType.multiSelect:
          // User answers can be JSON array string or list
          List<String> userList = [];
          if (answer is List) {
            userList = answer
                .map((e) => e.toString().trim().toLowerCase())
                .toList();
          } else if (answer is String) {
            try {
              final d = jsonDecode(answer);
              if (d is List)
                userList = d
                    .map((e) => e.toString().trim().toLowerCase())
                    .toList();
            } catch (_) {
              userList = [answer.trim().toLowerCase()];
            }
          }

          List<String> correctList = [];
          try {
            final c = jsonDecode(q.correctAnswer);
            if (c is List)
              correctList = c
                  .map((e) => e.toString().trim().toLowerCase())
                  .toList();
          } catch (_) {
            correctList = q.correctAnswer
                .split(',')
                .map((e) => e.trim().toLowerCase())
                .toList();
          }

          userList.sort();
          correctList.sort();
          isCorrect = userList.join(',') == correctList.join(',');
          break;

        case QuestionType.sentenceRearrange:
        case QuestionType.matching:
          isCorrect = answer.toString().trim() == q.correctAnswer.trim();
          break;

        case QuestionType.writingTask:
        case QuestionType.speakingTask:
          // Automatic baseline rubric calculation (human or writing evaluator validates)
          isCorrect =
              answer.toString().trim().split(RegExp(r'\s+')).length >= 25;
          break;
      }

      if (isCorrect) {
        correctCount++;
        rawScore += q.marks;
        sectionStats[sKey]!['correct'] =
            (sectionStats[sKey]!['correct'] as int) + 1;
        sectionStats[sKey]!['obtainedMarks'] =
            (sectionStats[sKey]!['obtainedMarks'] as double) + q.marks;
        topicStats[tKey]!['correct'] =
            (topicStats[tKey]!['correct'] as int) + 1;
      } else {
        incorrectCount++;
        sectionStats[sKey]!['incorrect'] =
            (sectionStats[sKey]!['incorrect'] as int) + 1;
        weakTopics.add(q.topic);

        // Apply negative marking if configured
        final negFactor = q.negativeMarks > 0
            ? q.negativeMarks
            : (test.negativeMarkingFactor > 0
                  ? test.negativeMarkingFactor * q.marks
                  : 0.0);
        rawScore -= negFactor;
      }
    }

    if (totalPossibleMarks == 0) totalPossibleMarks = 1;
    final finalScore = max(0.0, rawScore);
    final percentage = double.parse(
      ((finalScore / totalPossibleMarks) * 100).toStringAsFixed(1),
    );

    // Grade / Band mapping
    final gradeOrBand = _computeGradeOrBand(
      board.scoringType,
      percentage,
      finalScore,
      totalPossibleMarks,
    );

    return MockTestAttempt(
      testId: test.id,
      testTitle: test.titleEn,
      boardId: test.boardId,
      category: test.category,
      startedAt: startedAt,
      completedAt: completedAt,
      durationSeconds: durationSeconds,
      totalMarks: totalPossibleMarks,
      obtainedMarks: double.parse(finalScore.toStringAsFixed(2)),
      percentage: percentage,
      gradeOrBand: gradeOrBand,
      correctCount: correctCount,
      incorrectCount: incorrectCount,
      unattemptedCount: unattemptedCount,
      sectionBreakdown: sectionStats,
      topicBreakdown: topicStats,
      weakTopics: weakTopics.toList(),
      userAnswers: userAnswers,
    );
  }

  static String _computeGradeOrBand(
    String scoringType,
    double percentage,
    double score,
    int totalMarks,
  ) {
    if (scoringType == 'band_9') {
      // IELTS Band 1.0 - 9.0
      if (percentage >= 89) return 'Band 9.0 (Expert)';
      if (percentage >= 82) return 'Band 8.5 (Very Good)';
      if (percentage >= 75) return 'Band 8.0 (Very Good)';
      if (percentage >= 68) return 'Band 7.5 (Good)';
      if (percentage >= 60) return 'Band 7.0 (Competent)';
      if (percentage >= 52) return 'Band 6.5 (Competent)';
      if (percentage >= 45) return 'Band 6.0 (Modest)';
      if (percentage >= 38) return 'Band 5.5 (Modest)';
      if (percentage >= 30) return 'Band 5.0 (Limited)';
      return 'Band 4.0 (Intermittent)';
    } else if (scoringType == 'cambridge_grade') {
      // Cambridge A*, A, B, C, D, E, U
      if (percentage >= 88) return 'Grade A* (Distinction)';
      if (percentage >= 78) return 'Grade A (Excellent)';
      if (percentage >= 68) return 'Grade B (Merit)';
      if (percentage >= 58) return 'Grade C (Pass)';
      if (percentage >= 48) return 'Grade D (Pass)';
      if (percentage >= 40) return 'Grade E (Sub-pass)';
      return 'Grade U (Ungraded)';
    } else if (scoringType == 'score_1600') {
      // SAT Scaled
      final scaled = (200 + (percentage / 100) * 600).round();
      return '$scaled / 800 (RW Section)';
    } else {
      if (percentage >= 80) return 'A+ ($percentage%)';
      if (percentage >= 70) return 'A ($percentage%)';
      if (percentage >= 60) return 'B ($percentage%)';
      if (percentage >= 50) return 'C ($percentage%)';
      if (percentage >= 40) return 'D ($percentage%)';
      return 'F ($percentage%)';
    }
  }
}
