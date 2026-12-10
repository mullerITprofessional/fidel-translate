import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'seed_data.dart';

class DbHelper {
  static final DbHelper instance = DbHelper._init();
  static Database? _database;

  DbHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('fidel_translate.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 6,
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        // Never drop user tables during an app upgrade. Preserve saved favorites
        // and any user-created rows while bringing older installations forward.
        await _ensureSchema(db);
        await _seedDatabase(db);
        if (oldVersion < 6) {
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_words_english ON words(english)',
          );
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_words_amharic ON words(amharic)',
          );
        }
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await _ensureSchema(db);
    await _seedDatabase(db);
  }

  Future<void> _ensureSchema(Database db) async {
    // 1. Create Words Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS words (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        english TEXT NOT NULL,
        amharic TEXT NOT NULL,
        word_type TEXT,
        english_example TEXT,
        amharic_example TEXT,
        phonetic TEXT,
        favorite INTEGER DEFAULT 0
      )
    ''');

    // Indexing for faster standard search
    await db.execute('CREATE INDEX IF NOT EXISTS idx_words_english ON words(english);');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_words_amharic ON words(amharic);');

    // 2. Create Categories Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS categories (
        id INTEGER PRIMARY KEY,
        name_en TEXT NOT NULL,
        name_am TEXT NOT NULL,
        icon_name TEXT NOT NULL
      )
    ''');

    // 3. Create Category-Words Relationship Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS category_words (
        category_id INTEGER,
        word_id INTEGER,
        PRIMARY KEY (category_id, word_id),
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE,
        FOREIGN KEY (word_id) REFERENCES words(id) ON DELETE CASCADE
      )
    ''');

    // 4. Create Tenses Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS tenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tense_name TEXT NOT NULL,
        formula TEXT NOT NULL,
        description_en TEXT NOT NULL,
        description_am TEXT NOT NULL,
        examples_json TEXT NOT NULL
      )
    ''');

    // 5. Create Grammar Lessons Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS grammar_lessons (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title_en TEXT NOT NULL,
        title_am TEXT NOT NULL,
        section TEXT NOT NULL,
        content_en TEXT NOT NULL,
        content_am TEXT NOT NULL,
        examples_json TEXT NOT NULL
      )
    ''');

    // Ensure databases created by older versions have the favorite field.
    final wordColumns = await db.rawQuery('PRAGMA table_info(words)');
    final existingWordColumns =
        wordColumns.map((column) => column['name'] as String).toSet();
    const optionalWordColumns = <String, String>{
      'word_type': 'TEXT',
      'english_example': 'TEXT',
      'amharic_example': 'TEXT',
      'phonetic': 'TEXT',
      'favorite': 'INTEGER NOT NULL DEFAULT 0',
    };
    for (final entry in optionalWordColumns.entries) {
      if (!existingWordColumns.contains(entry.key)) {
        await db.execute(
          'ALTER TABLE words ADD COLUMN ${entry.key} ${entry.value}',
        );
      }
    }
  }

  Future<void> _seedDatabase(Database db) async {
    final wordCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM words'),
    ) ?? 0;
    if (wordCount > 0) return;

    await db.transaction((txn) async {
      final batch = txn.batch();

      for (final category in SeedData.categories) {
        batch.insert(
          'categories',
          category,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }

      // Assign stable IDs inside this initial seed transaction so the word
      // rows and category relationships can be inserted as one batch.
      var nextWordId = (Sqflite.firstIntValue(
            await txn.rawQuery('SELECT COALESCE(MAX(id), 0) FROM words'),
          ) ??
          0) +
          1;

      for (final item in SeedData.categoryWords) {
        final wordId = nextWordId++;
        batch.insert('words', {
          'id': wordId,
          'english': item['english'],
          'amharic': item['amharic'],
          'word_type': item['word_type'],
          'english_example': item['english_example'],
          'amharic_example': item['amharic_example'],
          'phonetic': item['phonetic'],
          'favorite': 0,
        });
        batch.insert(
          'category_words',
          {
            'category_id': item['category_id'],
            'word_id': wordId,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }

      for (final item in SeedData.generalDictionary) {
        batch.insert('words', {
          'id': nextWordId++,
          'english': item['english'],
          'amharic': item['amharic'],
          'word_type': item['word_type'],
          'english_example': item['english_example'],
          'amharic_example': item['amharic_example'],
          'phonetic': item['phonetic'],
          'favorite': 0,
        });
      }

      for (final tense in SeedData.tenses) {
        batch.insert(
          'tenses',
          tense,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }

      for (final lesson in SeedData.grammarLessons) {
        batch.insert(
          'grammar_lessons',
          lesson,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }

      await batch.commit(noResult: true);
    });
  }

  // --- QUERY METHODS ---

  // Unified Bilingual Search (Matches start of word or within word, ranking prefix match higher)
  Future<List<Map<String, dynamic>>> searchWords(String query) async {
    final db = await instance.database;
    if (query.trim().isEmpty) return [];

    // Search both English and Amharic columns
    final cleanQuery = query.trim().toLowerCase();
    return await db.rawQuery('''
      SELECT * FROM words 
      WHERE english LIKE ? OR amharic LIKE ? 
      ORDER BY 
        CASE 
          WHEN english LIKE ? THEN 1 
          WHEN amharic LIKE ? THEN 2
          ELSE 3 
        END,
        english ASC
      LIMIT 50
    ''', [
      '$cleanQuery%', // starts with (English)
      '%$cleanQuery%', // contains (Amharic)
      '$cleanQuery%', // sorting match
      '$cleanQuery%', // sorting match
    ]);
  }

  // Get words by Category ID
  Future<List<Map<String, dynamic>>> getWordsByCategory(int categoryId) async {
    final db = await instance.database;
    return await db.rawQuery('''
      SELECT w.* FROM words w
      INNER JOIN category_words cw ON w.id = cw.word_id
      WHERE cw.category_id = ?
      ORDER BY w.english ASC
    ''', [categoryId]);
  }

  // Get all categories
  Future<List<Map<String, dynamic>>> getCategories() async {
    final db = await instance.database;
    return await db.query('categories', orderBy: 'id ASC');
  }

  // Favorites management
  Future<int> toggleFavorite(int wordId, bool isFavorite) async {
    final db = await instance.database;
    return await db.update(
      'words',
      {'favorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [wordId],
    );
  }

  Future<List<Map<String, dynamic>>> getFavorites() async {
    final db = await instance.database;
    return await db.query('words', where: 'favorite = 1', orderBy: 'english ASC');
  }

  // Get all words sorted alphabetically (A-Z)
  Future<List<Map<String, dynamic>>> getAllWords() async {
    final db = await instance.database;
    return await db.query('words', orderBy: 'english ASC');
  }

  // Get all grammatical tenses
  Future<List<Map<String, dynamic>>> getTenses() async {
    final db = await instance.database;
    return await db.query('tenses');
  }

  // Get all grammar lessons
  Future<List<Map<String, dynamic>>> getGrammarLessons() async {
    final db = await instance.database;
    return await db.query('grammar_lessons');
  }

  // Close Database connection
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
