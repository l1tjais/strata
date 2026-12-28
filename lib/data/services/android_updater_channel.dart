import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AndroidUpdaterChannel {
  const AndroidUpdaterChannel();

  static const _channel = MethodChannel('dev.strata.strata/updater');

  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> canInstallPackages() async {
    if (!isSupported) return false;
    final allowed = await _channel.invokeMethod<bool>('canInstallPackages');
    return allowed ?? false;
  }

  Future<void> openInstallPermissionSettings() async {
    if (!isSupported) return;
    await _channel.invokeMethod<bool>('openInstallPermissionSettings');
  }

  Future<void> installApk(String filePath) async {
    if (!isSupported) {
      throw UnsupportedError('Direct APK installation is Android-only.');
    }
    await _channel.invokeMethod<bool>('installApk', {'path': filePath});
  }
}
