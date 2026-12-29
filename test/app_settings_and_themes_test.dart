import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strata/data/repositories/settings_repository.dart';
import 'package:strata/data/services/preferences_service.dart';
import 'package:strata/domain/models/app_settings.dart';
import 'package:strata/domain/models/strata_module.dart';
import 'package:strata/ui/core/theme/strata_themes.dart';

void main() {
  test('all 13 official shadcn/ui + Flexdots themes have unique IDs and valid schemes', () {
    expect(strataThemes.length, 13);
    expect(strataThemes.map((t) => t.id).toSet().length, 13);

    for (final preset in strataThemes) {
      final shad = preset.toShadTheme();
      final data = preset.toThemeData();
      expect(shad.brightness, preset.brightness);
      expect(data.brightness, preset.brightness);
      expect(data.extension<StrataPalette>(), isNotNull);
    }

    final flexdots = resolveStrataTheme('flexdots_dark');
    expect(flexdots.isDark, isTrue);
    expect(flexdots.baseColorScheme().primary, const Color(0xFF65E83A));
  });

  test('resolveActiveTheme respects auto day/night switch and custom accent', () {
    const settings = AppSettings(
      autoDayNightTheme: true,
      dayThemeId: 'zinc_light',
      nightThemeId: 'zinc_dark',
      customAccentArgb: 0xFFE11D48,
    );

    final day = resolveActiveTheme(settings, now: DateTime(2026, 12, 28, 10));
    final night = resolveActiveTheme(settings, now: DateTime(2026, 12, 28, 22));
    expect(day.id, 'zinc_light');
    expect(night.id, 'zinc_dark');

    final shad = day.toShadTheme(accentOverride: const Color(0xFFE11D48));
    final data = day.toThemeData(accentOverride: const Color(0xFFE11D48));
    expect(shad.colorScheme.primary, const Color(0xFFE11D48));
    expect(data.extension<StrataPalette>()!.accent, const Color(0xFFE11D48));
  });

  test('SettingsRepository migrates legacy v0.1-v0.3 theme and pillar IDs', () async {
    SharedPreferences.setMockInitialValues({
      'theme_id': 'quiet_obsidian',
      'day_theme_id': 'daylight_crisp',
      'night_theme_id': 'graphite_vivid',
      'enabled_modules': ['focus', 'health', 'money', 'people'],
      'onboarding_done': true,
    });
    final prefs = await PreferencesService.create();
    final repo = SettingsRepository(prefs);
    final loaded = repo.load();

    expect(loaded.hasCompletedOnboarding, isTrue);
    expect(loaded.themeId, 'zinc_dark');
    expect(loaded.dayThemeId, 'zinc_light');
    expect(loaded.nightThemeId, 'zinc_dark');
    expect(loaded.enabledModules, {
      StrataModule.mind,
      StrataModule.body,
      StrataModule.money,
      StrataModule.relationships,
    });
  });

  test('SettingsRepository persists and restores v0.3.5 AppSettings', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await PreferencesService.create();
    final repo = SettingsRepository(prefs);

    const updated = AppSettings(
      displayName: 'Andrei',
      hasCompletedOnboarding: true,
      themeId: 'slate_dark',
      customAccentArgb: 0xFF16A34A,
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
    expect(loaded.themeId, 'slate_dark');
    expect(loaded.customAccentArgb, 0xFF16A34A);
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
