import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strata/app.dart';
import 'package:strata/data/repositories/life_data_repository.dart';
import 'package:strata/data/repositories/mind_repository.dart';
import 'package:strata/data/repositories/settings_repository.dart';
import 'package:strata/data/repositories/update_repository.dart';
import 'package:strata/data/services/android_screen_time_channel.dart';
import 'package:strata/data/services/preferences_service.dart';
import 'package:strata/domain/models/mind_models.dart';
import 'package:strata/domain/models/strata_module.dart';
import 'package:strata/ui/core/widgets/strata_center_dock.dart';
import 'package:strata/ui/core/widgets/strata_horizon_logo.dart';
import 'package:strata/ui/features/app_state/app_view_model.dart';

class _FakeUpdateRepository extends UpdateRepository {
  @override
  Future<String> getCurrentVersion() async => '0.3.6';

  @override
  Future<UpdateCheckResult> checkForUpdates() async {
    return const UpdateCheckResult(currentVersion: '0.3.6');
  }
}

class _FakeScreenTimeChannel extends AndroidScreenTimeChannel {
  const _FakeScreenTimeChannel();

  @override
  Future<bool> hasUsageAccess() async => false;

  @override
  Future<ScreenTimeSummary> getUsageSummary() async =>
      const ScreenTimeSummary.unavailable();
}

void main() {
  testWidgets(
    'v0.3.6 shadcn_ui + Flexdots onboarding, Sunrise/Sunset logo, Mind tabs, Quick Capture, and hiding all modules',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesService.create();
      final viewModel = AppViewModel(
        settingsRepository: SettingsRepository(prefs),
        updateRepository: _FakeUpdateRepository(),
        lifeDataRepository: LifeDataRepository(),
        mindRepository: MindRepository(),
        screenTimeChannel: const _FakeScreenTimeChannel(),
      );
      await viewModel.initialize();

      await tester.pumpWidget(StrataApp(viewModel: viewModel));
      await tester.pumpAndSettle();

      // Living Sunrise/Sunset logo renders on onboarding
      expect(find.byType(StrataHorizonLogo), findsWidgets);

      // Step 1: Welcome
      await tester.enterText(find.byType(EditableText), 'Andrei');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 2: Goals
      await tester.tap(find.text('Cut short-form video'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 3: Screen traps
      await tester.tap(find.text('While eating'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 4: Pillars
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 5: Theme (includes live preview of official shadcn themes)
      expect(find.text('Live preview'), findsOneWidget);
      await tester.tap(find.text('Zinc Dark'));
      await tester.pumpAndSettle();
      expect(viewModel.settings.themeId, 'zinc_dark');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 6: Summary -> Enter Today
      expect(find.text('Ready, Andrei'), findsOneWidget);
      await tester.tap(find.text('Enter Today'));
      await tester.pumpAndSettle();

      // Center Dock and Sunrise/Sunset logo appear on Today
      expect(find.byType(StrataCenterDock), findsOneWidget);
      expect(find.byType(StrataHorizonLogo), findsOneWidget);

      // Quick Capture saves PC screen log straight into Mind
      await tester.tap(find.byIcon(LucideIcons.plus));
      await tester.pumpAndSettle();
      await tester.tap(find.text('90m PC gaming'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(viewModel.todayPcTvMinutes, 90);

      final messenger = ScaffoldMessenger.of(
        tester.element(find.byType(StrataCenterDock)),
      );
      messenger.hideCurrentSnackBar();
      await tester.pumpAndSettle();

      // Navigate into real Mind pillar and switch between Focus / Habits & Plans / Journal
      await tester.tap(find.descendant(
        of: find.byType(StrataCenterDock),
        matching: find.text('Mind'),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Connect Android Screen Time'), findsOneWidget);

      await tester.tap(find.text('Habits & Plans'));
      await tester.pumpAndSettle();
      expect(find.text('Forgiving momentum'), findsOneWidget);

      await tester.tap(find.text('Journal'));
      await tester.pumpAndSettle();
      expect(find.text('Brain dump'), findsOneWidget);

      // Hiding all 4 modules keeps Today & Center Dock safe
      for (final m in StrataModule.values) {
        await viewModel.toggleModule(m, false);
      }
      await tester.pumpAndSettle();
      expect(find.byType(StrataCenterDock), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('All pillars are hidden'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('All pillars are hidden'), findsOneWidget);
    },
  );
}
