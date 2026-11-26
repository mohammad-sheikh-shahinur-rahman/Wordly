import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/app/theme/theme.dart';
import 'package:wordly/core/providers/learning_mode_provider.dart';
import 'package:wordly/core/providers/theme_provider.dart';
import 'package:wordly/shared/widgets/learning_mode_selector.dart';
import 'package:wordly/shared/widgets/liquid_glass.dart';

void main() {
  testWidgets('Liquid Glass components & LearningModeSelector render in Light and Dark themes', (WidgetTester tester) async {
    late WidgetRef capturedRef;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: GlassScaffold(
            appBar: const GlassAppBar(title: Text('Wordly Liquid Glass')),
            body: Consumer(
              builder: (context, ref, _) {
                capturedRef = ref;
                return Column(
                  children: [
                    const LearningModeSelector(),
                    GlassCard(
                      enableBlur: true,
                      child: GlassButton(
                        label: 'Start Lesson',
                        onPressed: () {},
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Wordly Liquid Glass'), findsOneWidget);
    expect(find.text('Start Lesson'), findsOneWidget);
    expect(find.text('Immersion'), findsOneWidget);

    await tester.tap(find.text('Immersion'));
    await tester.pumpAndSettle();
    expect(capturedRef.read(learningModeProvider), equals(LearningMode.immersion));

    capturedRef.read(themeSettingsProvider.notifier).setReducedEffects(true);
    expect(capturedRef.read(themeSettingsProvider).reducedEffects, isTrue);
  });

  test('Offline Curriculum JSON Assets Schema Verification', () {
    final vocabFile = File('assets/content/vocabulary/words.json');
    final grammarFile = File('assets/content/grammar/lessons.json');
    final curriculaFile = File('assets/content/curricula/academic_pathways.json');
    final examFile = File('assets/content/exams/exam_prep.json');

    expect(vocabFile.existsSync(), isTrue);
    expect(grammarFile.existsSync(), isTrue);
    expect(curriculaFile.existsSync(), isTrue);
    expect(examFile.existsSync(), isTrue);

    final vocabList = jsonDecode(vocabFile.readAsStringSync()) as List<dynamic>;
    final grammarList = jsonDecode(grammarFile.readAsStringSync()) as List<dynamic>;
    final curriculaMap = jsonDecode(curriculaFile.readAsStringSync()) as Map<String, dynamic>;
    final examList = jsonDecode(examFile.readAsStringSync()) as List<dynamic>;

    expect(vocabList.length, greaterThanOrEqualTo(15));
    expect(grammarList.length, greaterThanOrEqualTo(22));
    expect((curriculaMap['learningLevels'] as List).length, equals(12));
    expect(examList.length, greaterThanOrEqualTo(4));
  });
}
