import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../data/repositories/life_data_repository.dart';
import '../../../data/repositories/mind_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/update_repository.dart';
import '../../../data/services/android_screen_time_channel.dart';
import '../../../domain/models/app_release.dart';
import '../../../domain/models/app_settings.dart';
import '../../../domain/models/life_records.dart';
import '../../../domain/models/mind_models.dart';
import '../../../domain/models/strata_module.dart';
import '../../../domain/use_cases/smart_capture_parser.dart';
import '../../core/theme/strata_themes.dart';

enum UpdateStatus {
  idle,
  checking,
  upToDate,
  available,
  downloading,
  needsInstallPermission,
  readyToInstall,
  error,
}

class AppViewModel extends ChangeNotifier {
  AppViewModel({
    required SettingsRepository settingsRepository,
    required this._updateRepository,
    LifeDataRepository? lifeDataRepository,
    MindRepository? mindRepository,
    AndroidScreenTimeChannel? screenTimeChannel,
  })  : _settingsRepository = settingsRepository,
        _lifeDataRepository = lifeDataRepository ?? LifeDataRepository(),
        _mindRepository = mindRepository ?? MindRepository(),
        _screenTimeChannel =
            screenTimeChannel ?? const AndroidScreenTimeChannel(),
        _settings = settingsRepository.load();

  final SettingsRepository _settingsRepository;
  final UpdateRepository _updateRepository;
  final LifeDataRepository _lifeDataRepository;
  final MindRepository _mindRepository;
  final AndroidScreenTimeChannel _screenTimeChannel;

  AppSettings _settings;
  AppSettings get settings => _settings;

  StrataThemePreset get activeTheme => resolveActiveTheme(_settings);

  ShadThemeData get resolvedShadThemeData {
    final override = _settings.customAccentArgb != null
        ? Color(_settings.customAccentArgb!)
        : null;
    return activeTheme.toShadTheme(accentOverride: override);
  }

  ThemeData get resolvedThemeData {
    final override = _settings.customAccentArgb != null
        ? Color(_settings.customAccentArgb!)
        : null;
    return activeTheme.toThemeData(accentOverride: override);
  }

  String _currentVersion = '0.3.6';
  String get currentVersion => _currentVersion;

  UpdateStatus _updateStatus = UpdateStatus.idle;
  UpdateStatus get updateStatus => _updateStatus;

  AppRelease? _availableRelease;
  AppRelease? get availableRelease => _availableRelease;

  double _downloadProgress = 0;
  double get downloadProgress => _downloadProgress;

  String? _downloadedApkPath;
  String? _updateError;
  String? get updateError => _updateError;

  List<DailyPriority> _todayPriorities = const [];
  List<DailyPriority> get todayPriorities => _todayPriorities;

  String _currentEnergy = 'Steady';
  String get currentEnergy => _currentEnergy;

  String? _qotdAnsweredOption;
  String? get qotdAnsweredOption => _qotdAnsweredOption;

  List<LearnedMemory> _memories = const [];
  List<LearnedMemory> get memories => _memories;

  List<QuickCaptureEntry> _recentCaptures = const [];
  List<QuickCaptureEntry> get recentCaptures => _recentCaptures;

  List<ScratchpadNote> _scratchpadNotes = const [];
  List<ScratchpadNote> get scratchpadNotes => _scratchpadNotes;

  // Mind pillar live state
  ScreenTimeSummary _screenTime = const ScreenTimeSummary.unavailable();
  ScreenTimeSummary get screenTime => _screenTime;

  List<HabitItem> _habits = const [];
  List<HabitItem> get habits => _habits;

  Map<String, Set<String>> _habitCompletions = const {};

  List<FocusSessionRecord> _focusSessions = const [];
  List<FocusSessionRecord> get focusSessions => _focusSessions;

  List<ScreenLogEntry> _screenLogs = const [];
  List<ScreenLogEntry> get screenLogs => _screenLogs;

  List<RealLifeIdea> _realLifeIdeas = const [];
  List<RealLifeIdea> get realLifeIdeas => _realLifeIdeas;

  List<LifeGoal> _lifeGoals = const [];
  List<LifeGoal> get lifeGoals => _lifeGoals;

  List<JournalEntry> _journalEntries = const [];
  List<JournalEntry> get journalEntries => _journalEntries;

  String get _todayKey => formatDayKey(DateTime.now());

  bool isHabitDoneToday(String habitId) =>
      _habitCompletions[habitId]?.contains(_todayKey) ?? false;

  double habitFlowFor(String habitId) => computeForgivingFlow(
        _habitCompletions[habitId] ?? const {},
        DateTime.now(),
      );

  int get completedHabitsToday =>
      _habits.where((h) => isHabitDoneToday(h.id)).length;

  double get overallHabitFlow {
    if (_habits.isEmpty) return 0;
    final sum = _habits.fold<double>(
      0,
      (acc, h) => acc + habitFlowFor(h.id),
    );
    return (sum / _habits.length).clamp(0.0, 1.0);
  }

  int get todayFocusMinutes => _focusSessions
      .where((s) => s.dayKey == _todayKey)
      .fold<int>(0, (acc, s) => acc + s.durationMinutes);

  List<int> get weeklyFocusMinutes7d =>
      _mindRepository.computeWeeklyFocusMinutes(_focusSessions, DateTime.now());

  int get todayPcTvMinutes => _screenLogs
      .where((s) => s.dayKey == _todayKey)
      .fold<int>(0, (acc, s) => acc + s.minutes);

  Future<void> initialize() async {
    _currentVersion = await _updateRepository.getCurrentVersion();
    await _loadLifeData();
    await _loadMindData();
    notifyListeners();
    await refreshScreenTime();
    if (_settings.checkUpdatesOnLaunch && _settings.hasCompletedOnboarding) {
      await checkForUpdates(silent: true);
    }
  }

  Future<void> _loadLifeData() async {
    final dayKey = _todayKey;
    _todayPriorities = await _lifeDataRepository.loadPriorities(dayKey);
    _currentEnergy = await _lifeDataRepository.loadMood(dayKey) ?? 'Steady';
    _memories = await _lifeDataRepository.loadMemories();
    _recentCaptures = await _lifeDataRepository.loadRecentCaptures();
    _scratchpadNotes = await _lifeDataRepository.loadScratchpadNotes();
  }

  Future<void> _loadMindData() async {
    _habits = await _mindRepository.loadHabits();
    _habitCompletions = await _mindRepository.loadHabitCompletions();
    _focusSessions = await _mindRepository.loadFocusSessions();
    _screenLogs = await _mindRepository.loadScreenLogs();
    _realLifeIdeas = await _mindRepository.loadRealLifeIdeas();
    _lifeGoals = await _mindRepository.loadLifeGoals();
    _journalEntries = await _mindRepository.loadJournalEntries();
  }

  Future<void> refreshScreenTime() async {
    _screenTime = await _screenTimeChannel.getUsageSummary();
    notifyListeners();
  }

  Future<void> openUsageAccessSettings() async {
    await _screenTimeChannel.openUsageAccessSettings();
  }

  Future<void> setTheme(String themeId) async {
    if (_settings.themeId == themeId && !_settings.autoDayNightTheme) return;
    _settings = _settings.copyWith(themeId: themeId, autoDayNightTheme: false);
    notifyListeners();
    await _settingsRepository.save(_settings);
  }

  Future<void> setCustomAccent(Color? color) async {
    _settings = color == null
        ? _settings.copyWith(clearCustomAccent: true)
        : _settings.copyWith(customAccentArgb: color.toARGB32());
    notifyListeners();
    await _settingsRepository.save(_settings);
  }

  Future<void> setAutoDayNight(bool enabled) async {
    _settings = _settings.copyWith(autoDayNightTheme: enabled);
    notifyListeners();
    await _settingsRepository.save(_settings);
  }

  Future<void> toggleModule(StrataModule module, bool enabled) async {
    final next = Set<StrataModule>.from(_settings.enabledModules);
    if (enabled) {
      next.add(module);
    } else {
      next.remove(module);
    }
    _settings = _settings.copyWith(enabledModules: next);
    notifyListeners();
    await _settingsRepository.save(_settings);
  }

  Future<void> toggleMiniModule(String id, bool enabled) async {
    final next = Set<String>.from(_settings.enabledMiniModules);
    if (enabled) {
      next.add(id);
    } else {
      next.remove(id);
    }
    _settings = _settings.copyWith(enabledMiniModules: next);
    notifyListeners();
    await _settingsRepository.save(_settings);
  }

  Future<void> updatePreferences({
    String? displayName,
    bool? useMetricUnits,
    String? currencyCode,
    int? dailyScreenTimeGoalMinutes,
    bool? onlineFoodLookupEnabled,
    bool? checkUpdatesOnLaunch,
  }) async {
    _settings = _settings.copyWith(
      displayName: displayName,
      useMetricUnits: useMetricUnits,
      currencyCode: currencyCode,
      dailyScreenTimeGoalMinutes: dailyScreenTimeGoalMinutes,
      onlineFoodLookupEnabled: onlineFoodLookupEnabled,
      checkUpdatesOnLaunch: checkUpdatesOnLaunch,
    );
    notifyListeners();
    await _settingsRepository.save(_settings);
  }

  Future<void> completeOnboarding({
    required String displayName,
    required String themeId,
    required int? customAccentArgb,
    required Set<StrataModule> enabledModules,
    required List<String> focusGoals,
    required List<String> screenTraps,
    required bool useMetricUnits,
    required String currencyCode,
    required int dailyScreenTimeGoalMinutes,
  }) async {
    _settings = _settings.copyWith(
      displayName: displayName.trim(),
      hasCompletedOnboarding: true,
      themeId: themeId,
      customAccentArgb: customAccentArgb,
      clearCustomAccent: customAccentArgb == null,
      enabledModules: enabledModules,
      focusGoals: focusGoals,
      screenTraps: screenTraps,
      useMetricUnits: useMetricUnits,
      currencyCode: currencyCode,
      dailyScreenTimeGoalMinutes: dailyScreenTimeGoalMinutes,
    );

    if (focusGoals.isNotEmpty) {
      await addCustomMemory(
        dimension: 'Onboarding · Goals',
        text: 'Main focus: ${focusGoals.join(', ')}.',
        confidence: 'Set by you',
      );
    }
    if (screenTraps.isNotEmpty) {
      await addCustomMemory(
        dimension: 'Mind · Screen Traps',
        text: 'Peak drift windows: ${screenTraps.join(', ')}.',
        confidence: 'Set by you',
      );
    }

    await _loadLifeData();
    await _loadMindData();
    notifyListeners();
    await _settingsRepository.save(_settings);
  }

  Future<void> resetOnboarding() async {
    _settings = _settings.copyWith(hasCompletedOnboarding: false);
    notifyListeners();
    await _settingsRepository.save(_settings);
  }

  // ---- Today ----
  Future<void> togglePriority(String id) async {
    final next = <DailyPriority>[];
    DailyPriority? changed;
    var changedIndex = 0;
    for (var i = 0; i < _todayPriorities.length; i++) {
      final p = _todayPriorities[i];
      if (p.id == id) {
        changed = p.copyWith(isDone: !p.isDone);
        changedIndex = i;
        next.add(changed);
      } else {
        next.add(p);
      }
    }
    _todayPriorities = next;
    notifyListeners();
    if (changed != null) {
      await _lifeDataRepository.savePriority(changed, sortOrder: changedIndex);
    }
  }

  Future<void> addPriority({
    required String title,
    required String pillarId,
    String? timeLabel,
  }) async {
    final now = DateTime.now();
    final formattedTime = timeLabel ??
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final entry = DailyPriority(
      id: 'p_${now.microsecondsSinceEpoch}',
      dayKey: _todayKey,
      timeLabel: formattedTime,
      title: title.trim(),
      pillarId: pillarId,
      isDone: false,
    );
    _todayPriorities = [..._todayPriorities, entry];
    notifyListeners();
    await _lifeDataRepository.savePriority(
      entry,
      sortOrder: _todayPriorities.length - 1,
    );
  }

  Future<void> setEnergy(String label) async {
    _currentEnergy = label;
    notifyListeners();
    await _lifeDataRepository.saveMood(_todayKey, label);
  }

  Future<void> answerQuestionOfTheDay(String option) async {
    _qotdAnsweredOption = option;
    final mem = LearnedMemory(
      id: 'qotd_lunch_trigger',
      dimension: 'Mind · Lunch Trigger',
      text: '"$option" tends to pull you into short-form video during lunch.',
      confidence: 'Just learned',
      isConfirmed: true,
      createdAt: DateTime.now(),
    );
    await _lifeDataRepository.saveMemory(mem);
    _memories = await _lifeDataRepository.loadMemories();
    notifyListeners();
  }

  // ---- Mind: Habits, Focus, PC/TV, Menu, Goals, Journal ----
  Future<void> toggleHabit(String habitId) async {
    final doneNow = !isHabitDoneToday(habitId);
    await _mindRepository.setHabitCompleted(habitId, _todayKey, doneNow);
    _habitCompletions = await _mindRepository.loadHabitCompletions();
    notifyListeners();
  }

  Future<void> addHabit({
    required String title,
    required String timeGroup,
  }) async {
    final clean = title.trim();
    if (clean.isEmpty) return;
    await _mindRepository.saveHabit(
      HabitItem(
        id: 'hab_${DateTime.now().microsecondsSinceEpoch}',
        title: clean,
        timeGroup: timeGroup,
        createdAt: DateTime.now(),
      ),
    );
    _habits = await _mindRepository.loadHabits();
    notifyListeners();
  }

  Future<void> deleteHabit(String id) async {
    await _mindRepository.deleteHabit(id);
    _habits = await _mindRepository.loadHabits();
    _habitCompletions = await _mindRepository.loadHabitCompletions();
    notifyListeners();
  }

  Future<void> logFocusSession({
    required String label,
    required int durationMinutes,
  }) async {
    await _mindRepository.saveFocusSession(
      FocusSessionRecord(
        id: 'foc_${DateTime.now().microsecondsSinceEpoch}',
        dayKey: _todayKey,
        label: label.trim().isEmpty ? 'Focus session' : label.trim(),
        durationMinutes: durationMinutes,
        completedAt: DateTime.now(),
      ),
    );
    _focusSessions = await _mindRepository.loadFocusSessions();
    notifyListeners();
  }

  Future<void> logPcTvMinutes({
    required String source,
    required int minutes,
    String note = '',
  }) async {
    if (minutes <= 0) return;
    await _mindRepository.saveScreenLog(
      ScreenLogEntry(
        id: 'scr_${DateTime.now().microsecondsSinceEpoch}',
        dayKey: _todayKey,
        source: source,
        minutes: minutes,
        note: note.trim(),
        createdAt: DateTime.now(),
      ),
    );
    _screenLogs = await _mindRepository.loadScreenLogs();
    notifyListeners();
  }

  Future<void> addRealLifeIdea({
    required String bucket,
    required String title,
    required String subtitle,
  }) async {
    final clean = title.trim();
    if (clean.isEmpty) return;
    await _mindRepository.saveRealLifeIdea(
      RealLifeIdea(
        id: 'idea_${DateTime.now().microsecondsSinceEpoch}',
        bucket: bucket,
        title: clean,
        subtitle: subtitle.trim().isEmpty ? 'Offline recharge' : subtitle.trim(),
      ),
    );
    _realLifeIdeas = await _mindRepository.loadRealLifeIdeas();
    notifyListeners();
  }

  Future<void> deleteRealLifeIdea(String id) async {
    await _mindRepository.deleteRealLifeIdea(id);
    _realLifeIdeas = await _mindRepository.loadRealLifeIdeas();
    notifyListeners();
  }

  Future<void> addLifeGoal({
    required String tier,
    required String title,
  }) async {
    final clean = title.trim();
    if (clean.isEmpty) return;
    await _mindRepository.saveLifeGoal(
      LifeGoal(
        id: 'goal_${DateTime.now().microsecondsSinceEpoch}',
        tier: tier,
        title: clean,
        progress: 0.1,
        isDone: false,
        createdAt: DateTime.now(),
      ),
    );
    _lifeGoals = await _mindRepository.loadLifeGoals();
    notifyListeners();
  }

  Future<void> updateLifeGoalProgress(String id, double progress) async {
    final target = _lifeGoals.where((g) => g.id == id).firstOrNull;
    if (target == null) return;
    await _mindRepository.saveLifeGoal(
      target.copyWith(progress: progress.clamp(0.0, 1.0), isDone: progress >= 1.0),
    );
    _lifeGoals = await _mindRepository.loadLifeGoals();
    notifyListeners();
  }

  Future<void> deleteLifeGoal(String id) async {
    await _mindRepository.deleteLifeGoal(id);
    _lifeGoals = await _mindRepository.loadLifeGoals();
    notifyListeners();
  }

  Future<void> addJournalEntry(String body) async {
    final clean = body.trim();
    if (clean.isEmpty) return;
    await _mindRepository.saveJournalEntry(
      JournalEntry(
        id: 'jrn_${DateTime.now().microsecondsSinceEpoch}',
        dayKey: _todayKey,
        energy: _currentEnergy,
        body: clean,
        createdAt: DateTime.now(),
      ),
    );
    _journalEntries = await _mindRepository.loadJournalEntries();
    notifyListeners();
  }

  Future<void> deleteJournalEntry(String id) async {
    await _mindRepository.deleteJournalEntry(id);
    _journalEntries = await _mindRepository.loadJournalEntries();
    notifyListeners();
  }

  // ---- Memory ----
  Future<void> confirmMemory(String id) async {
    final target = _memories.where((m) => m.id == id).firstOrNull;
    if (target == null) return;
    final updated = target.copyWith(isConfirmed: true, confidence: 'Confirmed');
    await _lifeDataRepository.saveMemory(updated);
    _memories = await _lifeDataRepository.loadMemories();
    notifyListeners();
  }

  Future<void> deleteMemory(String id) async {
    await _lifeDataRepository.deleteMemory(id);
    _memories = await _lifeDataRepository.loadMemories();
    notifyListeners();
  }

  Future<void> addCustomMemory({
    required String dimension,
    required String text,
    String confidence = 'Added by you',
  }) async {
    final mem = LearnedMemory(
      id: 'mem_${DateTime.now().microsecondsSinceEpoch}',
      dimension: dimension,
      text: text.trim(),
      confidence: confidence,
      isConfirmed: true,
      createdAt: DateTime.now(),
    );
    await _lifeDataRepository.saveMemory(mem);
    _memories = await _lifeDataRepository.loadMemories();
    notifyListeners();
  }

  // ---- Quick Capture ----
  Future<void> saveSmartCapture(ParsedCapture parsed) async {
    final entry = QuickCaptureEntry(
      id: 'cap_${DateTime.now().microsecondsSinceEpoch}',
      pillar: parsed.pillarLabel,
      category: parsed.category,
      title: parsed.title,
      detail: parsed.detail,
      rawText: parsed.rawText,
      createdAt: DateTime.now(),
    );
    await _lifeDataRepository.saveCapture(entry);
    _recentCaptures = await _lifeDataRepository.loadRecentCaptures();

    // Smart cross-routing into Mind logs when applicable.
    if (parsed.category == 'screen') {
      final minMatch = RegExp(r'(\d+)\s*(?:m|min)').firstMatch(parsed.rawText.toLowerCase());
      final hrMatch = RegExp(r'(\d+(?:\.\d+)?)\s*(?:h|hr)').firstMatch(parsed.rawText.toLowerCase());
      final minutes = minMatch != null
          ? int.tryParse(minMatch.group(1)!) ?? 30
          : (hrMatch != null ? ((double.tryParse(hrMatch.group(1)!) ?? 1) * 60).round() : 30);
      final source = parsed.rawText.toLowerCase().contains('tv') ? 'TV' : 'PC';
      await logPcTvMinutes(source: source, minutes: minutes, note: parsed.rawText);
      return;
    } else if (parsed.category == 'note') {
      await addJournalEntry(parsed.rawText);
      return;
    }

    notifyListeners();
  }

  // ---- Scratchpad ----
  Future<void> addScratchpadNote(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final note = ScratchpadNote(
      id: 'sp_${DateTime.now().microsecondsSinceEpoch}',
      text: clean,
      createdAt: DateTime.now(),
    );
    await _lifeDataRepository.saveScratchpadNote(note);
    _scratchpadNotes = await _lifeDataRepository.loadScratchpadNotes();
    notifyListeners();
  }

  Future<void> deleteScratchpadNote(String id) async {
    await _lifeDataRepository.deleteScratchpadNote(id);
    _scratchpadNotes = await _lifeDataRepository.loadScratchpadNotes();
    notifyListeners();
  }

  // ---- Updates ----
  Future<void> checkForUpdates({bool silent = false}) async {
    if (_updateStatus == UpdateStatus.checking ||
        _updateStatus == UpdateStatus.downloading) {
      return;
    }

    _updateError = null;
    if (!silent) {
      _updateStatus = UpdateStatus.checking;
      notifyListeners();
    }

    try {
      final result = await _updateRepository.checkForUpdates();
      _currentVersion = result.currentVersion;
      if (result.hasUpdate && result.latestRelease != null) {
        _availableRelease = result.latestRelease;
        _updateStatus = UpdateStatus.available;
        _downloadedApkPath = null;
      } else {
        _availableRelease = null;
        _updateStatus = silent ? UpdateStatus.idle : UpdateStatus.upToDate;
      }
    } catch (_) {
      if (silent) {
        _updateStatus = UpdateStatus.idle;
      } else {
        _updateStatus = UpdateStatus.error;
        _updateError = 'Could not reach GitHub right now. Try again when online.';
      }
    }
    notifyListeners();
  }

  Future<void> downloadAndInstallUpdate() async {
    final release = _availableRelease;
    if (release == null) return;

    _updateError = null;

    if (_downloadedApkPath == null) {
      _updateStatus = UpdateStatus.downloading;
      _downloadProgress = 0;
      notifyListeners();
      try {
        final path = await _updateRepository.downloadApk(
          release,
          onProgress: (progress) {
            _downloadProgress = progress;
            notifyListeners();
          },
        );
        _downloadedApkPath = path;
        _updateStatus = UpdateStatus.readyToInstall;
        notifyListeners();
      } catch (_) {
        _updateStatus = UpdateStatus.error;
        _updateError = 'Download failed. Please check your connection and try again.';
        notifyListeners();
        return;
      }
    }

    try {
      final canInstall = await _updateRepository.canInstallPackages();
      if (!canInstall) {
        _updateStatus = UpdateStatus.needsInstallPermission;
        notifyListeners();
        return;
      }
      await _updateRepository.installApk(_downloadedApkPath!);
      _updateStatus = UpdateStatus.readyToInstall;
    } catch (_) {
      _updateStatus = UpdateStatus.error;
      _updateError = 'Could not start the Android installer. Tap to try again.';
    }
    notifyListeners();
  }

  Future<void> openInstallPermissionSettings() async {
    await _updateRepository.openInstallPermissionSettings();
  }
}
