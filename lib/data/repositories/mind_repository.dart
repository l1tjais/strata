import 'package:sqflite/sqflite.dart';

import '../../domain/models/mind_models.dart';
import '../services/local_database_service.dart';
import 'life_data_repository.dart';

class MindRepository {
  MindRepository({LocalDatabaseService? databaseService})
      : _dbService = databaseService;

  final LocalDatabaseService? _dbService;
  Database? get _db => _dbService?.database;

  // In-memory fallback for widget/unit tests when SQLite is absent.
  final List<HabitItem> _memHabits = [];
  final Map<String, Set<String>> _memHabitCompletions = {};
  final List<FocusSessionRecord> _memFocusSessions = [];
  final List<ScreenLogEntry> _memScreenLogs = [];
  final List<RealLifeIdea> _memIdeas = [];
  final List<LifeGoal> _memGoals = [];
  final List<JournalEntry> _memJournal = [];

  Future<List<HabitItem>> loadHabits() async {
    final db = _db;
    if (db == null) {
      if (_memHabits.isEmpty) _memHabits.addAll(_starterHabits());
      return List.unmodifiable(_memHabits);
    }
    final rows = await db.query('habits', orderBy: 'created_at ASC');
    if (rows.isEmpty) {
      final seeded = _starterHabits();
      for (final h in seeded) {
        await saveHabit(h);
      }
      return seeded;
    }
    return rows
        .map(
          (r) => HabitItem(
            id: r['id'] as String,
            title: r['title'] as String,
            timeGroup: r['time_group'] as String,
            createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
          ),
        )
        .toList();
  }

  Future<void> saveHabit(HabitItem habit) async {
    final db = _db;
    if (db == null) {
      _memHabits.removeWhere((h) => h.id == habit.id);
      _memHabits.add(habit);
      return;
    }
    await db.insert(
      'habits',
      {
        'id': habit.id,
        'title': habit.title,
        'time_group': habit.timeGroup,
        'created_at': habit.createdAt.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteHabit(String id) async {
    final db = _db;
    if (db == null) {
      _memHabits.removeWhere((h) => h.id == id);
      _memHabitCompletions.remove(id);
      return;
    }
    await db.delete('habits', where: 'id = ?', whereArgs: [id]);
    await db.delete('habit_completions', where: 'habit_id = ?', whereArgs: [id]);
  }

  Future<Map<String, Set<String>>> loadHabitCompletions() async {
    final db = _db;
    if (db == null) {
      return _memHabitCompletions.map(
        (k, v) => MapEntry(k, Set<String>.from(v)),
      );
    }
    final rows = await db.query('habit_completions');
    final map = <String, Set<String>>{};
    for (final r in rows) {
      final habitId = r['habit_id'] as String;
      final dayKey = r['day_key'] as String;
      map.putIfAbsent(habitId, () => <String>{}).add(dayKey);
    }
    return map;
  }

  Future<void> setHabitCompleted(
    String habitId,
    String dayKey,
    bool completed,
  ) async {
    final db = _db;
    if (db == null) {
      final set = _memHabitCompletions.putIfAbsent(habitId, () => <String>{});
      if (completed) {
        set.add(dayKey);
      } else {
        set.remove(dayKey);
      }
      return;
    }
    if (completed) {
      await db.insert(
        'habit_completions',
        {'habit_id': habitId, 'day_key': dayKey},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    } else {
      await db.delete(
        'habit_completions',
        where: 'habit_id = ? AND day_key = ?',
        whereArgs: [habitId, dayKey],
      );
    }
  }

  Future<List<FocusSessionRecord>> loadFocusSessions() async {
    final db = _db;
    if (db == null) return List.unmodifiable(_memFocusSessions);
    final rows = await db.query('focus_sessions', orderBy: 'completed_at DESC');
    return rows
        .map(
          (r) => FocusSessionRecord(
            id: r['id'] as String,
            dayKey: r['day_key'] as String,
            label: r['label'] as String,
            durationMinutes: r['duration_minutes'] as int,
            completedAt:
                DateTime.fromMillisecondsSinceEpoch(r['completed_at'] as int),
          ),
        )
        .toList();
  }

  Future<void> saveFocusSession(FocusSessionRecord session) async {
    final db = _db;
    if (db == null) {
      _memFocusSessions.insert(0, session);
      return;
    }
    await db.insert(
      'focus_sessions',
      {
        'id': session.id,
        'day_key': session.dayKey,
        'label': session.label,
        'duration_minutes': session.durationMinutes,
        'completed_at': session.completedAt.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ScreenLogEntry>> loadScreenLogs() async {
    final db = _db;
    if (db == null) return List.unmodifiable(_memScreenLogs);
    final rows = await db.query('screen_logs', orderBy: 'created_at DESC');
    return rows
        .map(
          (r) => ScreenLogEntry(
            id: r['id'] as String,
            dayKey: r['day_key'] as String,
            source: r['source'] as String,
            minutes: r['minutes'] as int,
            note: r['note'] as String,
            createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
          ),
        )
        .toList();
  }

  Future<void> saveScreenLog(ScreenLogEntry entry) async {
    final db = _db;
    if (db == null) {
      _memScreenLogs.insert(0, entry);
      return;
    }
    await db.insert(
      'screen_logs',
      {
        'id': entry.id,
        'day_key': entry.dayKey,
        'source': entry.source,
        'minutes': entry.minutes,
        'note': entry.note,
        'created_at': entry.createdAt.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<RealLifeIdea>> loadRealLifeIdeas() async {
    final db = _db;
    if (db == null) {
      if (_memIdeas.isEmpty) _memIdeas.addAll(_starterIdeas());
      return List.unmodifiable(_memIdeas);
    }
    final rows = await db.query('real_life_ideas');
    if (rows.isEmpty) {
      final seeded = _starterIdeas();
      for (final idea in seeded) {
        await saveRealLifeIdea(idea);
      }
      return seeded;
    }
    return rows
        .map(
          (r) => RealLifeIdea(
            id: r['id'] as String,
            bucket: r['bucket'] as String,
            title: r['title'] as String,
            subtitle: r['subtitle'] as String,
          ),
        )
        .toList();
  }

  Future<void> saveRealLifeIdea(RealLifeIdea idea) async {
    final db = _db;
    if (db == null) {
      _memIdeas.removeWhere((i) => i.id == idea.id);
      _memIdeas.add(idea);
      return;
    }
    await db.insert(
      'real_life_ideas',
      {
        'id': idea.id,
        'bucket': idea.bucket,
        'title': idea.title,
        'subtitle': idea.subtitle,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteRealLifeIdea(String id) async {
    final db = _db;
    if (db == null) {
      _memIdeas.removeWhere((i) => i.id == id);
      return;
    }
    await db.delete('real_life_ideas', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<LifeGoal>> loadLifeGoals() async {
    final db = _db;
    if (db == null) {
      if (_memGoals.isEmpty) _memGoals.addAll(_starterGoals());
      return List.unmodifiable(_memGoals);
    }
    final rows = await db.query('life_goals', orderBy: 'created_at ASC');
    if (rows.isEmpty) {
      final seeded = _starterGoals();
      for (final g in seeded) {
        await saveLifeGoal(g);
      }
      return seeded;
    }
    return rows
        .map(
          (r) => LifeGoal(
            id: r['id'] as String,
            tier: r['tier'] as String,
            title: r['title'] as String,
            progress: (r['progress'] as num).toDouble(),
            isDone: (r['is_done'] as int) == 1,
            createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
          ),
        )
        .toList();
  }

  Future<void> saveLifeGoal(LifeGoal goal) async {
    final db = _db;
    if (db == null) {
      final idx = _memGoals.indexWhere((g) => g.id == goal.id);
      if (idx >= 0) {
        _memGoals[idx] = goal;
      } else {
        _memGoals.add(goal);
      }
      return;
    }
    await db.insert(
      'life_goals',
      {
        'id': goal.id,
        'tier': goal.tier,
        'title': goal.title,
        'progress': goal.progress,
        'is_done': goal.isDone ? 1 : 0,
        'created_at': goal.createdAt.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteLifeGoal(String id) async {
    final db = _db;
    if (db == null) {
      _memGoals.removeWhere((g) => g.id == id);
      return;
    }
    await db.delete('life_goals', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<JournalEntry>> loadJournalEntries() async {
    final db = _db;
    if (db == null) return List.unmodifiable(_memJournal);
    final rows = await db.query('journal_entries', orderBy: 'created_at DESC');
    return rows
        .map(
          (r) => JournalEntry(
            id: r['id'] as String,
            dayKey: r['day_key'] as String,
            energy: r['energy'] as String,
            body: r['body'] as String,
            createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
          ),
        )
        .toList();
  }

  Future<void> saveJournalEntry(JournalEntry entry) async {
    final db = _db;
    if (db == null) {
      _memJournal.insert(0, entry);
      return;
    }
    await db.insert(
      'journal_entries',
      {
        'id': entry.id,
        'day_key': entry.dayKey,
        'energy': entry.energy,
        'body': entry.body,
        'created_at': entry.createdAt.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteJournalEntry(String id) async {
    final db = _db;
    if (db == null) {
      _memJournal.removeWhere((e) => e.id == id);
      return;
    }
    await db.delete('journal_entries', where: 'id = ?', whereArgs: [id]);
  }

  List<int> computeWeeklyFocusMinutes(
    List<FocusSessionRecord> sessions,
    DateTime today,
  ) {
    final totals = <String, int>{};
    for (final s in sessions) {
      totals[s.dayKey] = (totals[s.dayKey] ?? 0) + s.durationMinutes;
    }
    return List.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      return totals[formatDayKey(day)] ?? 0;
    });
  }

  List<HabitItem> _starterHabits() {
    final now = DateTime.now();
    return [
      HabitItem(
        id: 'hab_1',
        title: 'No phone first 20 min',
        timeGroup: 'Morning',
        createdAt: now,
      ),
      HabitItem(
        id: 'hab_2',
        title: 'Weigh-in & water',
        timeGroup: 'Morning',
        createdAt: now.add(const Duration(seconds: 1)),
      ),
      HabitItem(
        id: 'hab_3',
        title: 'Screen-free lunch',
        timeGroup: 'Daytime',
        createdAt: now.add(const Duration(seconds: 2)),
      ),
      HabitItem(
        id: 'hab_4',
        title: 'Evening PC / TV check-in',
        timeGroup: 'Evening',
        createdAt: now.add(const Duration(seconds: 3)),
      ),
    ];
  }

  List<RealLifeIdea> _starterIdeas() => const [
        RealLifeIdea(
          id: 'idea_2m_1',
          bucket: '2m',
          title: 'Drink a glass of water',
          subtitle: 'Quick reset',
        ),
        RealLifeIdea(
          id: 'idea_2m_2',
          bucket: '2m',
          title: 'Shoulder & neck stretch',
          subtitle: 'Break screen posture',
        ),
        RealLifeIdea(
          id: 'idea_2m_3',
          bucket: '2m',
          title: 'Step outside for fresh air',
          subtitle: 'Instant shift',
        ),
        RealLifeIdea(
          id: 'idea_15m_1',
          bucket: '15m',
          title: 'Short walk outside',
          subtitle: 'Sunlight and clarity',
        ),
        RealLifeIdea(
          id: 'idea_15m_2',
          bucket: '15m',
          title: 'Tidy desk or kitchen',
          subtitle: 'Clear space, clear head',
        ),
        RealLifeIdea(
          id: 'idea_15m_3',
          bucket: '15m',
          title: 'Read 10 pages offline',
          subtitle: 'Zero blue light',
        ),
        RealLifeIdea(
          id: 'idea_1h_1',
          bucket: '1h',
          title: 'Strength workout',
          subtitle: 'Energy and momentum',
        ),
        RealLifeIdea(
          id: 'idea_1h_2',
          bucket: '1h',
          title: 'Cook a batch meal',
          subtitle: 'Saves cash and calories',
        ),
        RealLifeIdea(
          id: 'idea_1h_3',
          bucket: '1h',
          title: 'Meet a friend in person',
          subtitle: 'Real life over feeds',
        ),
      ];

  List<LifeGoal> _starterGoals() {
    final now = DateTime.now();
    return [
      LifeGoal(
        id: 'goal_1',
        tier: 'Vision',
        title: 'Live present, healthy, and financially steady',
        progress: 0.35,
        isDone: false,
        createdAt: now,
      ),
      LifeGoal(
        id: 'goal_2',
        tier: 'Quarter',
        title: 'Keep phone screen time under 2h / day',
        progress: 0.45,
        isDone: false,
        createdAt: now.add(const Duration(seconds: 1)),
      ),
      LifeGoal(
        id: 'goal_3',
        tier: 'Active',
        title: 'Replace lunch scrolling with a short walk or meal log',
        progress: 0.25,
        isDone: false,
        createdAt: now.add(const Duration(seconds: 2)),
      ),
    ];
  }
}
