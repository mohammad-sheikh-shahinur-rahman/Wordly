import 'package:shared_preferences/shared_preferences.dart';
import '../models/mock_test_models.dart';

enum AdaptiveAction { increaseDifficulty, keepDifficulty, decreaseDifficulty }

class AdaptiveDecision {
  final AdaptiveAction action;
  final String nextDifficulty;
  final List<String> remedialTopics;

  const AdaptiveDecision({
    required this.action,
    required this.nextDifficulty,
    required this.remedialTopics,
  });
}

class AdaptiveLearningEngine {
  const AdaptiveLearningEngine();

  AdaptiveDecision decide({
    required List<bool> recentResults,
    required String currentDifficulty,
    required Map<String, int> topicMistakes,
  }) {
    final window = recentResults.length > 10
        ? recentResults.sublist(recentResults.length - 10)
        : recentResults;
    final accuracy = window.isEmpty
        ? 0.0
        : window.where((result) => result).length / window.length;

    final action = accuracy > 0.85
        ? AdaptiveAction.increaseDifficulty
        : accuracy < 0.60
        ? AdaptiveAction.decreaseDifficulty
        : AdaptiveAction.keepDifficulty;

    return AdaptiveDecision(
      action: action,
      nextDifficulty: _nextDifficulty(currentDifficulty, action),
      remedialTopics: topicMistakes.entries
          .where((entry) => entry.value >= 3)
          .map((entry) => entry.key)
          .where((topic) => topic.trim().isNotEmpty)
          .toList(),
    );
  }

  String _nextDifficulty(String current, AdaptiveAction action) {
    const levels = [
      'beginner',
      'elementary',
      'intermediate',
      'advanced',
      'mastery',
    ];
    final normalized = current.toLowerCase();
    final index = levels.indexOf(normalized);
    if (index < 0 || action == AdaptiveAction.keepDifficulty) {
      return normalized;
    }

    if (action == AdaptiveAction.increaseDifficulty) {
      return levels[(index + 1).clamp(0, levels.length - 1)];
    }
    return levels[(index - 1).clamp(0, levels.length - 1)];
  }
}

class AdaptiveSessionStore {
  const AdaptiveSessionStore();

  Future<void> save({
    required String difficulty,
    required List<bool> recentResults,
    required Map<String, int> topicMistakes,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('adaptive.difficulty', difficulty);
    await preferences.setStringList(
      'adaptive.results',
      recentResults.map((result) => result ? '1' : '0').toList(),
    );
    await preferences.setStringList(
      'adaptive.topicMistakes',
      topicMistakes.entries
          .map((entry) => '${entry.key}=${entry.value}')
          .toList(),
    );
  }

  Future<Map<String, dynamic>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final mistakes = <String, int>{};
    for (final item
        in preferences.getStringList('adaptive.topicMistakes') ?? []) {
      final separator = item.lastIndexOf('=');
      if (separator <= 0) continue;
      mistakes[item.substring(0, separator)] =
          int.tryParse(item.substring(separator + 1)) ?? 0;
    }
    return {
      'difficulty': preferences.getString('adaptive.difficulty') ?? 'beginner',
      'recentResults': (preferences.getStringList('adaptive.results') ?? [])
          .map((value) => value == '1')
          .toList(),
      'topicMistakes': mistakes,
    };
  }

  /// Convenience used by the exam screen after each submitted attempt:
  /// merges `entries` (topic → correct?) into the rolling window, updates
  /// topic-mistake counts, re-runs the rule-based decision and persists it.
  /// Correctness history is capped at 30 entries so the last-10 window used
  /// by AdaptiveLearningEngine stays meaningful without unbounded growth.
  Future<AdaptiveDecision> updateWithResults({
    required String testId,
    required Iterable<MapEntry<String, bool>> entries,
  }) async {
    final current = await load();
    final recentResults = List<bool>.from(
      (current['recentResults'] as List).cast<bool>(),
    );
    final topicMistakes = Map<String, int>.from(
      current['topicMistakes'] as Map<String, int>,
    );
    for (final entry in entries) {
      recentResults.add(entry.value);
      if (!entry.value) {
        topicMistakes[entry.key] = (topicMistakes[entry.key] ?? 0) + 1;
      }
    }
    while (recentResults.length > 30) {
      recentResults.removeAt(0);
    }

    final decision = AdaptiveLearningEngine().decide(
      recentResults: recentResults,
      currentDifficulty: current['difficulty'] as String,
      topicMistakes: topicMistakes,
    );
    await save(
      difficulty: decision.nextDifficulty,
      recentResults: recentResults,
      topicMistakes: topicMistakes,
    );
    return decision;
  }
}

class DiagnosticReport {
  final String estimatedLevel;
  final String strongestSkill;
  final String weakestSkill;
  final String recommendedPath;
  final Map<String, double> skillAccuracy;

  const DiagnosticReport({
    required this.estimatedLevel,
    required this.strongestSkill,
    required this.weakestSkill,
    required this.recommendedPath,
    required this.skillAccuracy,
  });
}

class DiagnosticReportBuilder {
  const DiagnosticReportBuilder();

  DiagnosticReport build(MockTestAttempt attempt) {
    final accuracy = <String, double>{};
    for (final entry in attempt.sectionBreakdown.entries) {
      final section = entry.value is Map
          ? Map<String, dynamic>.from(entry.value as Map)
          : const <String, dynamic>{};
      final total = (section['totalMarks'] as num?)?.toDouble() ?? 0;
      final obtained = (section['obtainedMarks'] as num?)?.toDouble() ?? 0;
      if (total > 0) {
        accuracy[entry.key] = (obtained / total * 100).clamp(0, 100);
      }
    }

    final sorted = accuracy.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final strongest = sorted.isEmpty ? 'General English' : sorted.first.key;
    final weakest = sorted.isEmpty ? 'General English' : sorted.last.key;
    final recommended = accuracy.isEmpty
        ? 'Start with A1 Grammar + Daily Vocabulary'
        : '${_levelPath(attempt.percentage)} ${_skillLabel(weakest)}';

    return DiagnosticReport(
      estimatedLevel: _levelPath(attempt.percentage),
      strongestSkill: strongest,
      weakestSkill: weakest,
      recommendedPath: recommended,
      skillAccuracy: accuracy,
    );
  }

  String _levelPath(double percentage) {
    if (percentage >= 85) {
      return 'B2';
    }
    if (percentage >= 70) {
      return 'B1';
    }
    if (percentage >= 55) {
      return 'A2';
    }
    return 'A1';
  }

  String _skillLabel(String skill) => skill.isEmpty ? 'Grammar' : skill;
}
