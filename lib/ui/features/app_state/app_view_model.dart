import 'package:flutter/foundation.dart';

import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/update_repository.dart';
import '../../../domain/models/app_release.dart';
import '../../../domain/models/app_settings.dart';
import '../../../domain/models/strata_module.dart';
import '../../core/theme/strata_themes.dart';

enum UpdateStatus {
  idle,
  checking,
  upToDate,
  available,
  downloading,
  needsInstallPermission,
  readyToInstall,
  error,
}

class AppViewModel extends ChangeNotifier {
  AppViewModel({
    required SettingsRepository settingsRepository,
    required this._updateRepository,
  })  : _settingsRepository = settingsRepository,
        _settings = settingsRepository.load();

  final SettingsRepository _settingsRepository;
  final UpdateRepository _updateRepository;

  AppSettings _settings;
  AppSettings get settings => _settings;

  StrataThemePreset get activeTheme => resolveStrataTheme(_settings.themeId);

  String _currentVersion = '0.1.0';
  String get currentVersion => _currentVersion;

  UpdateStatus _updateStatus = UpdateStatus.idle;
  UpdateStatus get updateStatus => _updateStatus;

  AppRelease? _availableRelease;
  AppRelease? get availableRelease => _availableRelease;

  double _downloadProgress = 0;
  double get downloadProgress => _downloadProgress;

  String? _downloadedApkPath;
  String? _updateError;
  String? get updateError => _updateError;

  Future<void> initialize() async {
    _currentVersion = await _updateRepository.getCurrentVersion();
    notifyListeners();
    if (_settings.checkUpdatesOnLaunch && _settings.hasCompletedOnboarding) {
      await checkForUpdates(silent: true);
    }
  }

  Future<void> setTheme(String themeId) async {
    if (_settings.themeId == themeId) return;
    _settings = _settings.copyWith(themeId: themeId);
    notifyListeners();
    await _settingsRepository.save(_settings);
  }

  Future<void> toggleModule(StrataModule module, bool enabled) async {
    final next = Set<StrataModule>.from(_settings.enabledModules);
    if (enabled) {
      next.add(module);
    } else {
      next.remove(module);
    }
    _settings = _settings.copyWith(enabledModules: next);
    notifyListeners();
    await _settingsRepository.save(_settings);
  }

  Future<void> updatePreferences({
    String? displayName,
    bool? useMetricUnits,
    String? currencyCode,
    int? dailyScreenTimeGoalMinutes,
    bool? checkUpdatesOnLaunch,
  }) async {
    _settings = _settings.copyWith(
      displayName: displayName,
      useMetricUnits: useMetricUnits,
      currencyCode: currencyCode,
      dailyScreenTimeGoalMinutes: dailyScreenTimeGoalMinutes,
      checkUpdatesOnLaunch: checkUpdatesOnLaunch,
    );
    notifyListeners();
    await _settingsRepository.save(_settings);
  }

  Future<void> completeOnboarding({
    required String displayName,
    required String themeId,
    required Set<StrataModule> enabledModules,
    required bool useMetricUnits,
    required String currencyCode,
    required int dailyScreenTimeGoalMinutes,
  }) async {
    _settings = _settings.copyWith(
      displayName: displayName.trim(),
      hasCompletedOnboarding: true,
      themeId: themeId,
      enabledModules: enabledModules,
      useMetricUnits: useMetricUnits,
      currencyCode: currencyCode,
      dailyScreenTimeGoalMinutes: dailyScreenTimeGoalMinutes,
    );
    notifyListeners();
    await _settingsRepository.save(_settings);
  }

  Future<void> resetOnboarding() async {
    _settings = _settings.copyWith(hasCompletedOnboarding: false);
    notifyListeners();
    await _settingsRepository.save(_settings);
  }

  Future<void> checkForUpdates({bool silent = false}) async {
    if (_updateStatus == UpdateStatus.checking ||
        _updateStatus == UpdateStatus.downloading) {
      return;
    }

    _updateError = null;
    if (!silent) {
      _updateStatus = UpdateStatus.checking;
      notifyListeners();
    }

    try {
      final result = await _updateRepository.checkForUpdates();
      _currentVersion = result.currentVersion;
      if (result.hasUpdate && result.latestRelease != null) {
        _availableRelease = result.latestRelease;
        _updateStatus = UpdateStatus.available;
        _downloadedApkPath = null;
      } else {
        _availableRelease = null;
        _updateStatus = silent ? UpdateStatus.idle : UpdateStatus.upToDate;
      }
    } catch (e) {
      if (silent) {
        _updateStatus = UpdateStatus.idle;
      } else {
        _updateStatus = UpdateStatus.error;
        _updateError = 'Could not reach GitHub right now. Try again when online.';
      }
    }
    notifyListeners();
  }

  Future<void> downloadAndInstallUpdate() async {
    final release = _availableRelease;
    if (release == null) return;

    _updateError = null;

    if (_downloadedApkPath == null) {
      _updateStatus = UpdateStatus.downloading;
      _downloadProgress = 0;
      notifyListeners();
      try {
        final path = await _updateRepository.downloadApk(
          release,
          onProgress: (progress) {
            _downloadProgress = progress;
            notifyListeners();
          },
        );
        _downloadedApkPath = path;
        _updateStatus = UpdateStatus.readyToInstall;
        notifyListeners();
      } catch (e) {
        _updateStatus = UpdateStatus.error;
        _updateError = 'Download failed. Please check your connection and try again.';
        notifyListeners();
        return;
      }
    }

    try {
      final canInstall = await _updateRepository.canInstallPackages();
      if (!canInstall) {
        _updateStatus = UpdateStatus.needsInstallPermission;
        notifyListeners();
        return;
      }
      await _updateRepository.installApk(_downloadedApkPath!);
      _updateStatus = UpdateStatus.readyToInstall;
    } catch (e) {
      _updateStatus = UpdateStatus.error;
      _updateError = 'Could not start the Android installer. Tap to try again.';
    }
    notifyListeners();
  }

  Future<void> openInstallPermissionSettings() async {
    await _updateRepository.openInstallPermissionSettings();
  }
}
