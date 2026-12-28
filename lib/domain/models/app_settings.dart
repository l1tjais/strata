import 'strata_module.dart';

const List<String> kSupportedCurrencies = [
  'RON',
  'EUR',
  'USD',
  'GBP',
  'CHF',
  'CAD',
  'AUD',
];

const List<String> kStarterFocusGoals = [
  'Cut short-form video',
  'Steady fat loss',
  'Master Revolut / BT',
  'Stay closer to people',
  'Better daily rhythm',
  'Save more money',
];

const List<String> kStarterScreenTraps = [
  'First thing in morning',
  'While eating',
  'Midday dip',
  'Evening crash',
  'Late at night',
  'PC / TV drift',
];

class AppSettings {
  const AppSettings({
    this.displayName = '',
    this.hasCompletedOnboarding = false,
    this.themeId = 'daylight_crisp',
    this.customAccentArgb,
    this.autoDayNightTheme = false,
    this.dayThemeId = 'daylight_crisp',
    this.nightThemeId = 'graphite_vivid',
    this.enabledModules = const {
      StrataModule.mind,
      StrataModule.body,
      StrataModule.money,
      StrataModule.relationships,
    },
    this.enabledMiniModules = const {'sleep', 'workouts'},
    this.focusGoals = const [],
    this.screenTraps = const [],
    this.useMetricUnits = true,
    this.currencyCode = 'RON',
    this.dailyScreenTimeGoalMinutes = 120,
    this.onlineFoodLookupEnabled = true,
    this.checkUpdatesOnLaunch = true,
  });

  final String displayName;
  final bool hasCompletedOnboarding;
  final String themeId;
  final int? customAccentArgb;
  final bool autoDayNightTheme;
  final String dayThemeId;
  final String nightThemeId;
  final Set<StrataModule> enabledModules;
  final Set<String> enabledMiniModules;
  final List<String> focusGoals;
  final List<String> screenTraps;
  final bool useMetricUnits;
  final String currencyCode;
  final int dailyScreenTimeGoalMinutes;
  final bool onlineFoodLookupEnabled;
  final bool checkUpdatesOnLaunch;

  String get unitSummary => useMetricUnits ? 'Metric (kg, cm)' : 'Imperial (lbs, in)';

  String get formattedScreenTimeGoal {
    final hours = dailyScreenTimeGoalMinutes ~/ 60;
    final mins = dailyScreenTimeGoalMinutes % 60;
    if (hours == 0) return '${mins}m / day';
    if (mins == 0) return '${hours}h / day';
    return '${hours}h ${mins}m / day';
  }

  List<StrataModule> get orderedEnabledModules =>
      StrataModule.values.where(enabledModules.contains).toList(growable: false);

  AppSettings copyWith({
    String? displayName,
    bool? hasCompletedOnboarding,
    String? themeId,
    int? customAccentArgb,
    bool clearCustomAccent = false,
    bool? autoDayNightTheme,
    String? dayThemeId,
    String? nightThemeId,
    Set<StrataModule>? enabledModules,
    Set<String>? enabledMiniModules,
    List<String>? focusGoals,
    List<String>? screenTraps,
    bool? useMetricUnits,
    String? currencyCode,
    int? dailyScreenTimeGoalMinutes,
    bool? onlineFoodLookupEnabled,
    bool? checkUpdatesOnLaunch,
  }) {
    return AppSettings(
      displayName: displayName ?? this.displayName,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      themeId: themeId ?? this.themeId,
      customAccentArgb: clearCustomAccent
          ? null
          : (customAccentArgb ?? this.customAccentArgb),
      autoDayNightTheme: autoDayNightTheme ?? this.autoDayNightTheme,
      dayThemeId: dayThemeId ?? this.dayThemeId,
      nightThemeId: nightThemeId ?? this.nightThemeId,
      enabledModules: enabledModules != null
          ? Set.unmodifiable(enabledModules)
          : this.enabledModules,
      enabledMiniModules: enabledMiniModules != null
          ? Set.unmodifiable(enabledMiniModules)
          : this.enabledMiniModules,
      focusGoals: focusGoals != null
          ? List.unmodifiable(focusGoals)
          : this.focusGoals,
      screenTraps: screenTraps != null
          ? List.unmodifiable(screenTraps)
          : this.screenTraps,
      useMetricUnits: useMetricUnits ?? this.useMetricUnits,
      currencyCode: currencyCode ?? this.currencyCode,
      dailyScreenTimeGoalMinutes:
          dailyScreenTimeGoalMinutes ?? this.dailyScreenTimeGoalMinutes,
      onlineFoodLookupEnabled:
          onlineFoodLookupEnabled ?? this.onlineFoodLookupEnabled,
      checkUpdatesOnLaunch: checkUpdatesOnLaunch ?? this.checkUpdatesOnLaunch,
    );
  }
}
