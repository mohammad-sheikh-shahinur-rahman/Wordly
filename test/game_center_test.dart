import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/features/games/models/game_models.dart';

void main() {
  group('GameCenter Models and State Tests', () {
    test('GameQuestion parses correctly from JSON', () {
      final json = {
        'id': 'test_q1',
        'prompt': 'Convert to Past Simple',
        'promptBn': 'Past Simple রূপান্তর করুন',
        'options': ['I went', 'I go', 'I will go'],
        'correctIndex': 0,
        'hintEn': 'Past tense form',
        'hintBn': 'অতীত রূপ',
        'explanationEn': 'Went is Past Simple of Go.',
        'explanationBn': 'Went হলো Go এর অতীত রূপ।',
        'category': 'Grammar',
        'level': 'A2',
        'xpReward': 20,
      };

      final q = GameQuestion.fromJson(json);

      expect(q.id, equals('test_q1'));
      expect(q.prompt, equals('Convert to Past Simple'));
      expect(q.correctIndex, equals(0));
      expect(q.xpReward, equals(20));
      expect(q.options.length, equals(3));
    });

    test('GameSessionState tracks rewards and streak accurately', () {
      final state = GameSessionState();
      expect(state.score, equals(0));

      state.score += 100;
      state.xpEarned += 25;
      state.streak += 1;

      expect(state.score, equals(100));
      expect(state.xpEarned, equals(25));
      expect(state.streak, equals(1));
    });
  });
}
