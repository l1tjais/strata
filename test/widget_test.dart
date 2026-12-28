import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strata/app.dart';
import 'package:strata/data/repositories/life_data_repository.dart';
import 'package:strata/data/repositories/settings_repository.dart';
import 'package:strata/data/repositories/update_repository.dart';
import 'package:strata/data/services/preferences_service.dart';
import 'package:strata/domain/models/strata_module.dart';
import 'package:strata/ui/core/widgets/strata_center_dock.dart';
import 'package:strata/ui/features/app_state/app_view_model.dart';

class _FakeUpdateRepository extends UpdateRepository {
  @override
  Future<String> getCurrentVersion() async => '0.2.0';

  @override
  Future<UpdateCheckResult> checkForUpdates() async {
    return const UpdateCheckResult(currentVersion: '0.2.0');
  }
}

void main() {
  testWidgets(
    '6-step onboarding completes to Today with Center Dock, Quick Capture saves locally, and hiding all modules never crashes',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesService.create();
      final viewModel = AppViewModel(
        settingsRepository: SettingsRepository(prefs),
        updateRepository: _FakeUpdateRepository(),
        lifeDataRepository: LifeDataRepository(),
      );
      await viewModel.initialize();

      await tester.pumpWidget(StrataApp(viewModel: viewModel));
      await tester.pumpAndSettle();

      // Step 1: Welcome
      await tester.enterText(find.byType(TextField), 'Andrei');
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

      // Step 5: Theme
      await tester.tap(find.text('Graphite Vivid'));
      await tester.pumpAndSettle();
      expect(viewModel.settings.themeId, 'graphite_vivid');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 6: Summary -> Enter Today
      expect(find.text('Ready, Andrei'), findsOneWidget);
      await tester.tap(find.text('Enter Today'));
      await tester.pumpAndSettle();

      // Center Dock is rendered
      expect(find.byType(StrataCenterDock), findsOneWidget);

      // Open Center + Quick Capture, pick sample chip, save
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('45 lei Lidl'));
      await tester.pumpAndSettle();
      expect(find.text('Rule matched → Groceries'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(viewModel.recentCaptures.length, 1);

      // Dismiss the confirmation SnackBar so it doesn't sit over the energy row
      final messenger = ScaffoldMessenger.of(
        tester.element(find.byType(StrataCenterDock)),
      );
      messenger.hideCurrentSnackBar();
      await tester.pumpAndSettle();

      // Energy pill updates cleanly
      await tester.scrollUntilVisible(
        find.text('High'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('High'));
      await tester.pumpAndSettle();
      expect(viewModel.currentEnergy, 'High');

      // Hiding all 4 modules keeps Today and Center Dock working cleanly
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
