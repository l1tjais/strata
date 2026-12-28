import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strata/data/repositories/settings_repository.dart';
import 'package:strata/data/services/preferences_service.dart';
import 'package:strata/domain/models/app_settings.dart';
import 'package:strata/domain/models/strata_module.dart';
import 'package:strata/ui/core/theme/strata_themes.dart';

void main() {
  test('all 8 grown-up themes have unique IDs and valid palettes', () {
    expect(strataThemes.length, 8);
    expect(strataThemes.map((t) => t.id).toSet().length, 8);

    for (final preset in strataThemes) {
      final data = preset.toThemeData();
      expect(data.brightness, preset.brightness);
      expect(data.extension<StrataPalette>(), isNotNull);
    }
  });

  test('resolveActiveTheme respects auto day/night switch and custom accent', () {
    const settings = AppSettings(
      autoDayNightTheme: true,
      dayThemeId: 'daylight_crisp',
      nightThemeId: 'graphite_vivid',
      customAccentArgb: 0xFFE13662,
    );

    final day = resolveActiveTheme(settings, now: DateTime(2026, 12, 28, 10));
    final night = resolveActiveTheme(settings, now: DateTime(2026, 12, 28, 22));
    expect(day.id, 'daylight_crisp');
    expect(night.id, 'graphite_vivid');

    final data = day.toThemeData(accentOverride: const Color(0xFFE13662));
    expect(data.extension<StrataPalette>()!.accent, const Color(0xFFE13662));
  });

  test('SettingsRepository seamlessly migrates legacy v0.1.0 IDs', () async {
    SharedPreferences.setMockInitialValues({
      'theme_id': 'quiet_obsidian',
      'enabled_modules': ['focus', 'health', 'money', 'people'],
      'onboarding_done': true,
    });
    final prefs = await PreferencesService.create();
    final repo = SettingsRepository(prefs);
    final loaded = repo.load();

    expect(loaded.hasCompletedOnboarding, isTrue);
    expect(loaded.themeId, 'graphite_vivid');
    expect(loaded.enabledModules, {
      StrataModule.mind,
      StrataModule.body,
      StrataModule.money,
      StrataModule.relationships,
    });
  });

  test('SettingsRepository persists and restores v0.2.0 AppSettings', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.create();
    final repo = SettingsRepository(prefs);

    const updated = AppSettings(
      displayName: 'Andrei',
      hasCompletedOnboarding: true,
      themeId: 'midnight_ink',
      customAccentArgb: 0xFF00B36B,
      autoDayNightTheme: true,
      enabledModules: {StrataModule.mind, StrataModule.body},
      enabledMiniModules: {'sleep', 'home'},
      focusGoals: ['Cut short-form video'],
      screenTraps: ['While eating'],
      useMetricUnits: false,
      currencyCode: 'EUR',
      dailyScreenTimeGoalMinutes: 90,
      onlineFoodLookupEnabled: false,
      checkUpdatesOnLaunch: false,
    );
    await repo.save(updated);

    final loaded = repo.load();
    expect(loaded.displayName, 'Andrei');
    expect(loaded.themeId, 'midnight_ink');
    expect(loaded.customAccentArgb, 0xFF00B36B);
    expect(loaded.autoDayNightTheme, isTrue);
    expect(loaded.enabledModules, {StrataModule.mind, StrataModule.body});
    expect(loaded.enabledMiniModules, {'sleep', 'home'});
    expect(loaded.focusGoals, ['Cut short-form video']);
    expect(loaded.screenTraps, ['While eating']);
    expect(loaded.useMetricUnits, isFalse);
    expect(loaded.currencyCode, 'EUR');
    expect(loaded.onlineFoodLookupEnabled, isFalse);
    expect(loaded.checkUpdatesOnLaunch, isFalse);
  });
}
