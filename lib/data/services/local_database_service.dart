import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class LocalDatabaseService {
  Database? _database;

  bool get isInitialized => _database != null;

  Database? get database => _database;

  Future<void> initialize() async {
    if (_database != null) return;
    final databasesPath = await getDatabasesPath();
    final dbPath = p.join(databasesPath, 'strata_local.db');
    _database = await openDatabase(
      dbPath,
      version: 3,
      onCreate: (db, version) async {
        await _createV1Tables(db);
        await _createV2Tables(db);
        await _createV3Tables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createV2Tables(db);
        }
        if (oldVersion < 3) {
          await _createV3Tables(db);
        }
      },
    );
  }

  Future<void> _createV1Tables(Database db) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE IF NOT EXISTS app_meta (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS daily_priorities (
        id TEXT PRIMARY KEY,
        day_key TEXT NOT NULL,
        title TEXT NOT NULL,
        is_done INTEGER NOT NULL DEFAULT 0,
        sort_order INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS weight_entries (
        id TEXT PRIMARY KEY,
        recorded_on TEXT NOT NULL,
        weight_kg REAL NOT NULL,
        trend_kg REAL,
        note TEXT,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS food_entries (
        id TEXT PRIMARY KEY,
        day_key TEXT NOT NULL,
        name TEXT NOT NULL,
        grams REAL,
        calories INTEGER NOT NULL,
        protein_g REAL,
        carbs_g REAL,
        fat_g REAL,
        meal_slot TEXT,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS transactions (
        id TEXT PRIMARY KEY,
        occurred_on TEXT NOT NULL,
        merchant TEXT NOT NULL,
        amount_minor INTEGER NOT NULL,
        currency TEXT NOT NULL,
        category TEXT,
        tags TEXT,
        account_id TEXT,
        source TEXT NOT NULL DEFAULT 'manual',
        is_recurring INTEGER NOT NULL DEFAULT 0,
        note TEXT,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS categorization_rules (
        id TEXT PRIMARY KEY,
        match_field TEXT NOT NULL,
        match_pattern TEXT NOT NULL,
        assign_category TEXT NOT NULL,
        assign_tags TEXT,
        priority INTEGER NOT NULL DEFAULT 0,
        enabled INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS people_contacts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        relationship TEXT,
        cadence_days INTEGER,
        last_contacted_on TEXT,
        birthday TEXT,
        notes TEXT,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.insert(
      'app_meta',
      {
        'key': 'schema_initialized_at',
        'value': DateTime.now().toUtc().toIso8601String(),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await batch.commit(noResult: true);
  }

  Future<void> _createV2Tables(Database db) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE IF NOT EXISTS today_priorities (
        id TEXT PRIMARY KEY,
        day_key TEXT NOT NULL,
        time_label TEXT NOT NULL,
        title TEXT NOT NULL,
        pillar_id TEXT NOT NULL,
        is_done INTEGER NOT NULL DEFAULT 0,
        sort_order INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS memories (
        id TEXT PRIMARY KEY,
        dimension TEXT NOT NULL,
        text TEXT NOT NULL,
        confidence TEXT NOT NULL,
        is_confirmed INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS mood_logs (
        day_key TEXT PRIMARY KEY,
        energy_label TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS quick_captures (
        id TEXT PRIMARY KEY,
        pillar TEXT NOT NULL,
        category TEXT NOT NULL,
        title TEXT NOT NULL,
        detail TEXT NOT NULL,
        raw_text TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS scratchpad_notes (
        id TEXT PRIMARY KEY,
        text TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    await batch.commit(noResult: true);
  }

  Future<void> _createV3Tables(Database db) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE IF NOT EXISTS habits (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        time_group TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS habit_completions (
        habit_id TEXT NOT NULL,
        day_key TEXT NOT NULL,
        PRIMARY KEY (habit_id, day_key)
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS focus_sessions (
        id TEXT PRIMARY KEY,
        day_key TEXT NOT NULL,
        label TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        completed_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS screen_logs (
        id TEXT PRIMARY KEY,
        day_key TEXT NOT NULL,
        source TEXT NOT NULL,
        minutes INTEGER NOT NULL,
        note TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS real_life_ideas (
        id TEXT PRIMARY KEY,
        bucket TEXT NOT NULL,
        title TEXT NOT NULL,
        subtitle TEXT NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS life_goals (
        id TEXT PRIMARY KEY,
        tier TEXT NOT NULL,
        title TEXT NOT NULL,
        progress REAL NOT NULL DEFAULT 0,
        is_done INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE IF NOT EXISTS journal_entries (
        id TEXT PRIMARY KEY,
        day_key TEXT NOT NULL,
        energy TEXT NOT NULL,
        body TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
