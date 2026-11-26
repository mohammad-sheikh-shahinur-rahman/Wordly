import 'package:shared_preferences/shared_preferences.dart';

enum WeeklyChallengeDay {
  vocabulary,
  grammar,
  reading,
  listening,
  speaking,
  mixed,
  assessment,
}

class WeeklyChallengeTask {
  final WeeklyChallengeDay day;
  final String titleEn;
  final String titleBn;
  final String category;
  final int targetQuestions;

  const WeeklyChallengeTask({
    required this.day,
    required this.titleEn,
    required this.titleBn,
    required this.category,
    this.targetQuestions = 10,
  });
}

class WeeklyChallengeProgress {
  final DateTime weekStart;
  final Map<WeeklyChallengeDay, int> completed;
  final int xp;
  final int streak;
  final bool assessmentCompleted;

  const WeeklyChallengeProgress({
    required this.weekStart,
    this.completed = const {},
    this.xp = 0,
    this.streak = 0,
    this.assessmentCompleted = false,
  });

  int get completedDays => completed.values.where((value) => value > 0).length;
  double get completionRatio => completedDays / 7;
  bool get earnedBadge => completedDays >= 5;
}

class WeeklyChallengeEngine {
  static const tasks = [
    WeeklyChallengeTask(
      day: WeeklyChallengeDay.vocabulary,
      titleEn: 'Vocabulary Monday',
      titleBn: 'সোমবার: Vocabulary',
      category: 'vocabulary',
    ),
    WeeklyChallengeTask(
      day: WeeklyChallengeDay.grammar,
      titleEn: 'Grammar Tuesday',
      titleBn: 'মঙ্গলবার: Grammar',
      category: 'grammar',
    ),
    WeeklyChallengeTask(
      day: WeeklyChallengeDay.reading,
      titleEn: 'Reading Wednesday',
      titleBn: 'বুধবার: Reading',
      category: 'reading_writing',
    ),
    WeeklyChallengeTask(
      day: WeeklyChallengeDay.listening,
      titleEn: 'Listening Thursday',
      titleBn: 'বৃহস্পতিবার: Listening',
      category: 'listening_speaking',
    ),
    WeeklyChallengeTask(
      day: WeeklyChallengeDay.speaking,
      titleEn: 'Speaking Friday',
      titleBn: 'শুক্রবার: Speaking',
      category: 'listening_speaking',
    ),
    WeeklyChallengeTask(
      day: WeeklyChallengeDay.mixed,
      titleEn: 'Mixed Saturday',
      titleBn: 'শনিবার: Mixed Test',
      category: 'general_academic',
    ),
    WeeklyChallengeTask(
      day: WeeklyChallengeDay.assessment,
      titleEn: 'Weekly Assessment',
      titleBn: 'রবিবার: সাপ্তাহিক মূল্যায়ন',
      category: 'general_academic',
    ),
  ];

  static WeeklyChallengeTask taskFor(DateTime date) => tasks[date.weekday - 1];

  static DateTime weekStart(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return normalized.subtract(Duration(days: normalized.weekday - 1));
  }

  static int xpForCompletion({required int score, required bool assessment}) {
    final base = score.clamp(0, 100);
    return base + (assessment ? 50 : 20);
  }
}

class WeeklyChallengeStore {
  const WeeklyChallengeStore();

  Future<void> recordCompletion({
    required DateTime date,
    required int score,
    required bool assessment,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final week = WeeklyChallengeEngine.weekStart(date).toIso8601String();
    final day = date.weekday - 1;
    await preferences.setString('weeklyChallenge.weekStart', week);
    await preferences.setInt('weeklyChallenge.day.$day', score.clamp(0, 100));
    final xp = preferences.getInt('weeklyChallenge.xp') ?? 0;
    await preferences.setInt(
      'weeklyChallenge.xp',
      xp +
          WeeklyChallengeEngine.xpForCompletion(
            score: score,
            assessment: assessment,
          ),
    );
    if (assessment) {
      await preferences.setBool('weeklyChallenge.assessmentCompleted', true);
    }
  }

  Future<WeeklyChallengeProgress> load(DateTime date) async {
    final preferences = await SharedPreferences.getInstance();
    final currentWeek = WeeklyChallengeEngine.weekStart(date);
    final storedWeek = DateTime.tryParse(
      preferences.getString('weeklyChallenge.weekStart') ?? '',
    );
    if (storedWeek == null ||
        WeeklyChallengeEngine.weekStart(storedWeek) != currentWeek) {
      return WeeklyChallengeProgress(weekStart: currentWeek);
    }

    final completed = <WeeklyChallengeDay, int>{};
    for (var index = 0; index < 7; index++) {
      final score = preferences.getInt('weeklyChallenge.day.$index');
      if (score != null) {
        completed[WeeklyChallengeDay.values[index]] = score;
      }
    }
    return WeeklyChallengeProgress(
      weekStart: currentWeek,
      completed: completed,
      xp: preferences.getInt('weeklyChallenge.xp') ?? 0,
      assessmentCompleted:
          preferences.getBool('weeklyChallenge.assessmentCompleted') ?? false,
    );
  }
}
