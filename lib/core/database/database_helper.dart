import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/book_models.dart';
import '../models/mock_test_models.dart';
import '../utilities/adaptive_learning_engine.dart';
import '../utilities/spaced_repetition_engine.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<void> saveDownloadedBook(DownloadedBookModel book) async {
    final db = await database;
    await db.insert(
      'downloaded_books',
      book.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<DownloadedBookModel>> getDownloadedBooks() async {
    final db = await database;
    final rows = await db.query(
      'downloaded_books',
      where: 'pdfUrl IS NOT NULL AND pdfUrl != ?',
      whereArgs: [''],
      orderBy: 'downloadedAt DESC',
    );
    return rows.map(DownloadedBookModel.fromMap).toList();
  }

  Future<DownloadedBookModel?> getDownloadedBook(int bookId) async {
    final db = await database;
    final rows = await db.query(
      'downloaded_books',
      where: 'gutendexBookId = ?',
      whereArgs: [bookId],
      limit: 1,
    );
    return rows.isEmpty ? null : DownloadedBookModel.fromMap(rows.first);
  }

  Future<void> updateBookReadingProgress(
    int bookId, {
    required int position,
    bool? finished,
  }) async {
    final db = await database;
    final values = <String, Object?>{'lastReadPosition': position};
    if (finished != null) values['isFinished'] = finished ? 1 : 0;
    await db.update(
      'downloaded_books',
      values,
      where: 'gutendexBookId = ?',
      whereArgs: [bookId],
    );
  }

  Future<void> setBookmarked(int bookId, bool bookmarked) async {
    final db = await database;
    await db.update(
      'downloaded_books',
      {'isBookmarked': bookmarked ? 1 : 0},
      where: 'gutendexBookId = ?',
      whereArgs: [bookId],
    );
  }

  Future<bool> isBookmarked(int bookId) async {
    final db = await database;
    final rows = await db.query(
      'downloaded_books',
      columns: ['isBookmarked'],
      where: 'gutendexBookId = ?',
      whereArgs: [bookId],
      limit: 1,
    );
    return rows.isNotEmpty && (rows.first['isBookmarked'] as int? ?? 0) == 1;
  }

  Future<void> deleteDownloadedBook(int bookId) async {
    final db = await database;
    await db.delete(
      'downloaded_books',
      where: 'gutendexBookId = ?',
      whereArgs: [bookId],
    );
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('wordly_learning.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 9,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE vocabulary (
        id TEXT PRIMARY KEY,
        word TEXT NOT NULL,
        ipa TEXT,
        partOfSpeech TEXT,
        definition TEXT NOT NULL,
        meaningBn TEXT,
        definitionBn TEXT,
        example TEXT,
        exampleBn TEXT,
        synonyms TEXT,
        antonyms TEXT,
        level TEXT,
        academicTrack TEXT,
        category TEXT,
        terminologyNoteBn TEXT,
        isFavorite INTEGER DEFAULT 0,
        repetitions INTEGER DEFAULT 0,
        easeFactor REAL DEFAULT 2.5,
        intervalDays INTEGER DEFAULT 0,
        nextReviewDate TEXT,
        lastReviewedAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE grammar_progress (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        titleBn TEXT,
        category TEXT,
        level TEXT,
        isCompleted INTEGER DEFAULT 0,
        score INTEGER DEFAULT 0,
        lastAccessedAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE syllabus_checklist (
        itemId TEXT PRIMARY KEY,
        boardId TEXT,
        syllabusCode TEXT,
        isChecked INTEGER DEFAULT 0,
        updatedAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE quiz_results (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        quizTitle TEXT NOT NULL,
        category TEXT DEFAULT 'General',
        score INTEGER NOT NULL,
        totalQuestions INTEGER NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE user_streaks (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        currentStreak INTEGER DEFAULT 1,
        bestStreak INTEGER DEFAULT 1,
        lastActiveDate TEXT,
        wordsLearnedCount INTEGER DEFAULT 0,
        xpPoints INTEGER DEFAULT 120,
        selectedLevel TEXT DEFAULT 'Intermediate (B1)',
        selectedAcademicTrack TEXT DEFAULT 'O Level (1123)',
        selectedBoard TEXT DEFAULT 'Cambridge International',
        selectedSession TEXT DEFAULT 'May/June 2026',
        dailyGoalMinutes INTEGER DEFAULT 20
      )
    ''');

    await db.insert('user_streaks', {
      'id': 1,
      'currentStreak': 1,
      'bestStreak': 1,
      'lastActiveDate': DateTime.now().toIso8601String(),
      'wordsLearnedCount': 0,
      'xpPoints': 120,
      'selectedLevel': 'Intermediate (B1)',
      'selectedAcademicTrack': 'O Level (1123)',
      'selectedBoard': 'Cambridge International',
      'selectedSession': 'May/June 2026',
      'dailyGoalMinutes': 20,
    });

    await db.execute('''
      CREATE TABLE IF NOT EXISTS game_progress (
        gameId TEXT PRIMARY KEY,
        highScore INTEGER DEFAULT 0,
        totalPlayed INTEGER DEFAULT 0,
        xpEarned INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS downloaded_books (
        gutendexBookId INTEGER PRIMARY KEY,
        title TEXT NOT NULL,
        authors TEXT,
        coverUrl TEXT,
        localFilePath TEXT NOT NULL,
        pdfUrl TEXT NOT NULL,
        subjects TEXT,
        language TEXT,
        sourceUrl TEXT,
        licenseText TEXT,
        downloadStatus TEXT NOT NULL,
        downloadProgress REAL DEFAULT 1,
        downloadedAt TEXT NOT NULL,
        lastReadPosition INTEGER DEFAULT 0,
        isFinished INTEGER DEFAULT 0,
        isBookmarked INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ielts_downloaded_pdfs (
        bookId TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        localPath TEXT NOT NULL,
        lastPage INTEGER DEFAULT 1,
        downloadedAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS game_revision_words (
        word TEXT PRIMARY KEY,
        failedCount INTEGER DEFAULT 1,
        lastFailedDate TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS mock_tests (
        id TEXT PRIMARY KEY,
        boardId TEXT,
        category TEXT,
        subCategory TEXT,
        titleEn TEXT NOT NULL,
        titleBn TEXT NOT NULL,
        descriptionEn TEXT,
        descriptionBn TEXT,
        examType TEXT DEFAULT 'fullLength',
        durationMinutes INTEGER DEFAULT 30,
        totalMarks INTEGER DEFAULT 25,
        passMarks INTEGER DEFAULT 15,
        negativeMarkingFactor REAL DEFAULT 0.0,
        questionCount INTEGER DEFAULT 0,
        status TEXT DEFAULT 'published',
        version TEXT DEFAULT '1.0',
        tags TEXT,
        isDownloaded INTEGER DEFAULT 1
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS mock_questions (
        id TEXT PRIMARY KEY,
        testId TEXT,
        sectionId TEXT,
        sectionTitleEn TEXT,
        sectionTitleBn TEXT,
        questionIndex INTEGER,
        questionType TEXT,
        promptEn TEXT NOT NULL,
        promptBn TEXT NOT NULL,
        contextPassageEn TEXT,
        contextPassageBn TEXT,
        audioScript TEXT,
        options TEXT,
        correctAnswer TEXT,
        explanationEn TEXT,
        explanationBn TEXT,
        marks INTEGER DEFAULT 1,
        negativeMarks REAL DEFAULT 0.0,
        topic TEXT,
        difficulty TEXT DEFAULT 'intermediate',
        rubricCriteria TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS mock_test_attempts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        testId TEXT,
        testTitle TEXT,
        boardId TEXT,
        category TEXT,
        startedAt TEXT,
        completedAt TEXT,
        durationSeconds INTEGER,
        totalMarks INTEGER,
        obtainedMarks REAL,
        percentage REAL,
        gradeOrBand TEXT,
        correctCount INTEGER,
        incorrectCount INTEGER,
        unattemptedCount INTEGER,
        sectionBreakdownJson TEXT,
        topicBreakdownJson TEXT,
        weakTopicsJson TEXT,
        answersRecordJson TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS mock_question_bookmarks (
        questionId TEXT PRIMARY KEY,
        testId TEXT,
        bookmarkedAt TEXT,
        note TEXT
      )
    ''');

    await _seedInitialData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute('ALTER TABLE vocabulary ADD COLUMN meaningBn TEXT');
        await db.execute('ALTER TABLE vocabulary ADD COLUMN definitionBn TEXT');
        await db.execute('ALTER TABLE vocabulary ADD COLUMN exampleBn TEXT');
        await db.execute(
          'ALTER TABLE grammar_progress ADD COLUMN titleBn TEXT',
        );
      } catch (_) {}
    }
    if (oldVersion < 4) {
      try {
        await db.execute(
          'ALTER TABLE vocabulary ADD COLUMN academicTrack TEXT',
        );
        await db.execute(
          'ALTER TABLE vocabulary ADD COLUMN terminologyNoteBn TEXT',
        );
      } catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE quiz_results ADD COLUMN category TEXT DEFAULT "General"',
        );
      } catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE user_streaks ADD COLUMN xpPoints INTEGER DEFAULT 120',
        );
        await db.execute(
          'ALTER TABLE user_streaks ADD COLUMN selectedLevel TEXT DEFAULT "Intermediate (B1)"',
        );
        await db.execute(
          'ALTER TABLE user_streaks ADD COLUMN selectedAcademicTrack TEXT DEFAULT "O Level (1123)"',
        );
        await db.execute(
          'ALTER TABLE user_streaks ADD COLUMN selectedBoard TEXT DEFAULT "Cambridge International"',
        );
        await db.execute(
          'ALTER TABLE user_streaks ADD COLUMN selectedSession TEXT DEFAULT "May/June 2026"',
        );
      } catch (_) {}
      await db.execute('''
        CREATE TABLE IF NOT EXISTS syllabus_checklist (
          itemId TEXT PRIMARY KEY,
          boardId TEXT,
          syllabusCode TEXT,
          isChecked INTEGER DEFAULT 0,
          updatedAt TEXT
        )
      ''');
    }
    if (oldVersion < 5) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS game_progress (
          gameId TEXT PRIMARY KEY,
          highScore INTEGER DEFAULT 0,
          totalPlayed INTEGER DEFAULT 0,
          xpEarned INTEGER DEFAULT 0
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS game_revision_words (
          word TEXT PRIMARY KEY,
          failedCount INTEGER DEFAULT 1,
          lastFailedDate TEXT
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS mock_tests (
          id TEXT PRIMARY KEY,
          boardId TEXT,
          category TEXT,
          subCategory TEXT,
          titleEn TEXT NOT NULL,
          titleBn TEXT NOT NULL,
          descriptionEn TEXT,
          descriptionBn TEXT,
          examType TEXT DEFAULT 'fullLength',
          durationMinutes INTEGER DEFAULT 30,
          totalMarks INTEGER DEFAULT 25,
          passMarks INTEGER DEFAULT 15,
          negativeMarkingFactor REAL DEFAULT 0.0,
          questionCount INTEGER DEFAULT 0,
          status TEXT DEFAULT 'published',
          version TEXT DEFAULT '1.0',
          tags TEXT,
          isDownloaded INTEGER DEFAULT 1
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS mock_questions (
          id TEXT PRIMARY KEY,
          testId TEXT,
          sectionId TEXT,
          sectionTitleEn TEXT,
          sectionTitleBn TEXT,
          questionIndex INTEGER,
          questionType TEXT,
          promptEn TEXT NOT NULL,
          promptBn TEXT NOT NULL,
          contextPassageEn TEXT,
          contextPassageBn TEXT,
          audioScript TEXT,
          options TEXT,
          correctAnswer TEXT,
          explanationEn TEXT,
          explanationBn TEXT,
          marks INTEGER DEFAULT 1,
          negativeMarks REAL DEFAULT 0.0,
          topic TEXT,
          difficulty TEXT DEFAULT 'intermediate',
          rubricCriteria TEXT
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS mock_test_attempts (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          testId TEXT,
          testTitle TEXT,
          boardId TEXT,
          category TEXT,
          startedAt TEXT,
          completedAt TEXT,
          durationSeconds INTEGER,
          totalMarks INTEGER,
          obtainedMarks REAL,
          percentage REAL,
          gradeOrBand TEXT,
          correctCount INTEGER,
          incorrectCount INTEGER,
          unattemptedCount INTEGER,
          sectionBreakdownJson TEXT,
          topicBreakdownJson TEXT,
          weakTopicsJson TEXT,
          answersRecordJson TEXT
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS mock_question_bookmarks (
          questionId TEXT PRIMARY KEY,
          testId TEXT,
          bookmarkedAt TEXT,
          note TEXT
        )
      ''');
    }
    if (oldVersion < 6) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS downloaded_books (
          gutendexBookId INTEGER PRIMARY KEY,
          title TEXT NOT NULL,
          authors TEXT,
          coverUrl TEXT,
          localFilePath TEXT NOT NULL,
          pdfUrl TEXT NOT NULL,
          subjects TEXT,
          language TEXT,
          sourceUrl TEXT,
          licenseText TEXT,
          downloadStatus TEXT NOT NULL,
          downloadProgress REAL DEFAULT 1,
          downloadedAt TEXT NOT NULL,
          lastReadPosition INTEGER DEFAULT 0,
          isFinished INTEGER DEFAULT 0,
          isBookmarked INTEGER DEFAULT 0
        )
      ''');
    }
    if (oldVersion < 7) {
      try {
        await db.execute(
          "ALTER TABLE downloaded_books ADD COLUMN pdfUrl TEXT DEFAULT ''",
        );
        await db.execute(
          'ALTER TABLE downloaded_books ADD COLUMN subjects TEXT',
        );
        await db.execute(
          'ALTER TABLE downloaded_books ADD COLUMN language TEXT',
        );
        await db.execute(
          'ALTER TABLE downloaded_books ADD COLUMN sourceUrl TEXT',
        );
        await db.execute(
          'ALTER TABLE downloaded_books ADD COLUMN licenseText TEXT',
        );
      } catch (_) {}
      await db.delete(
        'downloaded_books',
        where: 'pdfUrl IS NULL OR pdfUrl = ?',
        whereArgs: [''],
      );
    }
    if (oldVersion < 8) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS ielts_downloaded_pdfs (
          bookId TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          localPath TEXT NOT NULL,
          lastPage INTEGER DEFAULT 1,
          downloadedAt TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 9) {
      // v9: remove duplicate vocabulary word rows (same word seeded twice by
      // earlier content batches). Keeps the first-inserted copy of each word
      // so no word disappears from the list.
      try {
        await db.execute(
          'DELETE FROM vocabulary WHERE rowid NOT IN ('
          'SELECT MIN(rowid) FROM vocabulary GROUP BY LOWER(TRIM(word)))',
        );
      } catch (_) {}
    }
  }

  Future<void> _seedInitialData(Database db) async {
    try {
      final vocabString = await rootBundle.loadString(
        'assets/content/vocabulary/words.json',
      );
      final List<dynamic> vocabList = jsonDecode(vocabString);
      final batch = db.batch();

      for (var item in vocabList) {
        batch.insert('vocabulary', {
          'id': item['id'],
          'word': item['word'],
          'ipa': item['ipa'],
          'partOfSpeech': item['partOfSpeech'],
          'definition': item['definition'],
          'meaningBn': item['meaningBn'],
          'definitionBn': item['definitionBn'],
          'example': item['example'],
          'exampleBn': item['exampleBn'],
          'synonyms': jsonEncode(item['synonyms'] ?? []),
          'antonyms': jsonEncode(item['antonyms'] ?? []),
          'level': item['level'],
          'academicTrack': item['academicTrack'] ?? 'Academic English',
          'category': item['category'],
          'terminologyNoteBn': item['terminologyNoteBn'] ?? '',
          'isFavorite': 0,
          'repetitions': 0,
          'easeFactor': 2.5,
          'intervalDays': 0,
          'nextReviewDate': DateTime.now().toIso8601String(),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      final grammarString = await rootBundle.loadString(
        'assets/content/grammar/lessons.json',
      );
      final List<dynamic> grammarList = jsonDecode(grammarString);

      for (var item in grammarList) {
        batch.insert('grammar_progress', {
          'id': item['id'],
          'title': item['title'],
          'titleBn': item['titleBn'],
          'category': item['category'],
          'level': item['level'],
          'isCompleted': 0,
          'score': 0,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }

      await batch.commit(noResult: true);
    } catch (_) {}
  }

  // --- JSON Asset Loaders ---
  Future<Map<String, dynamic>> loadAcademicPathways() async {
    final raw = await rootBundle.loadString(
      'assets/content/curricula/academic_pathways.json',
    );
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<List<dynamic>> loadExamPrep() async {
    final raw = await rootBundle.loadString(
      'assets/content/exams/exam_prep.json',
    );
    return jsonDecode(raw) as List<dynamic>;
  }

  Future<List<dynamic>> loadFullGrammarLessons() async {
    final raw = await rootBundle.loadString(
      'assets/content/grammar/lessons.json',
    );
    final List<dynamic> lessons = jsonDecode(raw);
    final progressRows = await getGrammarProgress();
    final Map<String, Map<String, dynamic>> progressMap = {
      for (var r in progressRows) r['id'].toString(): r,
    };
    return lessons.map((lesson) {
      final map = Map<String, dynamic>.from(lesson as Map);
      final prog = progressMap[map['id']];
      map['isCompleted'] = prog != null ? (prog['isCompleted'] ?? 0) : 0;
      map['score'] = prog != null ? (prog['score'] ?? 0) : 0;
      return map;
    }).toList();
  }

  Future<List<dynamic>> loadDialogues() async {
    final raw = await rootBundle.loadString(
      'assets/content/listening/dialogues.json',
    );
    return jsonDecode(raw) as List<dynamic>;
  }

  Future<List<dynamic>> loadPassages() async {
    final raw = await rootBundle.loadString(
      'assets/content/reading/passages.json',
    );
    return jsonDecode(raw) as List<dynamic>;
  }

  Future<Map<String, dynamic>> loadWritingData() async {
    final raw = await rootBundle.loadString(
      'assets/content/writing/writing_sentence_builder.json',
    );
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<List<dynamic>> loadQuizzes() async {
    final raw = await rootBundle.loadString(
      'assets/content/quizzes/questions.json',
    );
    return jsonDecode(raw) as List<dynamic>;
  }

  // --- Vocabulary API ---
  Future<void> syncVocabularyWordsIfUpdated() async {
    try {
      final db = await database;
      final raw = await rootBundle.loadString(
        'assets/content/vocabulary/words.json',
      );
      final List<dynamic> vocabList = jsonDecode(raw);
      final count =
          Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM vocabulary'),
          ) ??
          0;

      if (count < vocabList.length) {
        final batch = db.batch();
        for (var item in vocabList) {
          batch.insert('vocabulary', {
            'id': item['id'],
            'word': item['word'],
            'ipa': item['ipa'],
            'partOfSpeech': item['partOfSpeech'],
            'definition': item['definition'],
            'meaningBn': item['meaningBn'],
            'definitionBn': item['definitionBn'],
            'example': item['example'],
            'exampleBn': item['exampleBn'],
            'synonyms': jsonEncode(item['synonyms'] ?? []),
            'antonyms': jsonEncode(item['antonyms'] ?? []),
            'level': item['level'],
            'academicTrack': item['academicTrack'] ?? 'Academic English',
            'category': item['category'],
            'terminologyNoteBn': item['terminologyNoteBn'] ?? '',
            'isFavorite': 0,
            'repetitions': 0,
            'easeFactor': 2.5,
            'intervalDays': 0,
            'nextReviewDate': DateTime.now().toIso8601String(),
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
        await batch.commit(noResult: true);
      }
    } catch (_) {}
  }

  Future<List<Map<String, dynamic>>> getVocabularyWords({
    String? category,
    String? level,
    bool favoritesOnly = false,
  }) async {
    try {
      await syncVocabularyWordsIfUpdated();
      final db = await database;
      List<String> clauses = [];
      List<dynamic> args = [];

      if (category != null && category != 'All') {
        clauses.add('category = ?');
        args.add(category);
      }
      if (level != null && level != 'All') {
        clauses.add('level = ?');
        args.add(level);
      }
      if (favoritesOnly) {
        clauses.add('isFavorite = 1');
      }

      return await db.query(
        'vocabulary',
        where: clauses.isEmpty ? null : clauses.join(' AND '),
        whereArgs: args.isEmpty ? null : args,
        orderBy: 'word ASC',
      );
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> searchWords(String query) async {
    try {
      final db = await database;
      return await db.query(
        'vocabulary',
        where: 'word LIKE ? OR meaningBn LIKE ?',
        whereArgs: ['%$query%', '%$query%'],
        limit: 20,
      );
    } catch (_) {
      return [];
    }
  }

  Future<void> toggleFavorite(String word, bool isFav) async {
    try {
      final db = await database;
      await db.update(
        'vocabulary',
        {'isFavorite': isFav ? 1 : 0},
        where: 'word = ?',
        whereArgs: [word],
      );
    } catch (_) {}
  }

  Future<void> toggleWordFavorite(String wordId, bool isFav) async {
    final db = await database;
    await db.update(
      'vocabulary',
      {'isFavorite': isFav ? 1 : 0},
      where: 'id = ?',
      whereArgs: [wordId],
    );
  }

  Future<void> saveExternalWord({
    required String word,
    String? definition,
    String? meaningBn,
    String? ipa,
  }) async {
    final db = await database;
    await db.insert('vocabulary', {
      'id': 'library_${word.toLowerCase()}',
      'word': word,
      'ipa': ipa ?? '',
      'partOfSpeech': 'word',
      'definition': definition ?? 'Saved from Digital Library',
      'meaningBn': meaningBn ?? '',
      'definitionBn': '',
      'example': '',
      'exampleBn': '',
      'synonyms': '[]',
      'antonyms': '[]',
      'level': 'Reader',
      'academicTrack': 'Digital Library',
      'category': 'Book Vocabulary',
      'terminologyNoteBn': '',
      'isFavorite': 1,
      'repetitions': 0,
      'easeFactor': 2.5,
      'intervalDays': 0,
      'nextReviewDate': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateWordSM2Progress(String wordId, int rating) async {
    final db = await database;
    final res = await db.query(
      'vocabulary',
      where: 'id = ?',
      whereArgs: [wordId],
    );
    if (res.isEmpty) return;

    final wordData = res.first;
    final currentReps = (wordData['repetitions'] as int?) ?? 0;
    final currentEf = (wordData['easeFactor'] as num?)?.toDouble() ?? 2.5;
    final currentInterval = (wordData['intervalDays'] as int?) ?? 0;

    final sm2 = SpacedRepetitionEngine.calculateNextReview(
      currentRepetitions: currentReps,
      currentEaseFactor: currentEf,
      currentIntervalDays: currentInterval,
      rating: rating,
    );

    await db.update(
      'vocabulary',
      {
        'repetitions': sm2.repetitions,
        'easeFactor': sm2.easeFactor,
        'intervalDays': sm2.intervalDays,
        'nextReviewDate': sm2.nextReviewDate.toIso8601String(),
        'lastReviewedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [wordId],
    );

    await db.rawUpdate(
      'UPDATE user_streaks SET wordsLearnedCount = wordsLearnedCount + 1, xpPoints = xpPoints + 15 WHERE id = 1',
    );
  }

  // --- Grammar Progress API ---
  Future<List<Map<String, dynamic>>> getGrammarProgress() async {
    final db = await database;
    return await db.query('grammar_progress');
  }

  Future<void> markGrammarLessonCompleted(String lessonId, int score) async {
    final db = await database;
    await db.update(
      'grammar_progress',
      {
        'isCompleted': 1,
        'score': score,
        'lastAccessedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [lessonId],
    );
    await addXp(25);
  }

  // --- Syllabus Checklist API ---
  Future<Map<String, bool>> getSyllabusChecklist() async {
    try {
      final db = await database;
      final rows = await db.query('syllabus_checklist');
      return {
        for (var r in rows)
          r['itemId'].toString(): (r['isChecked'] as int? ?? 0) == 1,
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> toggleSyllabusChecklistItem(String itemId, bool checked) async {
    try {
      final db = await database;
      await db.insert('syllabus_checklist', {
        'itemId': itemId,
        'isChecked': checked ? 1 : 0,
        'updatedAt': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      if (checked) {
        await addXp(10);
      }
    } catch (_) {}
  }

  // --- Quiz & Mock Exam Results API ---
  Future<void> saveQuizResult(
    String quizTitle,
    int score,
    int totalQuestions, {
    String category = 'General',
  }) async {
    final db = await database;
    await db.insert('quiz_results', {
      'quizTitle': quizTitle,
      'category': category,
      'score': score,
      'totalQuestions': totalQuestions,
      'date': DateTime.now().toIso8601String(),
    });
    await addXp(score * 10);
  }

  Future<List<Map<String, dynamic>>> getQuizResults() async {
    final db = await database;
    return await db.query('quiz_results', orderBy: 'id DESC', limit: 30);
  }

  // --- User Streaks, XP & Academic Preferences ---
  Future<void> addXp(int points) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE user_streaks SET xpPoints = xpPoints + ? WHERE id = 1',
      [points],
    );
  }

  Future<void> updateUserAcademicProfile({
    String? selectedLevel,
    String? selectedAcademicTrack,
    String? selectedBoard,
    String? selectedSession,
  }) async {
    final db = await database;
    final Map<String, dynamic> updates = {};
    if (selectedLevel != null) updates['selectedLevel'] = selectedLevel;
    if (selectedAcademicTrack != null)
      updates['selectedAcademicTrack'] = selectedAcademicTrack;
    if (selectedBoard != null) updates['selectedBoard'] = selectedBoard;
    if (selectedSession != null) updates['selectedSession'] = selectedSession;
    if (updates.isNotEmpty) {
      await db.update('user_streaks', updates, where: 'id = 1');
    }
  }

  Future<Map<String, dynamic>> getUserStreak() async {
    final db = await database;
    final res = await db.query('user_streaks', where: 'id = 1');
    if (res.isNotEmpty) return res.first;
    return {
      'currentStreak': 1,
      'bestStreak': 1,
      'wordsLearnedCount': 0,
      'xpPoints': 120,
      'selectedLevel': 'Intermediate (B1)',
      'selectedAcademicTrack': 'O Level (1123)',
      'selectedBoard': 'Cambridge International',
      'selectedSession': 'May/June 2026',
      'dailyGoalMinutes': 20,
    };
  }

  // --- Game Center API ---
  Future<Map<String, dynamic>> loadGamesContent() async {
    try {
      final String raw = await rootBundle.loadString(
        'assets/content/games/games_content.json',
      );
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (e) {
      return {};
    }
  }

  Future<void> saveGameProgress(String gameId, int score, int xpEarned) async {
    final db = await database;
    final res = await db.query(
      'game_progress',
      where: 'gameId = ?',
      whereArgs: [gameId],
    );
    if (res.isEmpty) {
      await db.insert('game_progress', {
        'gameId': gameId,
        'highScore': score,
        'totalPlayed': 1,
        'xpEarned': xpEarned,
      });
    } else {
      final currentHigh = (res.first['highScore'] as int?) ?? 0;
      final currentPlayed = (res.first['totalPlayed'] as int?) ?? 0;
      final currentXp = (res.first['xpEarned'] as int?) ?? 0;

      await db.update(
        'game_progress',
        {
          'highScore': score > currentHigh ? score : currentHigh,
          'totalPlayed': currentPlayed + 1,
          'xpEarned': currentXp + xpEarned,
        },
        where: 'gameId = ?',
        whereArgs: [gameId],
      );
    }
    await addXp(xpEarned);
  }

  Future<List<Map<String, dynamic>>> getGameProgressList() async {
    try {
      final db = await database;
      return await db.query('game_progress');
    } catch (_) {
      return [];
    }
  }

  Future<void> addGameRevisionWord(String word) async {
    final db = await database;
    final res = await db.query(
      'game_revision_words',
      where: 'word = ?',
      whereArgs: [word],
    );
    if (res.isEmpty) {
      await db.insert('game_revision_words', {
        'word': word,
        'failedCount': 1,
        'lastFailedDate': DateTime.now().toIso8601String(),
      });
    } else {
      await db.rawUpdate(
        'UPDATE game_revision_words SET failedCount = failedCount + 1, lastFailedDate = ? WHERE word = ?',
        [DateTime.now().toIso8601String(), word],
      );
    }
  }

  Future<List<Map<String, dynamic>>> getGameRevisionWords() async {
    final db = await database;
    return await db.query(
      'game_revision_words',
      orderBy: 'failedCount DESC',
      limit: 30,
    );
  }

  // --- Mock Test & Examination Engine API ---

  Future<void> seedMockTestsIfEmpty({bool forceReseed = false}) async {
    final db = await database;
    try {
      final raw = await rootBundle.loadString(
        'assets/content/mock_tests/mock_tests_manifest.json',
      );
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final testsList = (data['tests'] as List<dynamic>?) ?? [];
      // Count only static (manifest-seeded) tests; dynamic CBT tests (dyn_*) must not
      // prevent newer manifest packs from being imported on app updates.
      final staticCount =
          Sqflite.firstIntValue(
            await db.rawQuery(
              'SELECT COUNT(*) FROM mock_tests WHERE id NOT LIKE ?',
              ['dyn_%'],
            ),
          ) ??
          0;

      if (!forceReseed && staticCount >= testsList.length && staticCount > 0)
        return;

      final batch = db.batch();
      for (final t in testsList) {
        final tMap = t as Map<String, dynamic>;
        final meta = MockTestMetadata.fromMap(tMap);
        batch.insert(
          'mock_tests',
          meta.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        final questionsList = (tMap['questions'] as List<dynamic>?) ?? [];
        for (final q in questionsList) {
          final qMap = q as Map<String, dynamic>;
          final question = MockQuestion.fromMap(qMap);
          batch.insert(
            'mock_questions',
            question.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
      await batch.commit(noResult: true);
    } catch (_) {}
  }

  Future<MockTestMetadata> generateDynamicMockTest({
    required String category,
    required String titleEn,
    required String titleBn,
    required int questionCount,
    required int durationMinutes,
    double negativeMarkingFactor = 0.0,
    String difficulty = 'all',
  }) async {
    final db = await database;
    await seedMockTestsIfEmpty();

    List<Map<String, dynamic>> availableQuestions = [];
    if (category == 'all') {
      availableQuestions = await db.query('mock_questions');
    } else {
      availableQuestions = await db.rawQuery(
        '''
        SELECT q.* FROM mock_questions q
        JOIN mock_tests t ON q.testId = t.id
        WHERE t.category = ?
      ''',
        [category],
      );
    }

    if (availableQuestions.isEmpty) {
      availableQuestions = await db.query('mock_questions');
    }

    // Rule-based adaptive bias: reuse the stored adaptive difficulty so that
    // generated practice tests match the learner's current band. Falls back
    // to the full pool when the matching difficulty has too few questions.
    if (difficulty != 'all') {
      // Explicit difficulty (e.g. from the result screen next-step badge):
      // prefer the requested band, fall back to the full pool if too few.
      final matched = availableQuestions
          .where((q) => (q['difficulty']?.toString() ?? '') == difficulty)
          .toList();
      final need = questionCount > 0 ? questionCount : 5;
      if (matched.length >= need) {
        availableQuestions = matched;
      }
    }
    if (difficulty == 'all') {
      try {
        final adaptiveStore = await const AdaptiveSessionStore().load();
        final stored = (adaptiveStore['difficulty'] as String?) ?? 'beginner';
        if (stored != 'beginner') {
          final matched = availableQuestions
              .where((q) => (q['difficulty']?.toString() ?? '') == stored)
              .toList();
          final need = questionCount > 0 ? questionCount : 5;
          if (matched.length >= need) {
            availableQuestions = matched;
          }
        }
      } catch (_) {
        // Adaptive prefs unavailable — proceed with the full question pool.
      }
    }

    final shuffled = List<Map<String, dynamic>>.from(availableQuestions)
      ..shuffle();
    final selected = shuffled
        .take(questionCount > 0 ? questionCount : 5)
        .toList();

    final newTestId = 'dyn_${DateTime.now().millisecondsSinceEpoch}';
    final newTest = MockTestMetadata(
      id: newTestId,
      boardId: category == 'ielts'
          ? 'ielts_idp_bc'
          : (category == 'general_academic'
                ? 'univ_admission'
                : 'general_cefr'),
      category: category,
      subCategory: 'Dynamic Practice Test',
      titleEn: titleEn,
      titleBn: titleBn,
      descriptionEn:
          'Custom dynamic CBT mock test generated on-demand from Wordly Question Bank.',
      descriptionBn:
          'ওয়ার্ডলি প্রশ্নব্যাংক থেকে তাৎক্ষণিকভাবে তৈরি সীমাহীন অনুশীলন পরীক্ষা।',
      examType: negativeMarkingFactor > 0 ? 'timed' : 'fullLength',
      durationMinutes: durationMinutes,
      totalMarks: selected.length * 5,
      passMarks: (selected.length * 5 * 0.6).round(),
      negativeMarkingFactor: negativeMarkingFactor,
      questionCount: selected.length,
      status: 'published',
      version: '1.0',
      tags: ['Dynamic', 'Practice', category],
    );

    await db.insert(
      'mock_tests',
      newTest.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    final batch = db.batch();
    for (int i = 0; i < selected.length; i++) {
      final orig = selected[i];
      final optsRaw = orig['options'];
      List<String> options = [];
      if (optsRaw is String) {
        try {
          options = (jsonDecode(optsRaw) as List<dynamic>)
              .map((e) => e.toString())
              .toList();
        } catch (_) {}
      }

      final q = MockQuestion(
        id: '${newTestId}_q${i + 1}',
        testId: newTestId,
        sectionId: 'sec_1',
        sectionTitleEn: 'Dynamic Assessment Section',
        sectionTitleBn: 'ডায়নামিক মূল্যায়ন সেকশন',
        questionIndex: i + 1,
        questionType: questionTypeFromString(
          orig['questionType']?.toString() ?? 'singleChoice',
        ),
        contextPassageEn: orig['contextPassageEn']?.toString(),
        contextPassageBn: orig['contextPassageBn']?.toString(),
        promptEn: orig['promptEn']?.toString() ?? '',
        promptBn: orig['promptBn']?.toString() ?? '',
        options: options,
        correctAnswer: orig['correctAnswer']?.toString() ?? '',
        explanationEn: orig['explanationEn']?.toString() ?? '',
        explanationBn: orig['explanationBn']?.toString() ?? '',
        marks: (orig['marks'] as int?) ?? 5,
        negativeMarks: negativeMarkingFactor * ((orig['marks'] as int?) ?? 5),
        topic: orig['topic']?.toString() ?? 'General Practice',
        difficulty: orig['difficulty']?.toString() ?? 'intermediate',
      );
      batch.insert(
        'mock_questions',
        q.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);

    return newTest;
  }

  /// Generates a Daily Challenge test focused on the user's weak topics
  /// (collected from recent MockTestAttempt.weakTopics). Falls back to a
  /// random sample of the whole question bank when weak topics have no
  /// available questions.
  Future<MockTestMetadata> generateWeakTopicMockTest({
    required List<String> weakTopics,
    int questionCount = 5,
    int durationMinutes = 10,
    String titleEn = 'Daily Challenge: Weak Topic Focus',
    String titleBn = 'ডেইলি চ্যালেঞ্জ: দুর্বল টপিক অনুশীলন',
    String subCategory = 'Daily Challenge',
  }) async {
    final db = await database;
    await seedMockTestsIfEmpty();

    final topTopics = weakTopics
        .where((t) => t.trim().isNotEmpty)
        .take(5)
        .toList();

    List<Map<String, dynamic>> availableQuestions = [];
    if (topTopics.isNotEmpty) {
      final placeholders = List.filled(topTopics.length, '?').join(', ');
      availableQuestions = await db.rawQuery(
        'SELECT * FROM mock_questions WHERE topic IN ($placeholders)',
        topTopics,
      );
    }

    if (availableQuestions.isEmpty) {
      availableQuestions = await db.query('mock_questions');
    }

    final shuffled = List<Map<String, dynamic>>.from(availableQuestions)
      ..shuffle();
    final selected = shuffled
        .take(questionCount > 0 ? questionCount : 5)
        .toList();

    final newTestId = 'dyn_weak_${DateTime.now().millisecondsSinceEpoch}';
    final newTest = MockTestMetadata(
      id: newTestId,
      boardId: 'general_cefr',
      category: 'general_academic',
      subCategory: subCategory,
      titleEn: titleEn,
      titleBn: titleBn,
      descriptionEn:
          'Daily practice generated from your weakest topics across recent attempts.',
      descriptionBn:
          'সাম্প্রতিক পরীক্ষার বিশ্লেষণ থেকে আপনার দুর্বল টপিক ঘিরে তৈরি দৈনিক অনুশীলনী।',
      examType: 'dailyPractice',
      durationMinutes: durationMinutes,
      totalMarks: selected.length * 5,
      passMarks: (selected.length * 5 * 0.6).round(),
      negativeMarkingFactor: 0.0,
      questionCount: selected.length,
      status: 'published',
      version: '1.0',
      tags: ['Daily Challenge', 'Weak Topics', 'Adaptive'],
    );

    await db.insert(
      'mock_tests',
      newTest.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    final batch = db.batch();
    for (int i = 0; i < selected.length; i++) {
      final orig = selected[i];
      final optsRaw = orig['options'];
      List<String> options = [];
      if (optsRaw is String) {
        try {
          options = (jsonDecode(optsRaw) as List<dynamic>)
              .map((e) => e.toString())
              .toList();
        } catch (_) {}
      }

      final q = MockQuestion(
        id: '${newTestId}_q${i + 1}',
        testId: newTestId,
        sectionId: 'sec_1',
        sectionTitleEn: 'Daily Challenge Section',
        sectionTitleBn: 'ডেইলি চ্যালেঞ্জ সেকশন',
        questionIndex: i + 1,
        questionType: questionTypeFromString(
          orig['questionType']?.toString() ?? 'singleChoice',
        ),
        contextPassageEn: orig['contextPassageEn']?.toString(),
        contextPassageBn: orig['contextPassageBn']?.toString(),
        promptEn: orig['promptEn']?.toString() ?? '',
        promptBn: orig['promptBn']?.toString() ?? '',
        options: options,
        correctAnswer: orig['correctAnswer']?.toString() ?? '',
        explanationEn: orig['explanationEn']?.toString() ?? '',
        explanationBn: orig['explanationBn']?.toString() ?? '',
        marks: (orig['marks'] as int?) ?? 5,
        negativeMarks: 0.0,
        topic: orig['topic']?.toString() ?? 'General Practice',
        difficulty: orig['difficulty']?.toString() ?? 'intermediate',
      );
      batch.insert(
        'mock_questions',
        q.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);

    return newTest;
  }

  /// Generates the 25-question level-estimation Diagnostic Test. Balanced
  /// sampling across skills (grammar / vocabulary / reading_writing /
  /// listening_speaking / general_academic) with random fallback, offline.
  Future<MockTestMetadata> generateDiagnosticMockTest({
    int questionsPerCategory = 5,
  }) async {
    final db = await database;
    await seedMockTestsIfEmpty();

    final categories = [
      'grammar',
      'vocabulary',
      'reading_writing',
      'listening_speaking',
      'general_academic',
    ];
    final selected = <Map<String, dynamic>>[];
    for (final cat in categories) {
      var rows = await db.rawQuery(
        '''
        SELECT q.* FROM mock_questions q
        JOIN mock_tests t ON q.testId = t.id
        WHERE t.category = ?
        ORDER BY RANDOM()
        LIMIT ?
      ''',
        [cat, questionsPerCategory],
      );
      if (rows.isEmpty) {
        rows = await db.rawQuery(
          'SELECT * FROM mock_questions ORDER BY RANDOM() LIMIT ?',
          [questionsPerCategory],
        );
      }
      selected.addAll(rows);
    }

    final shuffled = List<Map<String, dynamic>>.from(selected)..shuffle();
    if (shuffled.isEmpty)
      shuffled.addAll(
        await db.rawQuery('SELECT * FROM mock_questions LIMIT ?', [
          questionsPerCategory * categories.length,
        ]),
      );

    final newTestId = 'dyn_diag_${DateTime.now().millisecondsSinceEpoch}';
    final newTest = MockTestMetadata(
      id: newTestId,
      boardId: 'general_cefr',
      category: 'general_academic',
      subCategory: 'Diagnostic Assessment',
      titleEn: 'Diagnostic Test: Find Your English Level',
      titleBn: 'ডায়াগনস্টিক টেস্ট: আপনার লেভেল নির্ণয়',
      descriptionEn:
          'Balanced 25-question baseline across grammar, vocabulary, reading, listening and mixed skills to estimate your CEFR level.',
      descriptionBn:
          'ব্যাকরণ, শব্দভাণ্ডার, রিডিং, লিসেনিং ও মিশ্র দক্ষতার ভারসাম্যপূর্ণ ২৫ প্রশ্নের লেভেল-নির্ণয় পরীক্ষা।',
      examType: 'diagnostic',
      durationMinutes: 25,
      totalMarks: shuffled.length * 5,
      passMarks: (shuffled.length * 5 * 0.6).round(),
      negativeMarkingFactor: 0.0,
      questionCount: shuffled.length,
      status: 'published',
      version: '1.0',
      tags: ['Diagnostic', 'Level Check', 'Balanced'],
    );

    await db.insert(
      'mock_tests',
      newTest.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    final batch = db.batch();
    for (int i = 0; i < shuffled.length; i++) {
      final orig = shuffled[i];
      final optsRaw = orig['options'];
      List<String> options = [];
      if (optsRaw is String) {
        try {
          options = (jsonDecode(optsRaw) as List<dynamic>)
              .map((e) => e.toString())
              .toList();
        } catch (_) {}
      }

      final q = MockQuestion(
        id: '${newTestId}_q${i + 1}',
        testId: newTestId,
        sectionId: 'sec_1',
        sectionTitleEn: 'Diagnostic Assessment Section',
        sectionTitleBn: 'ডায়াগনস্টিক মূল্যায়ন সেকশন',
        questionIndex: i + 1,
        questionType: questionTypeFromString(
          orig['questionType']?.toString() ?? 'singleChoice',
        ),
        contextPassageEn: orig['contextPassageEn']?.toString(),
        contextPassageBn: orig['contextPassageBn']?.toString(),
        promptEn: orig['promptEn']?.toString() ?? '',
        promptBn: orig['promptBn']?.toString() ?? '',
        options: options,
        correctAnswer: orig['correctAnswer']?.toString() ?? '',
        explanationEn: orig['explanationEn']?.toString() ?? '',
        explanationBn: orig['explanationBn']?.toString() ?? '',
        marks: (orig['marks'] as int?) ?? 5,
        negativeMarks: 0.0,
        topic: orig['topic']?.toString() ?? 'General Practice',
        difficulty: orig['difficulty']?.toString() ?? 'intermediate',
      );
      batch.insert(
        'mock_questions',
        q.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);

    return newTest;
  }

  /// Installs a downloaded/bundled Content Pack JSON into the offline mock
  /// test database. The pack contract matches ContentValidationService:
  /// `{packId, title, level, version, category, questions:[{id, promptEn,
  /// promptBn, options, correctAnswer, explanationEn, explanationBn,
  /// topic, difficulty, marks}]}`. Re-installing an existing packId simply
  /// replaces its rows (version-controlled by the pack sheet).
  Future<MockTestMetadata> installContentPack(Map<String, dynamic> pack) async {
    final db = await database;
    await seedMockTestsIfEmpty();

    final packId = pack['packId']?.toString() ?? '';
    if (packId.trim().isEmpty) {
      throw const FormatException('Pack is missing packId');
    }
    final rawQuestions = pack['questions'];
    if (rawQuestions is! List || rawQuestions.isEmpty) {
      throw FormatException('Pack $packId contains no questions');
    }

    final questions = <MockQuestion>[];
    var marksSum = 0;
    for (var i = 0; i < rawQuestions.length; i++) {
      final raw = Map<String, dynamic>.from(rawQuestions[i] as Map);
      final options = (raw['options'] as List? ?? [])
          .map((e) => e.toString())
          .where((e) => e.trim().isNotEmpty)
          .toList();
      if (options.length < 2) {
        throw FormatException('Pack $packId question ${i + 1} needs 2+ options');
      }
      final correct = raw['correctAnswer']?.toString() ?? '';
      if (!options.contains(correct)) {
        throw FormatException(
          'Pack $packId question ${i + 1}: correctAnswer is not an option',
        );
      }
      final marks = (raw['marks'] as num?)?.toInt() ?? 5;
      marksSum += marks;
      questions.add(
        MockQuestion(
          id: raw['id']?.toString() ?? '${packId}_q${i + 1}',
          testId: 'pack_$packId',
          sectionId: 'sec_1',
          sectionTitleEn: 'Pack Questions',
          sectionTitleBn: 'প্যাক প্রশ্ন',
          questionIndex: i + 1,
          questionType: questionTypeFromString('singleChoice'),
          promptEn: raw['promptEn']?.toString() ?? '',
          promptBn: raw['promptBn']?.toString() ?? '',
          options: options,
          correctAnswer: correct,
          explanationEn: raw['explanationEn']?.toString() ?? '',
          explanationBn: raw['explanationBn']?.toString() ?? '',
          marks: marks,
          negativeMarks: 0.0,
          topic: raw['topic']?.toString() ?? 'General Practice',
          difficulty: raw['difficulty']?.toString() ?? 'intermediate',
        ),
      );
    }

    final category = pack['category']?.toString() ?? 'general_academic';
    final level = pack['level']?.toString() ?? 'B1';
    final testId = 'pack_$packId';
    final test = MockTestMetadata(
      id: testId,
      boardId: 'general_cefr',
      category: category,
      subCategory: 'Downloadable Pack',
      titleEn: pack['title']?.toString() ?? packId,
      titleBn: pack['titleBn']?.toString() ??
          ('${pack['title']?.toString() ?? packId} (প্যাক)'),
      descriptionEn:
          'Offline practice pack ($level). Installed from Wordly content packs.',
      descriptionBn: 'অফলাইন অনুশীলন প্যাক ($level) — Wordly content pack থেকে ইনস্টল করা।',
      examType: 'pack',
      durationMinutes: (questions.length * 2).clamp(5, 60),
      totalMarks: marksSum,
      passMarks: (marksSum * 0.6).round(),
      negativeMarkingFactor: 0.0,
      questionCount: questions.length,
      status: 'published',
      version: (pack['version'] as num?)?.toInt().toString() ?? '1',
      tags: ['Content Pack', level, category],
    );

    await db.insert('mock_tests', test.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    final batch = db.batch();
    for (final q in questions) {
      batch.insert('mock_questions', q.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
    return test;
  }

  Future<List<MockTestMetadata>> getMockTests({
    String? category,
    String? boardId,
    String? examType,
    String? status,
  }) async {
    await seedMockTestsIfEmpty();
    final db = await database;
    final whereClauses = <String>[];
    final whereArgs = <dynamic>[];

    if (category != null && category != 'all') {
      whereClauses.add('category = ?');
      whereArgs.add(category);
    }
    if (boardId != null && boardId != 'all') {
      whereClauses.add('boardId = ?');
      whereArgs.add(boardId);
    }
    if (examType != null && examType != 'all') {
      whereClauses.add('examType = ?');
      whereArgs.add(examType);
    }
    if (status != null && status != 'all') {
      whereClauses.add('status = ?');
      whereArgs.add(status);
    }

    final whereString = whereClauses.isNotEmpty
        ? whereClauses.join(' AND ')
        : null;
    final rows = await db.query(
      'mock_tests',
      where: whereString,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'id ASC',
    );

    return rows.map((r) => MockTestMetadata.fromMap(r)).toList();
  }

  Future<List<MockQuestion>> getMockQuestions(String testId) async {
    await seedMockTestsIfEmpty();
    final db = await database;
    final rows = await db.query(
      'mock_questions',
      where: 'testId = ?',
      whereArgs: [testId],
      orderBy: 'questionIndex ASC',
    );
    return rows.map((r) => MockQuestion.fromMap(r)).toList();
  }

  Future<int> saveMockTestAttempt(MockTestAttempt attempt) async {
    final db = await database;
    final id = await db.insert('mock_test_attempts', attempt.toMap());
    // Reward XP based on score
    final xp = (attempt.percentage * 1.5).round().clamp(20, 200);
    await addXp(xp);
    return id;
  }

  Future<List<MockTestAttempt>> getMockTestAttempts({
    String? testId,
    int limit = 20,
  }) async {
    final db = await database;
    final rows = await db.query(
      'mock_test_attempts',
      where: testId != null ? 'testId = ?' : null,
      whereArgs: testId != null ? [testId] : null,
      orderBy: 'id DESC',
      limit: limit,
    );
    return rows.map((r) => MockTestAttempt.fromMap(r)).toList();
  }

  Future<MockTestAttempt?> getLatestAttempt(String testId) async {
    final db = await database;
    final rows = await db.query(
      'mock_test_attempts',
      where: 'testId = ?',
      whereArgs: [testId],
      orderBy: 'id DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return MockTestAttempt.fromMap(rows.first);
  }

  Future<void> toggleQuestionBookmark(String questionId, String testId) async {
    final db = await database;
    final rows = await db.query(
      'mock_question_bookmarks',
      where: 'questionId = ?',
      whereArgs: [questionId],
    );
    if (rows.isEmpty) {
      await db.insert('mock_question_bookmarks', {
        'questionId': questionId,
        'testId': testId,
        'bookmarkedAt': DateTime.now().toIso8601String(),
      });
    } else {
      await db.delete(
        'mock_question_bookmarks',
        where: 'questionId = ?',
        whereArgs: [questionId],
      );
    }
  }

  Future<bool> isQuestionBookmarked(String questionId) async {
    final db = await database;
    final rows = await db.query(
      'mock_question_bookmarks',
      where: 'questionId = ?',
      whereArgs: [questionId],
    );
    return rows.isNotEmpty;
  }

  Future<Set<String>> getBookmarkedQuestionIds() async {
    final db = await database;
    final rows = await db.query('mock_question_bookmarks');
    return rows.map((r) => r['questionId'].toString()).toSet();
  }

  Future<Map<String, dynamic>> getMockTestCatalogStats() async {
    await seedMockTestsIfEmpty();
    final db = await database;
    final totalPublished =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM mock_tests WHERE status = "published"',
          ),
        ) ??
        0;
    final totalAttempts =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM mock_test_attempts'),
        ) ??
        0;
    final totalQuestions =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM mock_questions'),
        ) ??
        0;

    return {
      'plannedTarget': 1150,
      'publishedTests': totalPublished,
      'totalQuestions': totalQuestions,
      'totalAttempts': totalAttempts,
    };
  }
}
