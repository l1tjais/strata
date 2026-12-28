import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/strata_module.dart';
import '../../../core/widgets/strata_card.dart';
import '../../../core/widgets/update_sheet.dart';
import '../../app_state/app_view_model.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  String _greeting() {
    final hour = DateTime.now().hour;
    final prefix = hour < 12
        ? 'Good morning'
        : hour < 18
            ? 'Good afternoon'
            : 'Good evening';
    final name = viewModel.settings.displayName.trim();
    return name.isEmpty ? prefix : '$prefix, $name';
  }

  void _showQuickActionPreview(BuildContext context, String title, String detail) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final theme = Theme.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(detail, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Got it'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final settings = viewModel.settings;
        final enabledModules = settings.orderedEnabledModules;
        final dateLabel = DateFormat('EEEE, d MMMM').format(DateTime.now());
        final hasUpdate = viewModel.availableRelease != null &&
            (viewModel.updateStatus == UpdateStatus.available ||
                viewModel.updateStatus == UpdateStatus.downloading ||
                viewModel.updateStatus == UpdateStatus.readyToInstall ||
                viewModel.updateStatus == UpdateStatus.needsInstallPermission);

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dateLabel.toUpperCase(),
                            style: theme.textTheme.labelSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(_greeting(), style: theme.textTheme.headlineMedium),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Settings',
                      onPressed: () => context.push('/settings'),
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: scheme.outline),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.spa_outlined,
                          size: 15,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'In, oriented, back to real life.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (hasUpdate) ...[
                  const SizedBox(height: 18),
                  StrataCard(
                    onTap: () => showUpdateSheet(context, viewModel),
                    borderColor: scheme.primary.withValues(alpha: 0.6),
                    backgroundColor: scheme.primary.withValues(alpha: 0.1),
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(
                          Icons.system_update_rounded,
                          color: scheme.primary,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Update ${viewModel.availableRelease!.tagName} ready',
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Tap to see what\'s new and install in one tap.',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: scheme.primary),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                StrataCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.hourglass_empty_rounded,
                            size: 18,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'SCREEN-TIME & PRESENCE',
                            style: theme.textTheme.labelSmall,
                          ),
                          const Spacer(),
                          Text(
                            'Placeholder',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        settings.formattedScreenTimeGoal,
                        style: theme.textTheme.displaySmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Your daily intention. Live Android usage tracking and calm exit nudges will connect here next.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (enabledModules.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text('QUICK ACTIONS', style: theme.textTheme.labelSmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      if (settings.enabledModules.contains(StrataModule.focus))
                        _QuickChip(
                          icon: Icons.add_task_rounded,
                          label: 'Top priority',
                          onTap: () => _showQuickActionPreview(
                            context,
                            'Add today\'s priority',
                            'Fast 1-tap priority entry arrives with the Focus & Plans module.',
                          ),
                        ),
                      if (settings.enabledModules.contains(StrataModule.health))
                        _QuickChip(
                          icon: Icons.monitor_weight_outlined,
                          label: 'Log weight',
                          onTap: () => _showQuickActionPreview(
                            context,
                            'Quick weight check-in',
                            'Log your daily scale reading in seconds — your smoothed trend line updates automatically.',
                          ),
                        ),
                      if (settings.enabledModules.contains(StrataModule.health))
                        _QuickChip(
                          icon: Icons.qr_code_scanner_rounded,
                          label: 'Quick meal',
                          onTap: () => _showQuickActionPreview(
                            context,
                            'Frictionless food log',
                            'Barcode scan, verified g/ml entries, saved recipes, and quick-add calories will live right here.',
                          ),
                        ),
                      if (settings.enabledModules.contains(StrataModule.money))
                        _QuickChip(
                          icon: Icons.receipt_long_outlined,
                          label: 'Log expense',
                          onTap: () => _showQuickActionPreview(
                            context,
                            'Fast transaction entry',
                            'Manual entry plus bank CSV import and Android notification auto-capture are planned here.',
                          ),
                        ),
                      if (settings.enabledModules.contains(StrataModule.people))
                        _QuickChip(
                          icon: Icons.chat_bubble_outline_rounded,
                          label: 'Check in',
                          onTap: () => _showQuickActionPreview(
                            context,
                            'Log a connection',
                            'A gentle tap to remember when you last spoke with someone who matters.',
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 26),
                Row(
                  children: [
                    Text('YOUR PILLARS', style: theme.textTheme.labelSmall),
                    const Spacer(),
                    Text(
                      'v${viewModel.currentVersion}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (enabledModules.isEmpty)
                  StrataCard(
                    onTap: () => context.push('/settings'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'All optional modules are hidden',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tap to turn on Focus, Health, Money, or People whenever you\'re ready.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  )
                else
                  for (var i = 0; i < enabledModules.length; i++) ...[
                    _PillarCard(
                      module: enabledModules[i],
                      onTap: () => context.go(enabledModules[i].routePath),
                    ),
                    if (i < enabledModules.length - 1) const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outline),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: scheme.primary),
              const SizedBox(width: 8),
              Text(label, style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillarCard extends StatelessWidget {
  const _PillarCard({required this.module, required this.onTap});

  final StrataModule module;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return StrataCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(module.icon, color: scheme.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(module.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 3),
                Text(module.subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
