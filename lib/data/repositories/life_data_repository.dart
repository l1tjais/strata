import 'package:sqflite/sqflite.dart';

import '../../domain/models/life_records.dart';
import '../services/local_database_service.dart';

String formatDayKey(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

class LifeDataRepository {
  LifeDataRepository({LocalDatabaseService? databaseService})
      : _dbService = databaseService;

  final LocalDatabaseService? _dbService;

  Database? get _db => _dbService?.database;

  // In-memory fallback used in widget/unit tests when SQLite is absent.
  final List<DailyPriority> _memPriorities = [];
  final List<LearnedMemory> _memMemories = [];
  final List<QuickCaptureEntry> _memCaptures = [];
  final List<ScratchpadNote> _memScratchpad = [];
  final Map<String, String> _memMoods = {};

  Future<List<DailyPriority>> loadPriorities(String dayKey) async {
    final db = _db;
    if (db == null) {
      final list = _memPriorities.where((p) => p.dayKey == dayKey).toList();
      if (list.isEmpty) {
        final seeded = _starterPriorities(dayKey);
        _memPriorities.addAll(seeded);
        return seeded;
      }
      return list;
    }

    final rows = await db.query(
      'today_priorities',
      where: 'day_key = ?',
      whereArgs: [dayKey],
      orderBy: 'sort_order ASC, created_at ASC',
    );
    if (rows.isEmpty) {
      final seeded = _starterPriorities(dayKey);
      for (var i = 0; i < seeded.length; i++) {
        await savePriority(seeded[i], sortOrder: i);
      }
      return seeded;
    }
    return rows
        .map(
          (r) => DailyPriority(
            id: r['id'] as String,
            dayKey: r['day_key'] as String,
            timeLabel: r['time_label'] as String,
            title: r['title'] as String,
            pillarId: r['pillar_id'] as String,
            isDone: (r['is_done'] as int) == 1,
          ),
        )
        .toList();
  }

  Future<void> savePriority(DailyPriority priority, {int sortOrder = 0}) async {
    final db = _db;
    if (db == null) {
      final idx = _memPriorities.indexWhere((p) => p.id == priority.id);
      if (idx >= 0) {
        _memPriorities[idx] = priority;
      } else {
        _memPriorities.add(priority);
      }
      return;
    }
    await db.insert(
      'today_priorities',
      {
        'id': priority.id,
        'day_key': priority.dayKey,
        'time_label': priority.timeLabel,
        'title': priority.title,
        'pillar_id': priority.pillarId,
        'is_done': priority.isDone ? 1 : 0,
        'sort_order': sortOrder,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> loadMood(String dayKey) async {
    final db = _db;
    if (db == null) return _memMoods[dayKey];
    final rows = await db.query(
      'mood_logs',
      where: 'day_key = ?',
      whereArgs: [dayKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['energy_label'] as String?;
  }

  Future<void> saveMood(String dayKey, String energyLabel) async {
    final db = _db;
    if (db == null) {
      _memMoods[dayKey] = energyLabel;
      return;
    }
    await db.insert(
      'mood_logs',
      {
        'day_key': dayKey,
        'energy_label': energyLabel,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<LearnedMemory>> loadMemories() async {
    final db = _db;
    if (db == null) {
      if (_memMemories.isEmpty) {
        _memMemories.addAll(_starterMemories());
      }
      return List.unmodifiable(_memMemories);
    }
    final rows = await db.query('memories', orderBy: 'created_at DESC');
    if (rows.isEmpty) {
      final seeded = _starterMemories();
      for (final m in seeded) {
        await saveMemory(m);
      }
      return seeded;
    }
    return rows
        .map(
          (r) => LearnedMemory(
            id: r['id'] as String,
            dimension: r['dimension'] as String,
            text: r['text'] as String,
            confidence: r['confidence'] as String,
            isConfirmed: (r['is_confirmed'] as int) == 1,
            createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
          ),
        )
        .toList();
  }

  Future<void> saveMemory(LearnedMemory memory) async {
    final db = _db;
    if (db == null) {
      final idx = _memMemories.indexWhere((m) => m.id == memory.id);
      if (idx >= 0) {
        _memMemories[idx] = memory;
      } else {
        _memMemories.insert(0, memory);
      }
      return;
    }
    await db.insert(
      'memories',
      {
        'id': memory.id,
        'dimension': memory.dimension,
        'text': memory.text,
        'confidence': memory.confidence,
        'is_confirmed': memory.isConfirmed ? 1 : 0,
        'created_at': memory.createdAt.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteMemory(String id) async {
    final db = _db;
    if (db == null) {
      _memMemories.removeWhere((m) => m.id == id);
      return;
    }
    await db.delete('memories', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<QuickCaptureEntry>> loadRecentCaptures({int limit = 12}) async {
    final db = _db;
    if (db == null) {
      return _memCaptures.take(limit).toList();
    }
    final rows = await db.query(
      'quick_captures',
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows
        .map(
          (r) => QuickCaptureEntry(
            id: r['id'] as String,
            pillar: r['pillar'] as String,
            category: r['category'] as String,
            title: r['title'] as String,
            detail: r['detail'] as String,
            rawText: r['raw_text'] as String,
            createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
          ),
        )
        .toList();
  }

  Future<void> saveCapture(QuickCaptureEntry entry) async {
    final db = _db;
    if (db == null) {
      _memCaptures.insert(0, entry);
      return;
    }
    await db.insert(
      'quick_captures',
      {
        'id': entry.id,
        'pillar': entry.pillar,
        'category': entry.category,
        'title': entry.title,
        'detail': entry.detail,
        'raw_text': entry.rawText,
        'created_at': entry.createdAt.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ScratchpadNote>> loadScratchpadNotes() async {
    final db = _db;
    if (db == null) return List.unmodifiable(_memScratchpad);
    final rows = await db.query('scratchpad_notes', orderBy: 'created_at DESC');
    return rows
        .map(
          (r) => ScratchpadNote(
            id: r['id'] as String,
            text: r['text'] as String,
            createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
          ),
        )
        .toList();
  }

  Future<void> saveScratchpadNote(ScratchpadNote note) async {
    final db = _db;
    if (db == null) {
      _memScratchpad.insert(0, note);
      return;
    }
    await db.insert(
      'scratchpad_notes',
      {
        'id': note.id,
        'text': note.text,
        'created_at': note.createdAt.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteScratchpadNote(String id) async {
    final db = _db;
    if (db == null) {
      _memScratchpad.removeWhere((n) => n.id == id);
      return;
    }
    await db.delete('scratchpad_notes', where: 'id = ?', whereArgs: [id]);
  }

  List<DailyPriority> _starterPriorities(String dayKey) => [
        DailyPriority(
          id: 'p_${dayKey}_1',
          dayKey: dayKey,
          timeLabel: '09:00',
          title: 'Walk before opening socials',
          pillarId: 'mind',
          isDone: false,
        ),
        DailyPriority(
          id: 'p_${dayKey}_2',
          dayKey: dayKey,
          timeLabel: '12:30',
          title: 'Protein lunch, no Shorts',
          pillarId: 'body',
          isDone: false,
        ),
        DailyPriority(
          id: 'p_${dayKey}_3',
          dayKey: dayKey,
          timeLabel: '18:30',
          title: 'Check Revolut & BT spending',
          pillarId: 'money',
          isDone: false,
        ),
      ];

  List<LearnedMemory> _starterMemories() {
    final now = DateTime.now();
    return [
      LearnedMemory(
        id: 'mem_seed_1',
        dimension: 'Privacy',
        text: 'Everything Strata learns stays strictly on this phone in local SQLite — zero cloud AI.',
        confidence: 'Always on',
        isConfirmed: true,
        createdAt: now,
      ),
      LearnedMemory(
        id: 'mem_seed_2',
        dimension: 'Mind · Focus',
        text: 'Short-form video guards and daily check-ins will automatically refine your pattern insights over time.',
        confidence: 'Starting out',
        isConfirmed: false,
        createdAt: now.subtract(const Duration(minutes: 1)),
      ),
    ];
  }
}
