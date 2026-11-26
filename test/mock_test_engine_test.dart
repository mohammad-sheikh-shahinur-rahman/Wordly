import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/app/theme/theme.dart';
import 'package:wordly/core/mock_test/mock_test_engine.dart';
import 'package:wordly/core/models/mock_test_models.dart';
import 'package:wordly/features/mock_tests/mock_test_hub_screen.dart';
import 'package:wordly/features/mock_tests/mock_test_exam_screen.dart';
import 'package:wordly/features/mock_tests/mock_test_result_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MockTestRegistry & Dynamic Boards Unit Tests', () {
    final registry = MockTestRegistry.instance;

    test('Registry initializes official examination boards', () {
      final boards = registry.getAllBoards();
      expect(boards.length, greaterThanOrEqualTo(8));

      final cambridge = registry.getBoard('cambridge');
      expect(cambridge.code, equals('Cambridge'));
      expect(cambridge.scoringType, equals('cambridge_grade'));

      final ielts = registry.getBoard('ielts_idp_bc');
      expect(ielts.code, equals('IELTS'));
      expect(ielts.scoringType, equals('band_9'));

      final admission = registry.getBoard('univ_admission');
      expect(admission.defaultNegativeMarking, equals(0.25));
    });

    test(
      'Allows dynamic registration of custom examination board without code changes',
      () {
        const customBoard = ExamBoard(
          id: 'oxford_aqa',
          nameEn: 'Oxford AQA International Examinations',
          nameBn: 'অক্সফোর্ড একিউএ ইন্টারন্যাশনাল',
          code: 'OxfordAQA',
          country: 'United Kingdom',
          descriptionEn: 'International GCSE & A Level English',
          descriptionBn: 'আন্তর্জাতিক জিসিএসই ও এ লেভেল',
          scoringType: 'cambridge_grade',
        );

        registry.registerBoard(customBoard);
        final retrieved = registry.getBoard('oxford_aqa');
        expect(
          retrieved.nameEn,
          equals('Oxford AQA International Examinations'),
        );
      },
    );
  });

  group('MockTestContentValidator Tests', () {
    test('Validates compliant test bundle', () {
      final validBundle = {
        'id': 'test_valid_01',
        'titleEn': 'Sample Diagnostic Test',
        'questions': [
          {
            'id': 'q_01',
            'promptEn': 'Choose the correct form of the verb.',
            'questionType': 'singleChoice',
            'options': ['Option A', 'Option B'],
            'correctAnswer': 'Option A',
            'explanationEn': 'Option A is grammatically sound.',
            'explanationBn': 'অপশন এ সঠিক।',
          },
        ],
      };

      final result = MockTestContentValidator.validateTestBundle(validBundle);
      expect(result.isValid, isTrue);
      expect(result.issues, isEmpty);
    });

    test('Detects duplicate question IDs and missing correct answer', () {
      final invalidBundle = {
        'id': 'test_invalid_01',
        'titleEn': 'Malformed Test',
        'questions': [
          {
            'id': 'dup_q',
            'promptEn': 'Prompt 1',
            'questionType': 'singleChoice',
            'options': ['A', 'B'],
            'correctAnswer': '',
            'explanationEn': 'Exp',
          },
          {
            'id': 'dup_q',
            'promptEn': 'Prompt 2',
            'questionType': 'singleChoice',
            'options': ['A'],
            'correctAnswer': 'A',
            'explanationEn': 'Exp',
          },
        ],
      };

      final result = MockTestContentValidator.validateTestBundle(invalidBundle);
      expect(result.isValid, isFalse);
      expect(
        result.issues.any((i) => i.contains('Duplicate question ID')),
        isTrue,
      );
      expect(
        result.issues.any((i) => i.contains('Missing correct answer')),
        isTrue,
      );
    });

    test(
      'Rejects duplicate prompts, duplicate options, and missing Bengali explanation',
      () {
        final invalidBundle = {
          'id': 'test_quality_01',
          'titleEn': 'Quality Test',
          'questions': [
            {
              'id': 'q_01',
              'promptEn': 'Choose the correct answer.',
              'questionType': 'singleChoice',
              'options': ['A', 'A'],
              'correctAnswer': 'A',
              'explanationEn': 'A is correct.',
            },
            {
              'id': 'q_02',
              'promptEn': '  CHOOSE   the correct answer. ',
              'questionType': 'singleChoice',
              'options': ['A', 'B'],
              'correctAnswer': 'A',
              'explanationEn': 'A is correct.',
              'explanationBn': 'এ সঠিক।',
            },
          ],
        };

        final result = MockTestContentValidator.validateTestBundle(
          invalidBundle,
        );
        expect(result.isValid, isFalse);
        expect(
          result.issues.any((i) => i.contains('Duplicate question prompt')),
          isTrue,
        );
        expect(
          result.issues.any((i) => i.contains('Options must be unique')),
          isTrue,
        );
        expect(
          result.issues.any((i) => i.contains('Missing Bengali explanation')),
          isTrue,
        );
      },
    );
  });

  group('MockTestScorer & Negative Marking Tests', () {
    const testMeta = MockTestMetadata(
      id: 'mock_test_math',
      boardId: 'univ_admission',
      category: 'general_academic',
      subCategory: 'Admission',
      titleEn: 'Admission English Test',
      titleBn: 'ভর্তি পরীক্ষা',
      descriptionEn: 'Negative marking test',
      descriptionBn: 'নেগেটিভ মার্কিং পরীক্ষা',
      examType: 'timed',
      durationMinutes: 20,
      totalMarks: 20,
      passMarks: 10,
      negativeMarkingFactor: 0.25,
      questionCount: 2,
    );

    final questions = [
      const MockQuestion(
        id: 'q1',
        testId: 'mock_test_math',
        sectionId: 'sec1',
        sectionTitleEn: 'Syntax Section',
        sectionTitleBn: 'সিনট্যাক্স সেকশন',
        questionIndex: 1,
        questionType: QuestionType.singleChoice,
        promptEn: 'Identify the correct sentence.',
        promptBn: 'শুদ্ধ বাক্যটি চিহ্নিত করুন।',
        options: ['Sentence A', 'Sentence B'],
        correctAnswer: 'Sentence A',
        explanationEn: 'Sentence A is correct.',
        explanationBn: 'সেন্টেন্স এ সঠিক।',
        marks: 5,
        negativeMarks: 1.25,
        topic: 'Sentence Structure',
      ),
      const MockQuestion(
        id: 'q2',
        testId: 'mock_test_math',
        sectionId: 'sec1',
        sectionTitleEn: 'Syntax Section',
        sectionTitleBn: 'সিনট্যাক্স সেকশন',
        questionIndex: 2,
        questionType: QuestionType.singleChoice,
        promptEn: 'Identify the synonym.',
        promptBn: 'সমার্থক শব্দ বলুন।',
        options: ['Option X', 'Option Y'],
        correctAnswer: 'Option X',
        explanationEn: 'Option X is synonymous.',
        explanationBn: 'অপশন এক্স সমার্থক।',
        marks: 5,
        negativeMarks: 1.25,
        topic: 'Lexical Range',
      ),
    ];

    test('Applies -0.25 negative marking deduction when wrong', () {
      final userAnswers = {
        'q1': 'Sentence A', // Correct (+5)
        'q2': 'Option Y', // Incorrect (-1.25)
      };

      final attempt = MockTestScorer.scoreAttempt(
        test: testMeta,
        questions: questions,
        userAnswers: userAnswers,
        startedAt: DateTime.now().subtract(const Duration(minutes: 5)),
        completedAt: DateTime.now(),
      );

      expect(attempt.correctCount, equals(1));
      expect(attempt.incorrectCount, equals(1));
      expect(attempt.obtainedMarks, equals(3.75)); // 5 - 1.25
      expect(attempt.weakTopics, contains('Lexical Range'));
    });
  });

  group('Mock Test UI Screen Responsiveness & RenderFlex Overflow Tests', () {
    testWidgets(
      'MockTestHubScreen renders on 320px viewport without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MockTestHubScreen(),
          ),
        );

        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(MockTestHubScreen), findsOneWidget);
        expect(find.text('1,000+ Mock Test System'), findsOneWidget);
      },
    );

    testWidgets(
      'MockTestExamScreen renders on 360px viewport without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        const testMeta = MockTestMetadata(
          id: 'test_sample_01',
          boardId: 'cambridge',
          category: 'grammar',
          subCategory: 'Syntax',
          titleEn: 'Cambridge O Level Mock Exam',
          titleBn: 'কেমব্রিজ ও লেভেল মক টেস্ট',
          descriptionEn: 'Reading & Inference Test',
          descriptionBn: 'রিডিং ও ইনফারেন্স',
          examType: 'fullLength',
          durationMinutes: 30,
          totalMarks: 25,
          passMarks: 15,
          questionCount: 1,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MockTestExamScreen(testMetadata: testMeta),
          ),
        );

        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(MockTestExamScreen), findsOneWidget);
      },
    );

    testWidgets('MockTestResultScreen renders without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      const testMeta = MockTestMetadata(
        id: 'test_sample_01',
        boardId: 'cambridge',
        category: 'grammar',
        subCategory: 'Syntax',
        titleEn: 'Cambridge O Level Mock Exam',
        titleBn: 'কেমব্রিজ ও লেভেল মক টেস্ট',
        descriptionEn: 'Reading & Inference Test',
        descriptionBn: 'রিডিং ও ইনফারেন্স',
        examType: 'fullLength',
        durationMinutes: 30,
        totalMarks: 25,
        passMarks: 15,
        questionCount: 1,
      );

      final attempt = MockTestAttempt(
        testId: 'test_sample_01',
        testTitle: 'Cambridge O Level Mock Exam',
        boardId: 'cambridge',
        category: 'grammar',
        startedAt: DateTime.now().subtract(const Duration(minutes: 15)),
        completedAt: DateTime.now(),
        durationSeconds: 900,
        totalMarks: 25,
        obtainedMarks: 22.0,
        percentage: 88.0,
        gradeOrBand: 'Grade A* (Distinction)',
        correctCount: 4,
        incorrectCount: 1,
        unattemptedCount: 0,
        sectionBreakdown: {
          'Section 1': {
            'titleEn': 'Section 1',
            'obtainedMarks': 22.0,
            'totalMarks': 25,
          },
        },
        topicBreakdown: {},
        weakTopics: ['Inversion'],
        userAnswers: {},
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MockTestResultScreen(attempt: attempt, testMetadata: testMeta),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(MockTestResultScreen), findsOneWidget);
      expect(find.text('Examination Performance & Analytics'), findsOneWidget);
      expect(find.text('88.0%'), findsOneWidget);
    });
  });
}
