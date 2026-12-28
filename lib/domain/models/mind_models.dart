class HabitItem {
  const HabitItem({
    required this.id,
    required this.title,
    required this.timeGroup,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String timeGroup; // 'Morning' | 'Daytime' | 'Evening'
  final DateTime createdAt;
}

class FocusSessionRecord {
  const FocusSessionRecord({
    required this.id,
    required this.dayKey,
    required this.label,
    required this.durationMinutes,
    required this.completedAt,
  });

  final String id;
  final String dayKey;
  final String label;
  final int durationMinutes;
  final DateTime completedAt;
}

class ScreenLogEntry {
  const ScreenLogEntry({
    required this.id,
    required this.dayKey,
    required this.source,
    required this.minutes,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String dayKey;
  final String source; // 'PC' | 'TV' | 'Tablet' | 'Console'
  final int minutes;
  final String note;
  final DateTime createdAt;
}

class RealLifeIdea {
  const RealLifeIdea({
    required this.id,
    required this.bucket,
    required this.title,
    required this.subtitle,
  });

  final String id;
  final String bucket; // '2m' | '15m' | '1h'
  final String title;
  final String subtitle;
}

class LifeGoal {
  const LifeGoal({
    required this.id,
    required this.tier,
    required this.title,
    required this.progress,
    required this.isDone,
    required this.createdAt,
  });

  final String id;
  final String tier; // 'Vision' | 'Quarter' | 'Active'
  final String title;
  final double progress;
  final bool isDone;
  final DateTime createdAt;

  LifeGoal copyWith({
    String? tier,
    String? title,
    double? progress,
    bool? isDone,
  }) {
    return LifeGoal(
      id: id,
      tier: tier ?? this.tier,
      title: title ?? this.title,
      progress: progress ?? this.progress,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt,
    );
  }
}

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.dayKey,
    required this.energy,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String dayKey;
  final String energy;
  final String body;
  final DateTime createdAt;
}

class AppUsageItem {
  const AppUsageItem({
    required this.packageName,
    required this.appName,
    required this.minutes,
  });

  final String packageName;
  final String appName;
  final int minutes;
}

class ScreenTimeSummary {
  const ScreenTimeSummary({
    required this.hasPermission,
    this.todayPhoneMinutes = 0,
    this.shortFormMinutes = 0,
    this.dailyPhoneMinutes7d = const [0, 0, 0, 0, 0, 0, 0],
    this.topApps = const [],
  });

  const ScreenTimeSummary.unavailable()
      : hasPermission = false,
        todayPhoneMinutes = 0,
        shortFormMinutes = 0,
        dailyPhoneMinutes7d = const [0, 0, 0, 0, 0, 0, 0],
        topApps = const [];

  final bool hasPermission;
  final int todayPhoneMinutes;
  final int shortFormMinutes;
  final List<int> dailyPhoneMinutes7d;
  final List<AppUsageItem> topApps;

  static ScreenTimeSummary fromPlatformMap(Map<dynamic, dynamic> raw) {
    final hasPerm = raw['hasPermission'] == true;
    if (!hasPerm) return const ScreenTimeSummary.unavailable();

    final rawDaily = raw['dailyMinutes7d'] as List<dynamic>? ?? const [];
    final daily = rawDaily.map((e) => (e as num?)?.toInt() ?? 0).toList();
    while (daily.length < 7) {
      daily.insert(0, 0);
    }

    final rawApps = raw['topApps'] as List<dynamic>? ?? const [];
    final topApps = <AppUsageItem>[];
    for (final item in rawApps) {
      if (item is Map<dynamic, dynamic>) {
        topApps.add(
          AppUsageItem(
            packageName: (item['packageName'] as String? ?? '').trim(),
            appName: (item['appName'] as String? ?? 'App').trim(),
            minutes: (item['minutes'] as num?)?.toInt() ?? 0,
          ),
        );
      }
    }

    return ScreenTimeSummary(
      hasPermission: true,
      todayPhoneMinutes: (raw['todayMinutes'] as num?)?.toInt() ?? 0,
      shortFormMinutes: (raw['shortFormMinutes'] as num?)?.toInt() ?? 0,
      dailyPhoneMinutes7d: List.unmodifiable(daily.take(7)),
      topApps: List.unmodifiable(topApps),
    );
  }
}

/// Computes forgiving rolling momentum across [windowDays] (default 7).
/// Grants 1 automatic Grace Day: missing at most 1 day still counts as 100%.
double computeForgivingFlow(
  Set<String> completedDays,
  DateTime today, {
  int windowDays = 7,
}) {
  if (windowDays <= 0) return 0;
  var completedCount = 0;
  for (var i = 0; i < windowDays; i++) {
    final day = today.subtract(Duration(days: i));
    final key =
        '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    if (completedDays.contains(key)) {
      completedCount += 1;
    }
  }
  final effectiveTarget = windowDays > 1 ? windowDays - 1 : windowDays;
  return (completedCount / effectiveTarget).clamp(0.0, 1.0);
}
