import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/app/theme/theme.dart';
import 'package:wordly/core/ai/writing_evaluator_engine.dart';
import 'package:wordly/features/practice/ai_writing_assistant_screen.dart';
import 'package:wordly/features/practice/conversation_partner_screen.dart';
import 'package:wordly/features/library/digital_library_screen.dart';
import 'package:wordly/features/vocabulary/dictionary_notebook_screen.dart';
import 'package:wordly/features/curricula/zero_to_hero_hub_screen.dart';
import 'package:wordly/features/practice/additional_tools_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WritingEvaluatorEngine Linguistic & Rubrics Unit Tests', () {
    final engine = WritingEvaluatorEngine.instance;

    test('Evaluates formal essay with lexical upgrades and cohesive devices', () {
      const sampleEssay =
          "In the contemporary era, the integration of artificial intelligence into pedagogical frameworks has ignited contentious debates. "
          "Proponents assert that automated learning systems can customize instructional pacing and democratize access to high-quality education. "
          "Conversely, skeptics emphasize that AI lacks emotional empathy, critical mentorship, and ethical guidance. "
          "Consequently, a hybrid paradigm—where digital tools augment rather than supersede human instructors—represents the most prudent pedagogical future. "
          "Furthermore, educational institutions must ensure that students develop resilient analytical capabilities rather than blind dependence on algorithms.";

      final res = engine.evaluate(text: sampleEssay, type: WritingType.essay);

      expect(res.overallBand, greaterThanOrEqualTo(6.5));
      expect(res.wordCount, greaterThan(50));
      expect(res.grade, anyOf('A*', 'A', 'B', 'C'));
      expect(res.scoreOutOf25, greaterThanOrEqualTo(16));
      expect(res.coherenceCohesionScore, greaterThanOrEqualTo(6.0));
      expect(res.modelRevision.isNotEmpty, isTrue);
      expect(res.bengaliGuidance.isNotEmpty, isTrue);
    });

    test('Strictly enforces Cambridge Summary 180-word limit', () {
      final longSummary = List.generate(210, (i) => "word$i").join(' ');
      final res = engine.evaluate(text: longSummary, type: WritingType.summary);

      final hasLimitIssue = res.issues.any((i) => i.title.contains('Cambridge Maximum Limit'));
      expect(hasLimitIssue, isTrue);
    });

    test('Flags informal contractions in formal academic writing', () {
      const draft = "We don't believe that technology won't solve all issues because students can't learn alone.";
      final res = engine.evaluate(text: draft, type: WritingType.essay);

      final hasContractionIssue = res.issues.any((i) => i.title.contains('Contraction'));
      expect(hasContractionIssue, isTrue);
    });

    test('Detects overused words and proposes C1/C2 upgrades', () {
      const draft = "This is a very good and big problem that will show why it is important to help poor people.";
      final res = engine.evaluate(text: draft, type: WritingType.essay);

      expect(res.vocabularyUpgrades.isNotEmpty, isTrue);
      final upgradedWords = res.vocabularyUpgrades.map((u) => u.original).toSet();
      expect(upgradedWords.contains('good') || upgradedWords.contains('big') || upgradedWords.contains('important'), isTrue);
    });
  });

  group('New Feature Screens Responsive & RenderFlex Overflow Tests', () {
    testWidgets('AiWritingAssistantScreen renders without overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const AiWritingAssistantScreen(),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(AiWritingAssistantScreen), findsOneWidget);
    });

    testWidgets('DigitalLibraryScreen renders without overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const DigitalLibraryScreen(),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(DigitalLibraryScreen), findsOneWidget);
    });

    testWidgets('ConversationPartnerScreen renders without overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ConversationPartnerScreen(),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(ConversationPartnerScreen), findsOneWidget);
    });

    testWidgets('DictionaryNotebookScreen renders without overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const DictionaryNotebookScreen(),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(DictionaryNotebookScreen), findsOneWidget);
    });

    testWidgets('ZeroToHeroHubScreen renders without overflow on 320px & 360px', (tester) async {
      for (final size in [const Size(320, 640), const Size(360, 640)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const ZeroToHeroHubScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.byType(ZeroToHeroHubScreen), findsOneWidget);
        expect(find.text('Letter 1 of 26'), findsOneWidget);
      }
    });

    testWidgets('AdditionalToolsScreen renders without overflow on 320px & 360px', (tester) async {
      for (final size in [const Size(320, 640), const Size(360, 640)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const AdditionalToolsScreen(),
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.byType(AdditionalToolsScreen), findsOneWidget);
      }
    });
  });
}
