import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/core/utilities/spaced_repetition_engine.dart';
import 'package:wordly/core/providers/learning_mode_provider.dart';

void main() {
  group('SpacedRepetitionEngine SM-2 Algorithm Tests', () {
    test('First successful recall sets interval to 1 day', () {
      final res = SpacedRepetitionEngine.calculateNextReview(
        currentRepetitions: 0,
        currentEaseFactor: 2.5,
        currentIntervalDays: 0,
        rating: 4,
      );

      expect(res.repetitions, equals(1));
      expect(res.intervalDays, equals(1));
      expect(res.easeFactor, greaterThanOrEqualTo(2.5));
    });

    test('Second successful recall sets interval to 6 days', () {
      final res = SpacedRepetitionEngine.calculateNextReview(
        currentRepetitions: 1,
        currentEaseFactor: 2.5,
        currentIntervalDays: 1,
        rating: 3,
      );

      expect(res.repetitions, equals(2));
      expect(res.intervalDays, equals(6));
    });

    test('Third+ successful recall multiplies interval by easeFactor', () {
      final res = SpacedRepetitionEngine.calculateNextReview(
        currentRepetitions: 2,
        currentEaseFactor: 2.5,
        currentIntervalDays: 6,
        rating: 4,
      );

      expect(res.repetitions, equals(3));
      expect(res.intervalDays, equals(15));
    });

    test('Failed recall resets repetitions to 0 and interval to 1 day', () {
      final res = SpacedRepetitionEngine.calculateNextReview(
        currentRepetitions: 4,
        currentEaseFactor: 2.4,
        currentIntervalDays: 15,
        rating: 1,
      );

      expect(res.repetitions, equals(0));
      expect(res.intervalDays, equals(1));
      expect(res.easeFactor, greaterThanOrEqualTo(1.3));
    });
  });

  group('LearningMode Provider Tests', () {
    test('Supports all 3 academic modes: Immersion, Bilingual, Bengali Guided', () {
      expect(LearningMode.values.length, equals(3));
      expect(LearningMode.values, contains(LearningMode.immersion));
      expect(LearningMode.values, contains(LearningMode.bilingual));
      expect(LearningMode.values, contains(LearningMode.bengaliGuided));
    });
  });
}
