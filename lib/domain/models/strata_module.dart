import 'package:material_ui/material_ui.dart';

enum StrataModule {
  mind(
    id: 'mind',
    title: 'Mind',
    shortLabel: 'Mind',
    subtitle: 'Screen-time, focus, habits, plans & journal',
    routePath: '/mind',
    icon: Icons.schedule_rounded,
    selectedIcon: Icons.schedule_rounded,
  ),
  body(
    id: 'body',
    title: 'Body',
    shortLabel: 'Body',
    subtitle: 'Weight trend, Adaptive TDEE, meals & workouts',
    routePath: '/body',
    icon: Icons.show_chart_rounded,
    selectedIcon: Icons.show_chart_rounded,
  ),
  money(
    id: 'money',
    title: 'Money',
    shortLabel: 'Money',
    subtitle: 'Revolut, BT Pay, Cash, rules & cash-flow',
    routePath: '/money',
    icon: Icons.account_balance_wallet_outlined,
    selectedIcon: Icons.account_balance_wallet_rounded,
  ),
  relationships(
    id: 'relationships',
    title: 'Relationships',
    shortLabel: 'People',
    subtitle: 'Circles, warmth rings, memories & dates',
    routePath: '/relationships',
    icon: Icons.people_outline_rounded,
    selectedIcon: Icons.people_rounded,
  );

  const StrataModule({
    required this.id,
    required this.title,
    required this.shortLabel,
    required this.subtitle,
    required this.routePath,
    required this.icon,
    required this.selectedIcon,
  });

  final String id;
  final String title;
  final String shortLabel;
  final String subtitle;
  final String routePath;
  final IconData icon;
  final IconData selectedIcon;

  /// Resolves a module ID, seamlessly migrating v0.1.0 IDs (`focus`, `health`,
  /// `people`) to v0.2.0 (`mind`, `body`, `relationships`).
  static StrataModule? fromId(String id) {
    final normalized = switch (id) {
      'focus' => 'mind',
      'health' => 'body',
      'people' => 'relationships',
      _ => id,
    };
    for (final module in StrataModule.values) {
      if (module.id == normalized) return module;
    }
    return null;
  }
}

class MiniModuleInfo {
  const MiniModuleInfo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
}

const List<MiniModuleInfo> kPlannedMiniModules = [
  MiniModuleInfo(
    id: 'sleep',
    title: 'Sleep & Wind-Down',
    subtitle: 'Bedtime tracking linked to daily energy & focus',
    icon: Icons.bedtime_outlined,
  ),
  MiniModuleInfo(
    id: 'workouts',
    title: 'Workouts & Movement',
    subtitle: 'Simple gym & walk logging tied to Body',
    icon: Icons.fitness_center_rounded,
  ),
  MiniModuleInfo(
    id: 'supplements',
    title: 'Supplements & Hydration',
    subtitle: 'Gentle daily water, meds & supplement nudges',
    icon: Icons.water_drop_outlined,
  ),
  MiniModuleInfo(
    id: 'home',
    title: 'Home & Maintenance',
    subtitle: 'Car, rent, chores & upkeep reminders',
    icon: Icons.home_outlined,
  ),
];
