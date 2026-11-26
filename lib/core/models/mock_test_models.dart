import 'dart:convert';

/// Dynamic Examination Board Definition
class ExamBoard {
  final String id;
  final String nameEn;
  final String nameBn;
  final String code;
  final String country;
  final String descriptionEn;
  final String descriptionBn;
  final String scoringType; // 'band_9', 'cambridge_grade', 'percentage', 'score_1600'
  final double defaultNegativeMarking;

  const ExamBoard({
    required this.id,
    required this.nameEn,
    required this.nameBn,
    required this.code,
    required this.country,
    required this.descriptionEn,
    required this.descriptionBn,
    this.scoringType = 'percentage',
    this.defaultNegativeMarking = 0.0,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'nameEn': nameEn,
    'nameBn': nameBn,
    'code': code,
    'country': country,
    'descriptionEn': descriptionEn,
    'descriptionBn': descriptionBn,
    'scoringType': scoringType,
    'defaultNegativeMarking': defaultNegativeMarking,
  };

  factory ExamBoard.fromMap(Map<String, dynamic> map) => ExamBoard(
    id: map['id']?.toString() ?? '',
    nameEn: map['nameEn']?.toString() ?? '',
    nameBn: map['nameBn']?.toString() ?? '',
    code: map['code']?.toString() ?? '',
    country: map['country']?.toString() ?? '',
    descriptionEn: map['descriptionEn']?.toString() ?? '',
    descriptionBn: map['descriptionBn']?.toString() ?? '',
    scoringType: map['scoringType']?.toString() ?? 'percentage',
    defaultNegativeMarking: (map['defaultNegativeMarking'] as num?)?.toDouble() ?? 0.0,
  );
}

/// Standard categories aligned with Wordly 1,150+ target roadmap
enum MockCategory {
  grammar,
  vocabulary,
  oLevelIgcse,
  aLevel,
  ielts,
  toeflPteDet,
  readingWriting,
  listeningSpeaking,
  generalAcademic,
}

extension MockCategoryExtension on MockCategory {
  String get id {
    switch (this) {
      case MockCategory.grammar: return 'grammar';
      case MockCategory.vocabulary: return 'vocabulary';
      case MockCategory.oLevelIgcse: return 'o_level_igcse';
      case MockCategory.aLevel: return 'a_level';
      case MockCategory.ielts: return 'ielts';
      case MockCategory.toeflPteDet: return 'toefl_pte_det';
      case MockCategory.readingWriting: return 'reading_writing';
      case MockCategory.listeningSpeaking: return 'listening_speaking';
      case MockCategory.generalAcademic: return 'general_academic';
    }
  }

  String get titleEn {
    switch (this) {
      case MockCategory.grammar: return 'English Grammar';
      case MockCategory.vocabulary: return 'Vocabulary Master';
      case MockCategory.oLevelIgcse: return 'O Level & IGCSE';
      case MockCategory.aLevel: return 'AS & A Level';
      case MockCategory.ielts: return 'IELTS Academic & General';
      case MockCategory.toeflPteDet: return 'TOEFL, PTE & DET';
      case MockCategory.readingWriting: return 'Reading & Writing Lab';
      case MockCategory.listeningSpeaking: return 'Listening & Speaking Lab';
      case MockCategory.generalAcademic: return 'General & Academic English';
    }
  }

  String get titleBn {
    switch (this) {
      case MockCategory.grammar: return 'ইংরেজি ব্যাকরণ (Grammar)';
      case MockCategory.vocabulary: return 'শব্দভাণ্ডার (Vocabulary)';
      case MockCategory.oLevelIgcse: return 'ও লেভেল ও আইজিসিএসই';
      case MockCategory.aLevel: return 'এ লেভেল ও এএস লেভেল';
      case MockCategory.ielts: return 'আইইএলটিএস (IELTS)';
      case MockCategory.toeflPteDet: return 'টোফেল, পিটিই ও ডিইটি';
      case MockCategory.readingWriting: return 'রিডিং ও রাইটিং ল্যাব';
      case MockCategory.listeningSpeaking: return 'লিসেনিং ও স্পিকিং ল্যাব';
      case MockCategory.generalAcademic: return 'জেনারেল ও একাডেমিক ইংলিশ';
    }
  }

  int get plannedTarget {
    switch (this) {
      case MockCategory.grammar: return 150;
      case MockCategory.vocabulary: return 100;
      case MockCategory.oLevelIgcse: return 150;
      case MockCategory.aLevel: return 100;
      case MockCategory.ielts: return 150;
      case MockCategory.toeflPteDet: return 100;
      case MockCategory.readingWriting: return 100;
      case MockCategory.listeningSpeaking: return 100;
      case MockCategory.generalAcademic: return 100;
    }
  }
}

/// Supported Question Types
enum QuestionType {
  singleChoice,
  multiSelect,
  trueFalse,
  fillBlank,
  sentenceCorrection,
  errorIdentification,
  matching,
  readingComprehension,
  vocabInContext,
  sentenceRearrange,
  listeningComprehension,
  writingTask,
  speakingTask,
}

QuestionType questionTypeFromString(String val) {
  return QuestionType.values.firstWhere(
    (e) => e.name == val || e.toString().split('.').last == val,
    orElse: () => QuestionType.singleChoice,
  );
}

/// Metadata header for a test
class MockTestMetadata {
  final String id;
  final String boardId;
  final String category;
  final String subCategory;
  final String titleEn;
  final String titleBn;
  final String descriptionEn;
  final String descriptionBn;
  final String examType; // fullLength, sectionWise, topicWise, timed, practice, diagnostic
  final int durationMinutes;
  final int totalMarks;
  final int passMarks;
  final double negativeMarkingFactor;
  final int questionCount;
  final String status; // draft, reviewed, approved, published
  final String version;
  final List<String> tags;
  final bool isDownloaded;

  const MockTestMetadata({
    required this.id,
    required this.boardId,
    required this.category,
    required this.subCategory,
    required this.titleEn,
    required this.titleBn,
    required this.descriptionEn,
    required this.descriptionBn,
    required this.examType,
    required this.durationMinutes,
    required this.totalMarks,
    required this.passMarks,
    this.negativeMarkingFactor = 0.0,
    required this.questionCount,
    this.status = 'published',
    this.version = '1.0',
    this.tags = const [],
    this.isDownloaded = true,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'boardId': boardId,
    'category': category,
    'subCategory': subCategory,
    'titleEn': titleEn,
    'titleBn': titleBn,
    'descriptionEn': descriptionEn,
    'descriptionBn': descriptionBn,
    'examType': examType,
    'durationMinutes': durationMinutes,
    'totalMarks': totalMarks,
    'passMarks': passMarks,
    'negativeMarkingFactor': negativeMarkingFactor,
    'questionCount': questionCount,
    'status': status,
    'version': version,
    'tags': jsonEncode(tags),
    'isDownloaded': isDownloaded ? 1 : 0,
  };

  factory MockTestMetadata.fromMap(Map<String, dynamic> map) {
    List<String> tagsList = [];
    if (map['tags'] != null) {
      if (map['tags'] is List) {
        tagsList = (map['tags'] as List).map((e) => e.toString()).toList();
      } else if (map['tags'] is String) {
        try {
          final decoded = jsonDecode(map['tags'] as String);
          if (decoded is List) tagsList = decoded.map((e) => e.toString()).toList();
        } catch (_) {}
      }
    }

    return MockTestMetadata(
      id: map['id']?.toString() ?? '',
      boardId: map['boardId']?.toString() ?? 'cambridge',
      category: map['category']?.toString() ?? 'grammar',
      subCategory: map['subCategory']?.toString() ?? 'general',
      titleEn: map['titleEn']?.toString() ?? '',
      titleBn: map['titleBn']?.toString() ?? '',
      descriptionEn: map['descriptionEn']?.toString() ?? '',
      descriptionBn: map['descriptionBn']?.toString() ?? '',
      examType: map['examType']?.toString() ?? 'fullLength',
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 30,
      totalMarks: (map['totalMarks'] as num?)?.toInt() ?? 25,
      passMarks: (map['passMarks'] as num?)?.toInt() ?? 15,
      negativeMarkingFactor: (map['negativeMarkingFactor'] as num?)?.toDouble() ?? 0.0,
      questionCount: (map['questionCount'] as num?)?.toInt() ?? 0,
      status: map['status']?.toString() ?? 'published',
      version: map['version']?.toString() ?? '1.0',
      tags: tagsList,
      isDownloaded: (map['isDownloaded'] as int? ?? 1) == 1,
    );
  }
}

/// Question model supporting 13 question types
class MockQuestion {
  final String id;
  final String testId;
  final String sectionId;
  final String sectionTitleEn;
  final String sectionTitleBn;
  final int questionIndex;
  final QuestionType questionType;
  final String promptEn;
  final String promptBn;
  final String? contextPassageEn;
  final String? contextPassageBn;
  final String? audioScript;
  final List<String> options;
  final String correctAnswer; // Can be JSON array string for multiSelect
  final String explanationEn;
  final String explanationBn;
  final int marks;
  final double negativeMarks;
  final String topic;
  final String difficulty; // beginner, intermediate, advanced, mastery
  final Map<String, dynamic>? rubricCriteria;

  const MockQuestion({
    required this.id,
    required this.testId,
    required this.sectionId,
    required this.sectionTitleEn,
    required this.sectionTitleBn,
    required this.questionIndex,
    required this.questionType,
    required this.promptEn,
    required this.promptBn,
    this.contextPassageEn,
    this.contextPassageBn,
    this.audioScript,
    required this.options,
    required this.correctAnswer,
    required this.explanationEn,
    required this.explanationBn,
    this.marks = 1,
    this.negativeMarks = 0.0,
    required this.topic,
    this.difficulty = 'intermediate',
    this.rubricCriteria,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'testId': testId,
    'sectionId': sectionId,
    'sectionTitleEn': sectionTitleEn,
    'sectionTitleBn': sectionTitleBn,
    'questionIndex': questionIndex,
    'questionType': questionType.name,
    'promptEn': promptEn,
    'promptBn': promptBn,
    'contextPassageEn': contextPassageEn,
    'contextPassageBn': contextPassageBn,
    'audioScript': audioScript,
    'options': jsonEncode(options),
    'correctAnswer': correctAnswer,
    'explanationEn': explanationEn,
    'explanationBn': explanationBn,
    'marks': marks,
    'negativeMarks': negativeMarks,
    'topic': topic,
    'difficulty': difficulty,
    'rubricCriteria': rubricCriteria != null ? jsonEncode(rubricCriteria) : null,
  };

  factory MockQuestion.fromMap(Map<String, dynamic> map) {
    List<String> optionsList = [];
    if (map['options'] != null) {
      if (map['options'] is List) {
        optionsList = (map['options'] as List).map((e) => e.toString()).toList();
      } else if (map['options'] is String) {
        try {
          final dec = jsonDecode(map['options'] as String);
          if (dec is List) optionsList = dec.map((e) => e.toString()).toList();
        } catch (_) {}
      }
    }

    Map<String, dynamic>? rubric;
    if (map['rubricCriteria'] != null) {
      if (map['rubricCriteria'] is Map) {
        rubric = Map<String, dynamic>.from(map['rubricCriteria'] as Map);
      } else if (map['rubricCriteria'] is String) {
        try {
          rubric = jsonDecode(map['rubricCriteria'] as String) as Map<String, dynamic>;
        } catch (_) {}
      }
    }

    return MockQuestion(
      id: map['id']?.toString() ?? '',
      testId: map['testId']?.toString() ?? '',
      sectionId: map['sectionId']?.toString() ?? 'sec_1',
      sectionTitleEn: map['sectionTitleEn']?.toString() ?? 'Section 1',
      sectionTitleBn: map['sectionTitleBn']?.toString() ?? 'সেকশন ১',
      questionIndex: (map['questionIndex'] as num?)?.toInt() ?? 0,
      questionType: questionTypeFromString(map['questionType']?.toString() ?? 'singleChoice'),
      promptEn: map['promptEn']?.toString() ?? '',
      promptBn: map['promptBn']?.toString() ?? '',
      contextPassageEn: map['contextPassageEn']?.toString(),
      contextPassageBn: map['contextPassageBn']?.toString(),
      audioScript: map['audioScript']?.toString(),
      options: optionsList,
      correctAnswer: map['correctAnswer']?.toString() ?? '',
      explanationEn: map['explanationEn']?.toString() ?? '',
      explanationBn: map['explanationBn']?.toString() ?? '',
      marks: (map['marks'] as num?)?.toInt() ?? 1,
      negativeMarks: (map['negativeMarks'] as num?)?.toDouble() ?? 0.0,
      topic: map['topic']?.toString() ?? 'General',
      difficulty: map['difficulty']?.toString() ?? 'intermediate',
      rubricCriteria: rubric,
    );
  }
}

/// Attempt record saved in database
class MockTestAttempt {
  final int? id;
  final String testId;
  final String testTitle;
  final String boardId;
  final String category;
  final DateTime startedAt;
  final DateTime completedAt;
  final int durationSeconds;
  final int totalMarks;
  final double obtainedMarks;
  final double percentage;
  final String gradeOrBand;
  final int correctCount;
  final int incorrectCount;
  final int unattemptedCount;
  final Map<String, dynamic> sectionBreakdown;
  final Map<String, dynamic> topicBreakdown;
  final List<String> weakTopics;
  final Map<String, dynamic> userAnswers; // questionId -> selectedAnswer

  const MockTestAttempt({
    this.id,
    required this.testId,
    required this.testTitle,
    required this.boardId,
    required this.category,
    required this.startedAt,
    required this.completedAt,
    required this.durationSeconds,
    required this.totalMarks,
    required this.obtainedMarks,
    required this.percentage,
    required this.gradeOrBand,
    required this.correctCount,
    required this.incorrectCount,
    required this.unattemptedCount,
    required this.sectionBreakdown,
    required this.topicBreakdown,
    required this.weakTopics,
    required this.userAnswers,
  });

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'testId': testId,
    'testTitle': testTitle,
    'boardId': boardId,
    'category': category,
    'startedAt': startedAt.toIso8601String(),
    'completedAt': completedAt.toIso8601String(),
    'durationSeconds': durationSeconds,
    'totalMarks': totalMarks,
    'obtainedMarks': obtainedMarks,
    'percentage': percentage,
    'gradeOrBand': gradeOrBand,
    'correctCount': correctCount,
    'incorrectCount': incorrectCount,
    'unattemptedCount': unattemptedCount,
    'sectionBreakdownJson': jsonEncode(sectionBreakdown),
    'topicBreakdownJson': jsonEncode(topicBreakdown),
    'weakTopicsJson': jsonEncode(weakTopics),
    'answersRecordJson': jsonEncode(userAnswers),
  };

  factory MockTestAttempt.fromMap(Map<String, dynamic> map) {
    Map<String, dynamic> secMap = {};
    if (map['sectionBreakdownJson'] != null) {
      try {
        secMap = jsonDecode(map['sectionBreakdownJson'] as String) as Map<String, dynamic>;
      } catch (_) {}
    }

    Map<String, dynamic> topMap = {};
    if (map['topicBreakdownJson'] != null) {
      try {
        topMap = jsonDecode(map['topicBreakdownJson'] as String) as Map<String, dynamic>;
      } catch (_) {}
    }

    List<String> weak = [];
    if (map['weakTopicsJson'] != null) {
      try {
        final dec = jsonDecode(map['weakTopicsJson'] as String);
        if (dec is List) weak = dec.map((e) => e.toString()).toList();
      } catch (_) {}
    }

    Map<String, dynamic> answers = {};
    if (map['answersRecordJson'] != null) {
      try {
        answers = jsonDecode(map['answersRecordJson'] as String) as Map<String, dynamic>;
      } catch (_) {}
    }

    return MockTestAttempt(
      id: map['id'] as int?,
      testId: map['testId']?.toString() ?? '',
      testTitle: map['testTitle']?.toString() ?? '',
      boardId: map['boardId']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      startedAt: DateTime.tryParse(map['startedAt']?.toString() ?? '') ?? DateTime.now(),
      completedAt: DateTime.tryParse(map['completedAt']?.toString() ?? '') ?? DateTime.now(),
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      totalMarks: (map['totalMarks'] as num?)?.toInt() ?? 0,
      obtainedMarks: (map['obtainedMarks'] as num?)?.toDouble() ?? 0.0,
      percentage: (map['percentage'] as num?)?.toDouble() ?? 0.0,
      gradeOrBand: map['gradeOrBand']?.toString() ?? 'N/A',
      correctCount: (map['correctCount'] as num?)?.toInt() ?? 0,
      incorrectCount: (map['incorrectCount'] as num?)?.toInt() ?? 0,
      unattemptedCount: (map['unattemptedCount'] as num?)?.toInt() ?? 0,
      sectionBreakdown: secMap,
      topicBreakdown: topMap,
      weakTopics: weak,
      userAnswers: answers,
    );
  }
}
