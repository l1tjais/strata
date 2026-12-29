import '../../domain/models/app_settings.dart';
import '../../domain/models/strata_module.dart';
import '../services/preferences_service.dart';

class SettingsRepository {
  SettingsRepository(this._prefs);

  final PreferencesService _prefs;

  static const _kDisplayName = 'display_name';
  static const _kOnboardingDone = 'onboarding_done';
  static const _kThemeId = 'theme_id';
  static const _kCustomAccent = 'custom_accent_argb';
  static const _kAutoDayNight = 'auto_day_night_theme';
  static const _kDayThemeId = 'day_theme_id';
  static const _kNightThemeId = 'night_theme_id';
  static const _kEnabledModules = 'enabled_modules';
  static const _kEnabledMiniModules = 'enabled_mini_modules';
  static const _kFocusGoals = 'focus_goals';
  static const _kScreenTraps = 'screen_traps';
  static const _kUseMetric = 'use_metric';
  static const _kCurrencyCode = 'currency_code';
  static const _kScreenTimeGoal = 'screen_time_goal_minutes';
  static const _kOnlineFoodLookup = 'online_food_lookup_enabled';
  static const _kCheckUpdates = 'check_updates_on_launch';

  static const Map<String, String> _legacyThemeMap = {
    'quiet_obsidian': 'zinc_dark',
    'pure_oled': 'zinc_dark',
    'forest_moss': 'green_dark',
    'midnight_indigo': 'slate_dark',
    'deep_espresso': 'stone_dark',
    'eink_dark': 'zinc_dark',
    'warm_paper': 'stone_light',
    'sage_sand': 'green_light',
    'terracotta_clay': 'stone_light',
    'nordic_slate': 'slate_light',
    'soft_lavender': 'zinc_light',
    'eink_light': 'zinc_light',
    'daylight_crisp': 'zinc_light',
    'graphite_vivid': 'zinc_dark',
    'warm_alabaster': 'stone_light',
    'midnight_ink': 'slate_dark',
    'nordic_mist': 'slate_light',
    'botanical_studio': 'green_light',
    'espresso_matte': 'stone_dark',
  };

  AppSettings load() {
    final savedModuleIds = _prefs.getStringList(_kEnabledModules);
    final Set<StrataModule> modules;
    if (savedModuleIds == null) {
      modules = Set.unmodifiable(StrataModule.values.toSet());
    } else {
      modules = Set.unmodifiable(
        savedModuleIds
            .map(StrataModule.fromId)
            .whereType<StrataModule>()
            .toSet(),
      );
    }

    final savedMini = _prefs.getStringList(_kEnabledMiniModules);
    final rawThemeId = _prefs.getString(_kThemeId);
    final resolvedThemeId = rawThemeId == null
        ? 'zinc_light'
        : (_legacyThemeMap[rawThemeId] ?? rawThemeId);

    final rawDayId = _prefs.getString(_kDayThemeId);
    final rawNightId = _prefs.getString(_kNightThemeId);
    final customAccent = _prefs.getInt(_kCustomAccent);

    return AppSettings(
      displayName: _prefs.getString(_kDisplayName) ?? '',
      hasCompletedOnboarding: _prefs.getBool(_kOnboardingDone) ?? false,
      themeId: resolvedThemeId,
      customAccentArgb: customAccent != null && customAccent != 0
          ? customAccent
          : null,
      autoDayNightTheme: _prefs.getBool(_kAutoDayNight) ?? false,
      dayThemeId: rawDayId == null
          ? 'zinc_light'
          : (_legacyThemeMap[rawDayId] ?? rawDayId),
      nightThemeId: rawNightId == null
          ? 'zinc_dark'
          : (_legacyThemeMap[rawNightId] ?? rawNightId),
      enabledModules: modules,
      enabledMiniModules: savedMini == null
          ? const {'sleep', 'workouts'}
          : Set.unmodifiable(savedMini.toSet()),
      focusGoals: List.unmodifiable(_prefs.getStringList(_kFocusGoals) ?? const []),
      screenTraps: List.unmodifiable(_prefs.getStringList(_kScreenTraps) ?? const []),
      useMetricUnits: _prefs.getBool(_kUseMetric) ?? true,
      currencyCode: _prefs.getString(_kCurrencyCode) ?? 'RON',
      dailyScreenTimeGoalMinutes: _prefs.getInt(_kScreenTimeGoal) ?? 120,
      onlineFoodLookupEnabled: _prefs.getBool(_kOnlineFoodLookup) ?? true,
      checkUpdatesOnLaunch: _prefs.getBool(_kCheckUpdates) ?? true,
    );
  }

  Future<void> save(AppSettings settings) async {
    await Future.wait([
      _prefs.setString(_kDisplayName, settings.displayName),
      _prefs.setBool(_kOnboardingDone, settings.hasCompletedOnboarding),
      _prefs.setString(_kThemeId, settings.themeId),
      _prefs.setInt(_kCustomAccent, settings.customAccentArgb ?? 0),
      _prefs.setBool(_kAutoDayNight, settings.autoDayNightTheme),
      _prefs.setString(_kDayThemeId, settings.dayThemeId),
      _prefs.setString(_kNightThemeId, settings.nightThemeId),
      _prefs.setStringList(
        _kEnabledModules,
        settings.orderedEnabledModules.map((m) => m.id).toList(),
      ),
      _prefs.setStringList(
        _kEnabledMiniModules,
        settings.enabledMiniModules.toList()..sort(),
      ),
      _prefs.setStringList(_kFocusGoals, settings.focusGoals),
      _prefs.setStringList(_kScreenTraps, settings.screenTraps),
      _prefs.setBool(_kUseMetric, settings.useMetricUnits),
      _prefs.setString(_kCurrencyCode, settings.currencyCode),
      _prefs.setInt(_kScreenTimeGoal, settings.dailyScreenTimeGoalMinutes),
      _prefs.setBool(_kOnlineFoodLookup, settings.onlineFoodLookupEnabled),
      _prefs.setBool(_kCheckUpdates, settings.checkUpdatesOnLaunch),
    ]);
  }
}
