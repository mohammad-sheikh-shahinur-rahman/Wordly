class SM2Result {
  final int repetitions;
  final double easeFactor;
  final int intervalDays;
  final DateTime nextReviewDate;

  SM2Result({
    required this.repetitions,
    required this.easeFactor,
    required this.intervalDays,
    required this.nextReviewDate,
  });
}

class SpacedRepetitionEngine {
  /// Rating:
  /// 0: Total blackout
  /// 1: Wrong answer
  /// 2: Hard / Difficult
  /// 3: Good / Moderate effort
  /// 4: Easy / Perfect recall
  static SM2Result calculateNextReview({
    required int currentRepetitions,
    required double currentEaseFactor,
    required int currentIntervalDays,
    required int rating,
  }) {
    int nextRepetitions;
    int nextInterval;
    double nextEaseFactor;

    final q = rating.clamp(0, 5);

    if (q >= 3) {
      if (currentRepetitions == 0) {
        nextInterval = 1;
      } else if (currentRepetitions == 1) {
        nextInterval = 6;
      } else {
        nextInterval = (currentIntervalDays * currentEaseFactor).round();
      }
      nextRepetitions = currentRepetitions + 1;
    } else {
      nextRepetitions = 0;
      nextInterval = 1;
    }

    nextEaseFactor = currentEaseFactor + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02));
    if (nextEaseFactor < 1.3) {
      nextEaseFactor = 1.3;
    }

    final nextReviewDate = DateTime.now().add(Duration(days: nextInterval));

    return SM2Result(
      repetitions: nextRepetitions,
      easeFactor: double.parse(nextEaseFactor.toStringAsFixed(2)),
      intervalDays: nextInterval,
      nextReviewDate: nextReviewDate,
    );
  }
}
