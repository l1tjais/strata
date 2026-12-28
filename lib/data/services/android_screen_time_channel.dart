import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/models/mind_models.dart';

class AndroidScreenTimeChannel {
  const AndroidScreenTimeChannel();

  static const _channel = MethodChannel('dev.strata.strata/screen_time');

  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> hasUsageAccess() async {
    if (!isSupported) return false;
    try {
      return await _channel
              .invokeMethod<bool>('hasUsageAccess')
              .timeout(const Duration(seconds: 3)) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<void> openUsageAccessSettings() async {
    if (!isSupported) return;
    try {
      await _channel.invokeMethod<bool>('openUsageAccessSettings');
    } catch (_) {
      // Ignore gracefully on unsupported builds.
    }
  }

  Future<ScreenTimeSummary> getUsageSummary() async {
    if (!isSupported) return const ScreenTimeSummary.unavailable();
    try {
      final raw = await _channel
          .invokeMethod<Map<dynamic, dynamic>>('getUsageSummary')
          .timeout(const Duration(seconds: 3));
      if (raw == null) return const ScreenTimeSummary.unavailable();
      return ScreenTimeSummary.fromPlatformMap(raw);
    } catch (_) {
      return const ScreenTimeSummary.unavailable();
    }
  }
}
