import 'package:material_ui/material_ui.dart';

enum StrataModule {
  focus(
    id: 'focus',
    title: 'Focus & Plans',
    shortLabel: 'Focus',
    subtitle: 'Screen-time budget, daily priorities, and long-term progress.',
    routePath: '/focus',
    icon: Icons.center_focus_weak_outlined,
    selectedIcon: Icons.center_focus_strong_rounded,
  ),
  health(
    id: 'health',
    title: 'Health & Weight',
    shortLabel: 'Health',
    subtitle: 'Weight trend, Adaptive TDEE, fast food logging, and maintenance.',
    routePath: '/health',
    icon: Icons.monitor_weight_outlined,
    selectedIcon: Icons.monitor_weight_rounded,
  ),
  money(
    id: 'money',
    title: 'Money & Flow',
    shortLabel: 'Money',
    subtitle: 'Rules engine, recurring bills, cash-flow forecast, and net worth.',
    routePath: '/money',
    icon: Icons.account_balance_wallet_outlined,
    selectedIcon: Icons.account_balance_wallet_rounded,
  ),
  people(
    id: 'people',
    title: 'People & Bonds',
    shortLabel: 'People',
    subtitle: 'Inner circle, gentle check-ins, birthdays, and meaningful notes.',
    routePath: '/people',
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

  static StrataModule? fromId(String id) {
    for (final module in StrataModule.values) {
      if (module.id == id) return module;
    }
    return null;
  }
}
