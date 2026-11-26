import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/core/models/mock_test_models.dart';
import 'package:wordly/core/utilities/adaptive_learning_engine.dart';
import 'package:wordly/core/utilities/weekly_challenge_engine.dart';

void main() {
  test('adaptive engine raises difficulty above 85 percent', () {
    const engine = AdaptiveLearningEngine();
    final result = engine.decide(
      recentResults: List<bool>.filled(10, true),
      currentDifficulty: 'elementary',
      topicMistakes: const {},
    );

    expect(result.action, AdaptiveAction.increaseDifficulty);
    expect(result.nextDifficulty, 'intermediate');
  });

  test('adaptive engine identifies remedial topics after three mistakes', () {
    const engine = AdaptiveLearningEngine();
    final result = engine.decide(
      recentResults: [true, false, false, false],
      currentDifficulty: 'intermediate',
      topicMistakes: const {'Articles': 3, 'Tenses': 2},
    );

    expect(result.action, AdaptiveAction.decreaseDifficulty);
    expect(result.remedialTopics, contains('Articles'));
  });

  test('diagnostic report maps percentage and section accuracy', () {
    final report = const DiagnosticReportBuilder().build(
      MockTestAttempt(
        testId: 'dyn_diag_1',
        testTitle: 'Diagnostic',
        boardId: 'general_cefr',
        category: 'general_academic',
        startedAt: DateTime(2026, 1, 1),
        completedAt: DateTime(2026, 1, 1),
        durationSeconds: 100,
        totalMarks: 20,
        obtainedMarks: 12,
        percentage: 60,
        gradeOrBand: 'A2',
        correctCount: 12,
        incorrectCount: 8,
        unattemptedCount: 0,
        sectionBreakdown: {
          'Grammar': {'totalMarks': 10, 'obtainedMarks': 4},
          'Vocabulary': {'totalMarks': 10, 'obtainedMarks': 8},
        },
        topicBreakdown: const {},
        weakTopics: const ['Grammar'],
        userAnswers: const {},
      ),
    );

    expect(report.estimatedLevel, 'A2');
    expect(report.strongestSkill, 'Vocabulary');
    expect(report.weakestSkill, 'Grammar');
    expect(report.recommendedPath, contains('Grammar'));
  });

  test('weekly challenge has seven ordered tasks and Sunday assessment', () {
    expect(WeeklyChallengeEngine.tasks, hasLength(7));
    expect(
      WeeklyChallengeEngine.taskFor(DateTime(2026, 11, 8)).day,
      WeeklyChallengeDay.assessment,
    );
    expect(
      WeeklyChallengeEngine.weekStart(DateTime(2026, 11, 5)),
      DateTime(2026, 11, 2),
    );
  });
}
