import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/update_repository.dart';
import 'data/services/local_database_service.dart';
import 'data/services/preferences_service.dart';
import 'ui/features/app_state/app_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferencesService = await PreferencesService.create();
  final databaseService = LocalDatabaseService();
  try {
    await databaseService.initialize();
  } catch (_) {
    // Allow app startup even if SQLite initialization fails unexpectedly.
  }

  final settingsRepository = SettingsRepository(preferencesService);
  final updateRepository = UpdateRepository();
  final viewModel = AppViewModel(
    settingsRepository: settingsRepository,
    updateRepository: updateRepository,
  );

  runApp(StrataApp(viewModel: viewModel));

  // Non-blocking startup metadata & silent GitHub release check.
  await viewModel.initialize();
}
