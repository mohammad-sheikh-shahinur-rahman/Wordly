enum GameType {
  wordSearch,
  crossword,
  wordScramble,
  sentenceBuilder,
  memoryMatch,
  spellingBee,
  grammarQuest,
  guessWord,
  quizBattle,
  idiomDetective,
  missingLetters,
  synonymHunter,
  antonymChallenge,
  oddOneOut,
  pictureVocab,
  listeningDetective,
  pronunciationChallenge,
  verbTenseRace,
  phrasalVerbQuest,
  readingMystery,
}

class GameQuestion {
  final String id;
  final String prompt;
  final String? promptBn;
  final List<String> options;
  final List<String>? optionsBn;
  final int correctIndex;
  final String hintEn;
  final String hintBn;
  final String explanationEn;
  final String explanationBn;
  final String category;
  final String level;
  final int xpReward;

  GameQuestion({
    required this.id,
    required this.prompt,
    this.promptBn,
    required this.options,
    this.optionsBn,
    required this.correctIndex,
    required this.hintEn,
    required this.hintBn,
    required this.explanationEn,
    required this.explanationBn,
    required this.category,
    required this.level,
    this.xpReward = 15,
  });

  factory GameQuestion.fromJson(Map<String, dynamic> json) {
    return GameQuestion(
      id: json['id'] ?? 'gq_1',
      prompt: json['prompt'] ?? '',
      promptBn: json['promptBn'],
      options: (json['options'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      optionsBn: (json['optionsBn'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      correctIndex: (json['correctIndex'] as int?) ?? 0,
      hintEn: json['hintEn'] ?? 'Read carefully and check grammar rules.',
      hintBn: json['hintBn'] ?? 'মনোযোগ দিয়ে পড়ে সঠিক ব্যাকরণ নিয়মটি অনুসরণ করুন।',
      explanationEn: json['explanationEn'] ?? 'Correct answer verified.',
      explanationBn: json['explanationBn'] ?? 'সঠিক উত্তর সফলভাবে যাচাই করা হয়েছে।',
      category: json['category'] ?? 'General English',
      level: json['level'] ?? 'B1',
      xpReward: (json['xpReward'] as int?) ?? 15,
    );
  }
}

class GameSessionState {
  int score;
  int xpEarned;
  int coinsEarned;
  int streak;
  int hintsRemaining;
  int secondsRemaining;
  List<String> incorrectWords;

  GameSessionState({
    this.score = 0,
    this.xpEarned = 0,
    this.coinsEarned = 0,
    this.streak = 0,
    this.hintsRemaining = 3,
    this.secondsRemaining = 60,
    List<String>? incorrectWords,
  }) : incorrectWords = incorrectWords ?? [];
}
