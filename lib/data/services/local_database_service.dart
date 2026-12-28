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
      version: 1,
      onCreate: (db, version) async {
        final batch = db.batch();
        batch.execute('''
          CREATE TABLE app_meta (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
        batch.execute('''
          CREATE TABLE daily_priorities (
            id TEXT PRIMARY KEY,
            day_key TEXT NOT NULL,
            title TEXT NOT NULL,
            is_done INTEGER NOT NULL DEFAULT 0,
            sort_order INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL
          )
        ''');
        batch.execute('''
          CREATE TABLE weight_entries (
            id TEXT PRIMARY KEY,
            recorded_on TEXT NOT NULL,
            weight_kg REAL NOT NULL,
            trend_kg REAL,
            note TEXT,
            created_at INTEGER NOT NULL
          )
        ''');
        batch.execute('''
          CREATE TABLE food_entries (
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
          CREATE TABLE transactions (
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
          CREATE TABLE categorization_rules (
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
          CREATE TABLE people_contacts (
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
        batch.insert('app_meta', {
          'key': 'schema_initialized_at',
          'value': DateTime.now().toUtc().toIso8601String(),
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        });
        await batch.commit(noResult: true);
      },
    );
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
