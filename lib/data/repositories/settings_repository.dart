import '../../domain/models/app_settings.dart';
import '../../domain/models/strata_module.dart';
import '../services/preferences_service.dart';

class SettingsRepository {
  SettingsRepository(this._prefs);

  final PreferencesService _prefs;

  static const _kDisplayName = 'display_name';
  static const _kOnboardingDone = 'onboarding_done';
  static const _kThemeId = 'theme_id';
  static const _kEnabledModules = 'enabled_modules';
  static const _kUseMetric = 'use_metric';
  static const _kCurrencyCode = 'currency_code';
  static const _kScreenTimeGoal = 'screen_time_goal_minutes';
  static const _kCheckUpdates = 'check_updates_on_launch';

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

    return AppSettings(
      displayName: _prefs.getString(_kDisplayName) ?? '',
      hasCompletedOnboarding: _prefs.getBool(_kOnboardingDone) ?? false,
      themeId: _prefs.getString(_kThemeId) ?? 'quiet_obsidian',
      enabledModules: modules,
      useMetricUnits: _prefs.getBool(_kUseMetric) ?? true,
      currencyCode: _prefs.getString(_kCurrencyCode) ?? 'RON',
      dailyScreenTimeGoalMinutes: _prefs.getInt(_kScreenTimeGoal) ?? 120,
      checkUpdatesOnLaunch: _prefs.getBool(_kCheckUpdates) ?? true,
    );
  }

  Future<void> save(AppSettings settings) async {
    await Future.wait([
      _prefs.setString(_kDisplayName, settings.displayName),
      _prefs.setBool(_kOnboardingDone, settings.hasCompletedOnboarding),
      _prefs.setString(_kThemeId, settings.themeId),
      _prefs.setStringList(
        _kEnabledModules,
        settings.orderedEnabledModules.map((m) => m.id).toList(),
      ),
      _prefs.setBool(_kUseMetric, settings.useMetricUnits),
      _prefs.setString(_kCurrencyCode, settings.currencyCode),
      _prefs.setInt(_kScreenTimeGoal, settings.dailyScreenTimeGoalMinutes),
      _prefs.setBool(_kCheckUpdates, settings.checkUpdatesOnLaunch),
    ]);
  }
}
