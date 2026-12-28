import 'package:flutter_test/flutter_test.dart';
import 'package:strata/data/repositories/life_data_repository.dart';
import 'package:strata/data/repositories/mind_repository.dart';
import 'package:strata/domain/models/mind_models.dart';

void main() {
  test('computeForgivingFlow grants 1 automatic Grace Day across 7 days', () {
    final today = DateTime(2026, 12, 28);
    String k(int daysAgo) => formatDayKey(today.subtract(Duration(days: daysAgo)));

    expect(computeForgivingFlow({}, today), 0.0);

    final all7 = {for (var i = 0; i < 7; i++) k(i)};
    expect(computeForgivingFlow(all7, today), 1.0);

    final sixOfSeven = {for (var i = 0; i < 6; i++) k(i)};
    expect(computeForgivingFlow(sixOfSeven, today), 1.0);

    final fiveOfSeven = {for (var i = 0; i < 5; i++) k(i)};
    expect(computeForgivingFlow(fiveOfSeven, today), closeTo(5 / 6, 0.001));
  });

  test('MindRepository manages habits, focus sessions, screen logs, ideas, goals, and journal', () async {
    final repo = MindRepository();
    final todayKey = formatDayKey(DateTime.now());

    // Habits + completions
    final starterHabits = await repo.loadHabits();
    expect(starterHabits.length, 4);
    await repo.setHabitCompleted(starterHabits.first.id, todayKey, true);
    final comps = await repo.loadHabitCompletions();
    expect(comps[starterHabits.first.id], contains(todayKey));

    // Focus sessions + 7-day aggregation
    await repo.saveFocusSession(
      FocusSessionRecord(
        id: 'f1',
        dayKey: todayKey,
        label: 'Reading',
        durationMinutes: 30,
        completedAt: DateTime.now(),
      ),
    );
    final sessions = await repo.loadFocusSessions();
    final weekly = repo.computeWeeklyFocusMinutes(sessions, DateTime.now());
    expect(weekly.length, 7);
    expect(weekly.last, 30);

    // PC/TV screen logs
    await repo.saveScreenLog(
      ScreenLogEntry(
        id: 's1',
        dayKey: todayKey,
        source: 'PC',
        minutes: 45,
        note: 'YouTube',
        createdAt: DateTime.now(),
      ),
    );
    expect((await repo.loadScreenLogs()).first.minutes, 45);

    // Real-life ideas add/delete
    final ideasBefore = (await repo.loadRealLifeIdeas()).length;
    await repo.saveRealLifeIdea(
      const RealLifeIdea(
        id: 'custom_1',
        bucket: '15m',
        title: 'Stretch on floor',
        subtitle: 'Back relief',
      ),
    );
    expect((await repo.loadRealLifeIdeas()).length, ideasBefore + 1);
    await repo.deleteRealLifeIdea('custom_1');
    expect((await repo.loadRealLifeIdeas()).length, ideasBefore);

    // Goals
    final goals = await repo.loadLifeGoals();
    expect(goals.length, 3);
    await repo.saveLifeGoal(goals.first.copyWith(progress: 0.8));
    expect((await repo.loadLifeGoals()).first.progress, 0.8);

    // Journal
    await repo.saveJournalEntry(
      JournalEntry(
        id: 'j1',
        dayKey: todayKey,
        energy: 'Steady',
        body: 'Felt much calmer after skipping morning Shorts.',
        createdAt: DateTime.now(),
      ),
    );
    expect((await repo.loadJournalEntries()).length, 1);
    await repo.deleteJournalEntry('j1');
    expect((await repo.loadJournalEntries()).isEmpty, isTrue);
  });
}
