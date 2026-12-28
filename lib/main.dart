import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/repositories/life_data_repository.dart';
import 'data/repositories/mind_repository.dart';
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
    // Allow app startup gracefully if SQLite fails unexpectedly.
  }

  final settingsRepository = SettingsRepository(preferencesService);
  final lifeDataRepository = LifeDataRepository(databaseService: databaseService);
  final mindRepository = MindRepository(databaseService: databaseService);
  final updateRepository = UpdateRepository();

  final viewModel = AppViewModel(
    settingsRepository: settingsRepository,
    updateRepository: updateRepository,
    lifeDataRepository: lifeDataRepository,
    mindRepository: mindRepository,
  );

  runApp(StrataApp(viewModel: viewModel));

  await viewModel.initialize();
}
