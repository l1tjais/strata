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

class AppSettings {
  const AppSettings({
    this.displayName = '',
    this.hasCompletedOnboarding = false,
    this.themeId = 'quiet_obsidian',
    this.enabledModules = const {
      StrataModule.focus,
      StrataModule.health,
      StrataModule.money,
      StrataModule.people,
    },
    this.useMetricUnits = true,
    this.currencyCode = 'RON',
    this.dailyScreenTimeGoalMinutes = 120,
    this.checkUpdatesOnLaunch = true,
  });

  final String displayName;
  final bool hasCompletedOnboarding;
  final String themeId;
  final Set<StrataModule> enabledModules;
  final bool useMetricUnits;
  final String currencyCode;
  final int dailyScreenTimeGoalMinutes;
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
    Set<StrataModule>? enabledModules,
    bool? useMetricUnits,
    String? currencyCode,
    int? dailyScreenTimeGoalMinutes,
    bool? checkUpdatesOnLaunch,
  }) {
    return AppSettings(
      displayName: displayName ?? this.displayName,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      themeId: themeId ?? this.themeId,
      enabledModules: enabledModules != null
          ? Set.unmodifiable(enabledModules)
          : this.enabledModules,
      useMetricUnits: useMetricUnits ?? this.useMetricUnits,
      currencyCode: currencyCode ?? this.currencyCode,
      dailyScreenTimeGoalMinutes:
          dailyScreenTimeGoalMinutes ?? this.dailyScreenTimeGoalMinutes,
      checkUpdatesOnLaunch: checkUpdatesOnLaunch ?? this.checkUpdatesOnLaunch,
    );
  }
}
