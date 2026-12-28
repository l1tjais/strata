import 'package:package_info_plus/package_info_plus.dart';

import '../../domain/models/app_release.dart';
import '../services/android_updater_channel.dart';
import '../services/github_update_service.dart';

class UpdateCheckResult {
  const UpdateCheckResult({
    required this.currentVersion,
    this.latestRelease,
  });

  final String currentVersion;
  final AppRelease? latestRelease;

  bool get hasUpdate {
    final latest = latestRelease;
    if (latest == null) return false;
    return compareSemanticVersions(latest.version, currentVersion) > 0;
  }
}

class UpdateRepository {
  UpdateRepository({
    GitHubUpdateService? gitHubService,
    AndroidUpdaterChannel? installerChannel,
  })  : _gitHubService = gitHubService ?? GitHubUpdateService(),
        _installerChannel = installerChannel ?? const AndroidUpdaterChannel();

  final GitHubUpdateService _gitHubService;
  final AndroidUpdaterChannel _installerChannel;

  Future<String> getCurrentVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (info.version.trim().isNotEmpty) return info.version.trim();
    } catch (_) {
      // Fallback for test environments without platform channels.
    }
    return '0.1.0';
  }

  Future<UpdateCheckResult> checkForUpdates() async {
    final currentVersion = await getCurrentVersion();
    final latest = await _gitHubService.fetchLatestRelease();
    return UpdateCheckResult(
      currentVersion: currentVersion,
      latestRelease: latest,
    );
  }

  Future<String> downloadApk(
    AppRelease release, {
    required void Function(double progress) onProgress,
  }) {
    return _gitHubService.downloadApk(release, onProgress: onProgress);
  }

  Future<bool> canInstallPackages() => _installerChannel.canInstallPackages();

  Future<void> openInstallPermissionSettings() =>
      _installerChannel.openInstallPermissionSettings();

  Future<void> installApk(String path) => _installerChannel.installApk(path);
}
