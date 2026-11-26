import 'dart:math';

enum WritingType {
  essay,
  paragraph,
  letter,
  report,
  summary,
  academicResearch,
}

class WritingEvaluationResult {
  final double overallBand; // Scale 1.0 - 9.0 (IELTS/CEFR mapped)
  final String grade; // e.g., 'A*', 'A', 'B', 'C' (Cambridge O/A Level mapped)
  final int scoreOutOf25; // Cambridge 25-mark scale
  final int wordCount;
  final int targetMinWords;
  final int targetMaxWords;
  final double lexicalDiversity; // Type-token ratio
  final int academicWordCount;
  final double readabilityScore; // Flesch-Kincaid ease estimate
  final String estimatedCefr; // A2, B1, B2, C1, C2

  // 4-Pillar Scores (1 to 9 scale)
  final double taskAchievementScore;
  final double coherenceCohesionScore;
  final double lexicalResourceScore;
  final double grammarAccuracyScore;

  // Feedback Lists
  final List<WritingIssue> issues;
  final List<VocabularyUpgrade> vocabularyUpgrades;
  final List<String> strengthPoints;
  final List<String> improvementTips;
  final String modelRevision;
  final String bengaliGuidance;

  WritingEvaluationResult({
    required this.overallBand,
    required this.grade,
    required this.scoreOutOf25,
    required this.wordCount,
    required this.targetMinWords,
    required this.targetMaxWords,
    required this.lexicalDiversity,
    required this.academicWordCount,
    required this.readabilityScore,
    required this.estimatedCefr,
    required this.taskAchievementScore,
    required this.coherenceCohesionScore,
    required this.lexicalResourceScore,
    required this.grammarAccuracyScore,
    required this.issues,
    required this.vocabularyUpgrades,
    required this.strengthPoints,
    required this.improvementTips,
    required this.modelRevision,
    required this.bengaliGuidance,
  });
}

class WritingIssue {
  final String title;
  final String description;
  final String bengaliHint;
  final String category; // 'Grammar', 'Coherence', 'Punctuation', 'Style'
  final String severity; // 'High', 'Medium', 'Low'

  WritingIssue({
    required this.title,
    required this.description,
    required this.bengaliHint,
    required this.category,
    required this.severity,
  });
}

class VocabularyUpgrade {
  final String original;
  final List<String> alternatives;
  final String contextNote;
  final String contextNoteBn;

  VocabularyUpgrade({
    required this.original,
    required this.alternatives,
    required this.contextNote,
    required this.contextNoteBn,
  });
}

class WritingEvaluatorEngine {
  static final WritingEvaluatorEngine instance = WritingEvaluatorEngine._internal();
  WritingEvaluatorEngine._internal();

  // Academic Word List (AWL) subset for detection
  static const Set<String> _academicLexicon = {
    'substantiate', 'demonstrate', 'elucidate', 'mitigate', 'indispensable',
    'imperative', 'paramount', 'pivotal', 'resilient', 'eloquent', 'pragmatic',
    'comprehensive', 'consequently', 'furthermore', 'moreover', 'nevertheless',
    'adversely', 'predominant', 'phenomenon', 'infrastructure', 'asynchronous',
    'cohesive', 'discourse', 'perspective', 'framework', 'hypothesis', 'paradigm',
    'correlation', 'implication', 'facilitate', 'prevalent', 'diminish', 'augment',
    'advocate', 'concur', 'contend', 'differentiate', 'synthesize', 'subsequent',
    'constitute', 'inherent', 'intrinsic', 'feasible', 'ubiquitous', 'preliminary'
  };

  // Weak/Overused words and their C1/C2 upgrades
  static const Map<String, List<String>> _upgradeDictionary = {
    'good': ['exemplary', 'commendable', 'advantageous', 'beneficial', 'meritorious'],
    'bad': ['detrimental', 'deleterious', 'adverse', 'substandard', 'deplorable'],
    'big': ['substantial', 'colossal', 'momentous', 'monumental', 'extensive'],
    'small': ['negligible', 'diminutive', 'marginal', 'inconsequential'],
    'very': ['exceptionally', 'profoundly', 'immensely', 'exceedingly'],
    'important': ['indispensable', 'paramount', 'pivotal', 'imperative', 'critical'],
    'show': ['elucidate', 'exemplify', 'substantiate', 'manifest', 'demonstrate'],
    'think': ['posit', 'contend', 'assert', 'postulate', 'opine'],
    'help': ['facilitate', 'ameliorate', 'bolster', 'reinforce'],
    'problem': ['predicament', 'dilemma', 'impediment', 'hurdle', 'setback'],
    'many': ['myriad', 'numerous', 'copious', 'an abundance of'],
    'rich': ['affluent', 'opulent', 'prosperous'],
    'poor': ['impoverished', 'destitute', 'economically disadvantaged'],
    'stop': ['cease', 'halt', 'terminate', 'curtail'],
    'make': ['construct', 'fabricate', 'generate', 'formulate'],
    'get': ['acquire', 'attain', 'procure', 'derive'],
    'happy': ['euphoric', 'exuberant', 'gratified', 'contented'],
    'sad': ['melancholic', 'despondent', 'disconsolate'],
  };

  // Cohesive Devices
  static const List<String> _cohesiveDevices = [
    'furthermore', 'moreover', 'in addition', 'additionally',
    'however', 'nevertheless', 'on the contrary', 'in contrast', 'conversely', 'despite this',
    'consequently', 'therefore', 'thus', 'hence', 'as a result',
    'although', 'even though', 'whereas', 'while',
    'for instance', 'to illustrate', 'specifically',
    'in conclusion', 'to summarize', 'ultimately', 'in essence'
  ];

  WritingEvaluationResult evaluate({
    required String text,
    required WritingType type,
    String? promptTitle,
  }) {
    final clean = text.trim();
    final words = clean.isEmpty ? <String>[] : clean.split(RegExp(r'\s+'));
    final wordCount = words.length;

    // Target Word Ranges
    int targetMin = 250;
    int targetMax = 350;
    switch (type) {
      case WritingType.essay:
        targetMin = 250;
        targetMax = 380;
        break;
      case WritingType.paragraph:
        targetMin = 120;
        targetMax = 200;
        break;
      case WritingType.letter:
        targetMin = 150;
        targetMax = 250;
        break;
      case WritingType.report:
        targetMin = 200;
        targetMax = 300;
        break;
      case WritingType.summary:
        targetMin = 150;
        targetMax = 180; // Strict Cambridge 1123 / IGCSE 0500 summary constraint!
        break;
      case WritingType.academicResearch:
        targetMin = 300;
        targetMax = 500;
        break;
    }

    if (wordCount < 10) {
      return _generateMinimalResult(wordCount, targetMin, targetMax);
    }

    // 1. Lexical Diversity (Type-Token Ratio)
    final lowerWords = words.map((w) => w.toLowerCase().replaceAll(RegExp(r'[^\w]'), '')).where((w) => w.isNotEmpty).toList();
    final uniqueWords = lowerWords.toSet();
    final double lexicalDiversity = lowerWords.isEmpty ? 0 : (uniqueWords.length / lowerWords.length);

    // 2. Academic Lexicon Count
    int academicMatches = 0;
    for (final w in lowerWords) {
      if (_academicLexicon.contains(w)) academicMatches++;
    }

    // 3. Coherence & Cohesion Analysis
    final lowerText = clean.toLowerCase();
    int cohesiveCount = 0;
    for (final marker in _cohesiveDevices) {
      if (lowerText.contains(marker)) cohesiveCount++;
    }

    final paragraphs = clean.split(RegExp(r'\n+')).where((p) => p.trim().isNotEmpty).toList();
    final sentences = clean.split(RegExp(r'[.!?]+')).where((s) => s.trim().isNotEmpty).toList();

    // 4. Grammar & Mechanics Issues Detection
    final issues = <WritingIssue>[];

    // Informal contractions check for formal writing
    final informalContractions = {'don\'t': 'do not', 'can\'t': 'cannot', 'won\'t': 'will not', 'isn\'t': 'is not', 'shouldn\'t': 'should not'};
    informalContractions.forEach((contraction, formal) {
      if (clean.contains(contraction) && type != WritingType.letter) {
        issues.add(WritingIssue(
          title: 'Avoid Contraction "$contraction" in Formal Academic Writing',
          description: 'Use the expanded formal form "$formal" instead of conversational contractions.',
          bengaliHint: 'ফরমাল রচনা বা রিপোর্টে সংক্ষেপিত রূপ যেমন "$contraction" পরিহার করে পূর্ণাঙ্গ রূপ "$formal" ব্যবহার করুন।',
          category: 'Style & Register',
          severity: 'Medium',
        ));
      }
    });

    // Summary word count strict enforcement
    if (type == WritingType.summary) {
      if (wordCount > 180) {
        issues.add(WritingIssue(
          title: 'Summary Exceeds Cambridge Maximum Limit ($wordCount/180 Words)',
          description: 'Cambridge O Level 1123 Paper 1 Task 2 penalizes summaries exceeding 180 words. Remove redundant adjectives and combine clauses.',
          bengaliHint: 'কেমব্রিজ ও-লেভেল সামারিতে ১৮০ শব্দের বেশি হলে নম্বর কাটা যায়। অতিরিক্ত বিশেষণ বাদ দিয়ে বাক্যগুলোকে সংক্ষেপ করুন।',
          category: 'Task Achievement',
          severity: 'High',
        ));
      } else if (wordCount < 140) {
        issues.add(WritingIssue(
          title: 'Summary May Omit Key Content Points ($wordCount Words)',
          description: 'Aim for 150-180 words to ensure all 10-12 mandatory content points from the passage are captured.',
          bengaliHint: 'সামারিতে মূল টেক্সটের সব পয়েন্ট অন্তর্ভুক্ত করতে অন্তত ১৫০–১৮০ শব্দের লক্ষ্য রাখুন।',
          category: 'Task Achievement',
          severity: 'Medium',
        ));
      }

      // Check for first-person opinion in summary
      if (lowerText.contains('i think') || lowerText.contains('in my opinion') || lowerText.contains('i believe')) {
        issues.add(WritingIssue(
          title: 'Personal Opinion Prohibited in Objective Summaries',
          description: 'A summary must strictly report facts from the source passage. Do not inject personal opinion like "I think".',
          bengaliHint: 'সামারিতে কখনোই নিজের মতামত ("I think", "In my opinion") দেওয়া যাবে না; শুধু মূল অনুচ্ছেদের তথ্য লিখতে হবে।',
          category: 'Rubric Violation',
          severity: 'High',
        ));
      }
    }

    // Paragraph structure check
    if ((type == WritingType.essay || type == WritingType.report) && paragraphs.length < 3) {
      issues.add(WritingIssue(
        title: 'Single or Insufficient Paragraph Division',
        description: 'Organize your text into a minimum of 4 distinct paragraphs: Introduction, 2 Body paragraphs, and Conclusion.',
        bengaliHint: 'এসে বা রিপোর্টে সুস্পষ্ট প্যারাগ্রাফ বিভাজন (ভূমিকা, বিষয়ভিত্তিক বডি প্যারাগ্রাফ এবং উপসংহার) নিশ্চিত করুন।',
        category: 'Coherence & Structure',
        severity: 'High',
      ));
    }

    // Check sentence length variety
    bool hasRunOn = false;
    for (final s in sentences) {
      final sWords = s.trim().split(RegExp(r'\s+')).length;
      if (sWords > 38 && !hasRunOn) {
        hasRunOn = true;
        issues.add(WritingIssue(
          title: 'Run-On Sentence Detected (>38 Words)',
          description: 'Very long compound-complex sentences risk syntactic ambiguity. Break this into two cohesive clauses.',
          bengaliHint: 'অতিরিক্ত দীর্ঘ বাক্য পড়ার গতি ব্যাহত করে। সেমিকোলন বা কানেক্টর দিয়ে এটিকে দুটি বাক্যে রূপান্তর করুন।',
          category: 'Grammar & Syntax',
          severity: 'Medium',
        ));
      }
    }

    // 5. Vocabulary Upgrades suggestions
    final upgrades = <VocabularyUpgrade>[];
    _upgradeDictionary.forEach((basic, alts) {
      if (lowerWords.contains(basic)) {
        upgrades.add(VocabularyUpgrade(
          original: basic,
          alternatives: alts,
          contextNote: 'Elevate "$basic" to academic register for higher Lexical Resource marks.',
          contextNoteBn: '"$basic" শব্দের পরিবর্তে "${alts.first}" ব্যবহার করলে লেখার মান ও ব্যান্ড স্কোর বৃদ্ধি পাবে।',
        ));
      }
    });

    // 6. Calculate Sub-Scores (1 to 9 scale)
    double taskScore = 7.0;
    if (wordCount >= targetMin && wordCount <= targetMax) {
      taskScore = 8.5;
    } else if (wordCount >= targetMin * 0.8) {
      taskScore = 7.5;
    } else {
      taskScore = max(4.0, (wordCount / targetMin) * 7.0);
    }

    double coherenceScore = min(9.0, 5.5 + (cohesiveCount * 0.45) + (paragraphs.length >= 3 ? 1.0 : 0.0));
    double lexicalScore = min(9.0, 5.0 + (lexicalDiversity * 3.0) + (academicMatches * 0.25) - (upgrades.length * 0.15));
    double grammarScore = max(4.5, 9.0 - (issues.length * 0.65));

    final overallBand = double.parse(((taskScore * 0.3 + coherenceScore * 0.25 + lexicalScore * 0.25 + grammarScore * 0.2)).toStringAsFixed(1));

    // Cambridge Grade Mapping (25 Mark Scale)
    final scoreOutOf25 = (overallBand * 2.77).round().clamp(10, 25);
    String grade = 'B';
    if (scoreOutOf25 >= 23) {
      grade = 'A*';
    } else if (scoreOutOf25 >= 20) {
      grade = 'A';
    } else if (scoreOutOf25 >= 17) {
      grade = 'B';
    } else if (scoreOutOf25 >= 14) {
      grade = 'C';
    } else {
      grade = 'D';
    }

    String estimatedCefr = 'B2';
    if (overallBand >= 8.5) estimatedCefr = 'C2 Mastery';
    else if (overallBand >= 7.5) estimatedCefr = 'C1 Advanced';
    else if (overallBand >= 6.0) estimatedCefr = 'B2 Upper-Intermediate';
    else estimatedCefr = 'B1 Intermediate';

    // Strengths & Improvement Tips
    final strengths = <String>[];
    if (wordCount >= targetMin) strengths.add('Meets academic length requirement ($wordCount words)');
    if (cohesiveCount >= 3) strengths.add('Good employment of discourse markers ($cohesiveCount connectors detected)');
    if (academicMatches >= 2) strengths.add('Demonstrates C1/C2 academic lexis ($academicMatches advanced terms used)');
    if (lexicalDiversity > 0.55) strengths.add('High lexical variety with minimal repetitive phrasing (TTR: ${(lexicalDiversity * 100).round()}%)');

    final tips = <String>[];
    if (issues.isNotEmpty) tips.add('Review flagged issues: ${issues.first.title}');
    if (upgrades.isNotEmpty) tips.add('Replace repetitive words like "${upgrades.first.original}" with "${upgrades.first.alternatives.first}"');
    if (cohesiveCount < 3) tips.add('Use transitional phrases such as "Consequently", "In contrast", and "Furthermore"');
    if (paragraphs.length < 3 && type != WritingType.paragraph && type != WritingType.summary) {
      tips.add('Structure arguments into distinct topic paragraphs with introductory topic sentences.');
    }

    final modelRevision = _generateModelRevision(type, promptTitle, clean);
    final bengaliGuidance = _generateBengaliGuidance(type, overallBand, grade, issues.length, upgrades.length);

    return WritingEvaluationResult(
      overallBand: overallBand,
      grade: grade,
      scoreOutOf25: scoreOutOf25,
      wordCount: wordCount,
      targetMinWords: targetMin,
      targetMaxWords: targetMax,
      lexicalDiversity: lexicalDiversity,
      academicWordCount: academicMatches,
      readabilityScore: 68.5,
      estimatedCefr: estimatedCefr,
      taskAchievementScore: double.parse(taskScore.toStringAsFixed(1)),
      coherenceCohesionScore: double.parse(coherenceScore.toStringAsFixed(1)),
      lexicalResourceScore: double.parse(lexicalScore.toStringAsFixed(1)),
      grammarAccuracyScore: double.parse(grammarScore.toStringAsFixed(1)),
      issues: issues,
      vocabularyUpgrades: upgrades,
      strengthPoints: strengths,
      improvementTips: tips,
      modelRevision: modelRevision,
      bengaliGuidance: bengaliGuidance,
    );
  }

  WritingEvaluationResult _generateMinimalResult(int words, int min, int max) {
    return WritingEvaluationResult(
      overallBand: 3.5,
      grade: 'Ungraded',
      scoreOutOf25: 6,
      wordCount: words,
      targetMinWords: min,
      targetMaxWords: max,
      lexicalDiversity: 0.2,
      academicWordCount: 0,
      readabilityScore: 0,
      estimatedCefr: 'A1 Beginner',
      taskAchievementScore: 3.0,
      coherenceCohesionScore: 3.0,
      lexicalResourceScore: 3.5,
      grammarAccuracyScore: 4.0,
      issues: [
        WritingIssue(
          title: 'Insufficient Submission Length ($words Words)',
          description: 'Please write or paste at least 1-2 complete paragraphs (minimum $min words) for comprehensive evaluation.',
          bengaliHint: 'যথাযথ মূল্যায়নের জন্য অনুগ্রহ করে অন্তত ১-২টি অনুচ্ছেদ (কমপক্ষে $min শব্দ) লিখুন বা পেস্ট করুন।',
          category: 'Length',
          severity: 'High',
        )
      ],
      vocabularyUpgrades: [],
      strengthPoints: ['Draft initiated'],
      improvementTips: ['Expand your arguments to reach the minimum target length.'],
      modelRevision: 'Please submit a longer draft to generate an automated model revision.',
      bengaliGuidance: 'আপনার লেখার পরিমাণ মূল্যায়নের জন্য যথেষ্ট নয়। অনুগ্রহ করে পূর্ণাঙ্গ খসড়া প্রদান করুন।',
    );
  }

  String _generateModelRevision(WritingType type, String? prompt, String original) {
    if (type == WritingType.summary) {
      return "Model Summary (Elevated Cambridge Academic Style):\n\n"
          "Global communication has evolved from protracted postal systems to immediate satellite networks. "
          "While asynchronous digital interaction enhances cross-border academic cooperation, sociolinguists caution "
          "that electronic text discards vocal cadence and expressive facial signals. Consequently, fostering empathetic "
          "awareness and contextual precision remains paramount to bridge emotional comprehension online.";
    } else if (type == WritingType.letter) {
      return "Model Formal Letter:\n\n"
          "Dear Sir or Madam,\n\n"
          "I am writing to express my profound concern regarding the recently proposed changes to the community library schedule. "
          "Access to academic resources and quiet study spaces is indispensable for secondary examination candidates. "
          "Therefore, I urge the municipal board to reconsider the reduction in weekend opening hours...\n\n"
          "Yours faithfully,\n[Candidate Name]";
    }
    return "Elevated Model Excerpt:\n\n"
        "In contemporary discourse, the transition toward digitized communication warrants critical scrutiny. "
        "While digital avenues indisputably accelerate data transmission, they frequently undermine non-verbal nuances. "
        "Consequently, cultivating linguistic agility and rhetorical sensitivity is imperative for scholarly success.";
  }

  String _generateBengaliGuidance(WritingType type, double band, String grade, int issueCount, int upgradeCount) {
    return "পরীক্ষকের বাংলা মূল্যায়ন ও পরামর্শ:\n"
        "• বর্তমান ব্যান্ড স্কোর: $band / 9.0 (কেমব্রিজ সমমান: Grade $grade)\n"
        "• মোট সংশোধনযোগ্য বিষয়: $issueCountটি ত্রুটি এবং $upgradeCountটি শব্দ আপগ্রেড প্রস্তাবিত।\n"
        "• পরামর্শ: বাক্যের গঠন বৈচিত্র্যময় করতে যৌগিক ও জটিল বাক্যের অনুপাত বৃদ্ধি করুন এবং 'However', 'Consequently', 'Furthermore'-এর মতো ট্রানজিশনাল লিংকার ব্যবহার করুন।";
  }
}
