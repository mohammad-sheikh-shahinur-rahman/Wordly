import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/core/services/dictionary_api_service.dart';
import 'package:wordly/core/services/datamuse_api_service.dart';
import 'package:wordly/core/services/languagetool_api_service.dart';

void main() {
  group('DictionaryEntry.fromApiMap', () {
    test('parses full Free Dictionary API entry with phonetics audio', () {
      final apiJson = jsonDecode(r'''
[
  {
    "word": "education",
    "phonetic": "ˌɛdjʊˈkeɪʃən",
    "phonetics": [
      { "text": "ˌɛdjʊˈkeɪʃən", "audio": "//ssl.gstatic.com/dictionary/static/sounds/20200429/education--_gb_1.mp3" },
      { "text": "ˌɛdjʊˈkeɪʃən" }
    ],
    "meanings": [
      {
        "partOfSpeech": "noun",
        "definitions": [
          { "definition": "the process of receiving systematic instruction.", "example": "a course of education" },
          { "definition": "teaching of staff." }
        ],
        "synonyms": ["teaching", "schooling"],
        "antonyms": ["ignorance"]
      }
    ]
  }
]
''');
      final entry = DictionaryEntry.fromApiMap((apiJson as List).first as Map<String, dynamic>,
          requestedWord: 'education');

      expect(entry.word, 'education');
      expect(entry.phonetic, 'ˌɛdjʊˈkeɪʃən');
      expect(entry.audioUrl, contains('education--_gb_1.mp3'));
      expect(entry.meanings, hasLength(1));
      expect(entry.meanings.first.partOfSpeech, 'noun');
      expect(entry.meanings.first.definitions, hasLength(2));
      expect(entry.meanings.first.definitions.first.example, 'a course of education');
      expect(entry.meanings.first.synonyms, contains('schooling'));
      expect(entry.meanings.first.antonyms, contains('ignorance'));
    });

    test('handles entry without audio or phonetic text', () {
      final entry = DictionaryEntry.fromApiMap({
        'word': 'check',
        'meanings': [
          {
            'partOfSpeech': 'verb',
            'definitions': [
              {'definition': 'examine something', 'example': 'check the door'}
            ],
          }
        ],
      });

      expect(entry.audioUrl, isEmpty);
      expect(entry.meanings, hasLength(1));
      expect(entry.meanings.first.definitions.first.definition, 'examine something');
    });
  });

  group('DatamuseWord.fromMap', () {
    test('parses score and syllables', () {
      final w = DatamuseWord.fromMap({'word': 'vital', 'score': 5123, 'numSyllables': 2});
      expect(w.word, 'vital');
      expect(w.score, 5123);
      expect(w.numSyllables, 2);
    });

    test('handles missing numeric fields safely', () {
      final w = DatamuseWord.fromMap({'word': 'key'});
      expect(w.score, 0);
      expect(w.numSyllables, 0);
    });
  });

  group('GrammarIssue.fromMap', () {
    test('parses LanguageTool match with replacements and Bengali label', () {
      final match = jsonDecode(r'''
{
  "message": "Did you mean \"plan\"?",
  "offset": 10,
  "length": 4,
  "type": { "typeName": "Misspelling" },
  "replacements": [
    { "value": "plan" },
    { "value": "plane" }
  ]
}
''') as Map<String, dynamic>;
      final issue = GrammarIssue.fromMap(match);

      expect(issue.message, contains('Did you mean'));
      expect(issue.offset, 10);
      expect(issue.length, 4);
      expect(issue.issueType, 'misspelling');
      expect(issue.labelBn, 'বানান');
      expect(issue.replacements, hasLength(2));
      expect(issue.replacements.first, 'plan');
    });

    test('maps grammar type to Bengali label', () {
      final issue = GrammarIssue.fromMap({
        'message': 'Possible agreement error.',
        'offset': 0,
        'length': 5,
        'type': {'typeName': 'Grammar'},
        'replacements': [],
      });
      expect(issue.labelBn, 'ব্যাকরণ');
      expect(issue.replacements, isEmpty);
    });

    test('falls back to other label for unknown type', () {
      final issue = GrammarIssue.fromMap({
        'message': 'Some style advice.',
        'offset': 0,
        'length': 2,
        'type': {'typeName': 'SomethingNew'},
        'replacements': [],
      });
      expect(issue.labelBn, 'অন্যান্য');
    });
  });
}
