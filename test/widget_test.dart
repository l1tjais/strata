import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strata/app.dart';
import 'package:strata/data/repositories/settings_repository.dart';
import 'package:strata/data/repositories/update_repository.dart';
import 'package:strata/data/services/preferences_service.dart';
import 'package:strata/domain/models/strata_module.dart';
import 'package:strata/ui/features/app_state/app_view_model.dart';

class _FakeUpdateRepository extends UpdateRepository {
  @override
  Future<String> getCurrentVersion() async => '0.1.0';

  @override
  Future<UpdateCheckResult> checkForUpdates() async {
    return const UpdateCheckResult(currentVersion: '0.1.0');
  }
}

void main() {
  testWidgets(
    'onboarding completes to Today, theme switches live, and hiding all modules never crashes NavigationBar',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesService.create();
      final settingsRepo = SettingsRepository(prefs);
      final viewModel = AppViewModel(
        settingsRepository: settingsRepo,
        updateRepository: _FakeUpdateRepository(),
      );

      await tester.pumpWidget(StrataApp(viewModel: viewModel));
      await tester.pumpAndSettle();

      // Step 1: Welcome
      expect(find.text('Continue'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Andrei');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 2: Live theme picker
      expect(find.text('Pick your atmosphere'), findsOneWidget);
      await tester.tap(find.text('Warm Paper'));
      await tester.pumpAndSettle();
      expect(viewModel.settings.themeId, 'warm_paper');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 3: Modules
      expect(find.text('Keep only what helps'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 4: Preferences
      expect(find.text('Everyday defaults'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 5: Summary -> Enter Strata
      expect(find.text('Welcome, Andrei.'), findsOneWidget);
      await tester.tap(find.text('Enter Strata'));
      await tester.pumpAndSettle();

      // Today dashboard with NavigationBar showing Today + 4 modules
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Focus & Plans'), findsOneWidget);

      // Hide one module and verify it disappears from NavigationBar
      await viewModel.toggleModule(StrataModule.people, false);
      await tester.pumpAndSettle();
      expect(find.text('People'), findsNothing);

      // Hide remaining modules and verify no NavigationBar crash occurs
      await viewModel.toggleModule(StrataModule.focus, false);
      await viewModel.toggleModule(StrataModule.health, false);
      await viewModel.toggleModule(StrataModule.money, false);
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('All optional modules are hidden'), findsOneWidget);
    },
  );
}
