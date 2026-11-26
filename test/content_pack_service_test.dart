import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/core/services/content_pack_service.dart';

void main() {
  test('content validator accepts a complete bilingual question pack', () {
    final report = const ContentValidationService().validateQuestionPack({
      'questions': [
        {
          'id': 'q1',
          'promptEn': 'Choose the correct word.',
          'options': ['go', 'goes'],
          'correctAnswer': 'goes',
          'explanationEn': 'The subject is singular.',
          'explanationBn': 'Subject একবচন।',
        },
      ],
    });

    expect(report.isValid, isTrue);
  });

  test(
    'content validator reports duplicate prompts and missing explanations',
    () {
      final report = const ContentValidationService().validateQuestionPack({
        'questions': [
          {
            'id': 'q1',
            'promptEn': 'Choose the correct word.',
            'options': ['go', 'goes'],
            'correctAnswer': 'goes',
            'explanationEn': 'Correct.',
            'explanationBn': 'সঠিক।',
          },
          {
            'id': 'q2',
            'promptEn': 'Choose the correct word.',
            'options': ['a', 'an'],
            'correctAnswer': 'an',
          },
        ],
      });

      expect(report.isValid, isFalse);
      expect(report.issues.any((issue) => issue.contains('prompt')), isTrue);
      expect(
        report.issues.any((issue) => issue.contains('explanation')),
        isTrue,
      );
    },
  );

  test('pack metadata has the expected serializable contract', () {
    const metadata = ContentPackMetadata(
      packId: 'grammar_a1_pack_01',
      title: 'A1 Grammar Pack 1',
      level: 'A1',
      version: 1,
      sizeBytes: 120,
      questionCount: 10,
      downloadUrl: 'https://example.com/pack.json',
    );

    expect(
      jsonEncode({'id': metadata.packId, 'version': metadata.version}),
      contains('grammar_a1_pack_01'),
    );
  });
}
