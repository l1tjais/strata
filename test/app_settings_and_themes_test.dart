import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strata/data/repositories/settings_repository.dart';
import 'package:strata/data/services/preferences_service.dart';
import 'package:strata/domain/models/app_settings.dart';
import 'package:strata/domain/models/strata_module.dart';
import 'package:strata/ui/core/theme/strata_themes.dart';

void main() {
  test('all 12 themes have unique IDs and produce valid ThemeData', () {
    expect(strataThemes.length, 12);
    final ids = strataThemes.map((t) => t.id).toSet();
    expect(ids.length, 12);

    for (final preset in strataThemes) {
      final themeData = preset.toThemeData();
      expect(themeData.brightness, preset.brightness);
      expect(themeData.colorScheme.primary, preset.primary);
    }
  });

  test('SettingsRepository persists and restores AppSettings offline', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.create();
    final repo = SettingsRepository(prefs);

    expect(repo.load().hasCompletedOnboarding, isFalse);
    expect(repo.load().enabledModules.length, StrataModule.values.length);

    const updated = AppSettings(
      displayName: 'Andrei',
      hasCompletedOnboarding: true,
      themeId: 'forest_moss',
      enabledModules: {StrataModule.health, StrataModule.money},
      useMetricUnits: false,
      currencyCode: 'EUR',
      dailyScreenTimeGoalMinutes: 90,
      checkUpdatesOnLaunch: false,
    );
    await repo.save(updated);

    final loaded = repo.load();
    expect(loaded.displayName, 'Andrei');
    expect(loaded.hasCompletedOnboarding, isTrue);
    expect(loaded.themeId, 'forest_moss');
    expect(loaded.enabledModules, {StrataModule.health, StrataModule.money});
    expect(loaded.useMetricUnits, isFalse);
    expect(loaded.currencyCode, 'EUR');
    expect(loaded.dailyScreenTimeGoalMinutes, 90);
    expect(loaded.checkUpdatesOnLaunch, isFalse);
  });
}
