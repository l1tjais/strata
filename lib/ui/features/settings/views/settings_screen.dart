import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/app_settings.dart';
import '../../../../domain/models/strata_module.dart';
import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/strata_card.dart';
import '../../../core/widgets/strata_horizon_logo.dart';
import '../../../core/widgets/update_sheet.dart';
import '../../app_state/app_view_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  Future<void> _editName(BuildContext context) async {
    final controller =
        TextEditingController(text: viewModel.settings.displayName);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your name'),
        content: ShadInput(
          controller: controller,
          autofocus: true,
          placeholder: const Text('First name'),
        ),
        actions: [
          ShadButton.ghost(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ShadButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) {
      await viewModel.updatePreferences(displayName: result);
    }
  }

  Future<void> _editCurrency(BuildContext context) async {
    final current = viewModel.settings.currencyCode;
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          children: [
            Text(
              'Default currency',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            for (final code in kSupportedCurrencies)
              ListTile(
                title: Text(code),
                trailing: code == current
                    ? Icon(
                        LucideIcons.check,
                        size: 18,
                        color: ShadTheme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () => Navigator.of(context).pop(code),
              ),
          ],
        ),
      ),
    );
    if (picked != null) {
      await viewModel.updatePreferences(currencyCode: picked);
    }
  }

  Future<void> _editScreenTimeGoal(BuildContext context) async {
    var minutes = viewModel.settings.dailyScreenTimeGoalMinutes;
    final saved = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final h = minutes ~/ 60;
          final m = minutes % 60;
          final label = h == 0
              ? '${m}m / day'
              : m == 0
                  ? '${h}h / day'
                  : '${h}h ${m}m / day';
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily phone goal',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: context.strataPalette.mind,
                        ),
                  ),
                  Slider(
                    value: minutes.toDouble(),
                    min: 30,
                    max: 360,
                    divisions: 22,
                    onChanged: (value) =>
                        setModalState(() => minutes = value.round()),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ShadButton(
                      onPressed: () => Navigator.of(context).pop(minutes),
                      child: const Text('Save Goal'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (saved != null) {
      await viewModel.updatePreferences(dailyScreenTimeGoalMinutes: saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final cs = ShadTheme.of(context).colorScheme;
        final theme = Theme.of(context);
        final palette = context.strataPalette;
        final settings = viewModel.settings;
        final activeTheme = viewModel.activeTheme;

        final updateSubtitle = switch (viewModel.updateStatus) {
          UpdateStatus.checking => 'Checking GitHub Releases…',
          UpdateStatus.upToDate => 'Up to date (v${viewModel.currentVersion}).',
          UpdateStatus.available =>
            'New version ${viewModel.availableRelease?.tagName ?? ''} available!',
          UpdateStatus.downloading =>
            'Downloading… ${(viewModel.downloadProgress * 100).round()}%',
          UpdateStatus.needsInstallPermission =>
            'Tap to allow installing updates.',
          UpdateStatus.readyToInstall => 'Downloaded and ready to install.',
          UpdateStatus.error =>
            viewModel.updateError ?? 'Could not check for updates.',
          UpdateStatus.idle => 'Current version: v${viewModel.currentVersion}',
        };

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
            children: [
              StrataCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const StrataHorizonLogo(size: 46),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('Strata', style: theme.textTheme.titleMedium),
                              const SizedBox(width: 8),
                              ShadBadge.secondary(
                                child: Text('v${viewModel.currentVersion}'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${isNightTime(DateTime.now()) ? "Sunset" : "Sunrise"} emblem · shadcn/ui',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text('APPEARANCE', style: theme.textTheme.labelSmall),
              const SizedBox(height: 8),
              StrataCard(
                onTap: () => context.push('/settings/themes'),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: activeTheme.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: cs.primary, width: 1.8),
                      ),
                      child: Center(
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: cs.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Theme Studio',
                              style: theme.textTheme.titleMedium),
                          Text(
                            '${activeTheme.name} · ${strataThemes.length} shadcn + Flexdots themes',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      LucideIcons.chevronRight,
                      size: 18,
                      color: cs.mutedForeground,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('CORE PILLARS', style: theme.textTheme.labelSmall),
              const SizedBox(height: 8),
              StrataCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < StrataModule.values.length; i++) ...[
                      _ShadSwitchRow(
                        icon: StrataModule.values[i].icon,
                        iconColor:
                            palette.colorForPillar(StrataModule.values[i].id),
                        title: StrataModule.values[i].title,
                        subtitle: StrataModule.values[i].subtitle,
                        value: settings.enabledModules
                            .contains(StrataModule.values[i]),
                        onChanged: (enabled) => viewModel.toggleModule(
                          StrataModule.values[i],
                          enabled,
                        ),
                      ),
                      if (i < StrataModule.values.length - 1)
                        Divider(height: 1, color: cs.border),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('MINI-MODULES (PLANNED)', style: theme.textTheme.labelSmall),
              const SizedBox(height: 8),
              StrataCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < kPlannedMiniModules.length; i++) ...[
                      _ShadSwitchRow(
                        icon: kPlannedMiniModules[i].icon,
                        iconColor: cs.mutedForeground,
                        title: kPlannedMiniModules[i].title,
                        subtitle: kPlannedMiniModules[i].subtitle,
                        value: settings.enabledMiniModules
                            .contains(kPlannedMiniModules[i].id),
                        onChanged: (enabled) => viewModel.toggleMiniModule(
                          kPlannedMiniModules[i].id,
                          enabled,
                        ),
                      ),
                      if (i < kPlannedMiniModules.length - 1)
                        Divider(height: 1, color: cs.border),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('PREFERENCES & PRIVACY', style: theme.textTheme.labelSmall),
              const SizedBox(height: 8),
              StrataCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _SettingsNavRow(
                      icon: LucideIcons.lightbulb,
                      title: 'What Strata Knows',
                      subtitle:
                          '${viewModel.memories.length} editable on-device insights',
                      onTap: () => context.push('/memory'),
                    ),
                    Divider(height: 1, color: cs.border),
                    _SettingsNavRow(
                      icon: LucideIcons.user,
                      title: 'Name',
                      subtitle: settings.displayName.isEmpty
                          ? 'Not set'
                          : settings.displayName,
                      onTap: () => _editName(context),
                    ),
                    Divider(height: 1, color: cs.border),
                    _ShadSwitchRow(
                      icon: LucideIcons.ruler,
                      iconColor: cs.mutedForeground,
                      title: 'Metric units',
                      subtitle: settings.unitSummary,
                      value: settings.useMetricUnits,
                      onChanged: (value) =>
                          viewModel.updatePreferences(useMetricUnits: value),
                    ),
                    Divider(height: 1, color: cs.border),
                    _SettingsNavRow(
                      icon: LucideIcons.coins,
                      title: 'Currency',
                      subtitle: settings.currencyCode,
                      onTap: () => _editCurrency(context),
                    ),
                    Divider(height: 1, color: cs.border),
                    _SettingsNavRow(
                      icon: LucideIcons.hourglass,
                      title: 'Phone goal',
                      subtitle: settings.formattedScreenTimeGoal,
                      onTap: () => _editScreenTimeGoal(context),
                    ),
                    Divider(height: 1, color: cs.border),
                    _SettingsNavRow(
                      icon: LucideIcons.shieldCheck,
                      title: 'Android Usage Access',
                      subtitle: viewModel.screenTime.hasPermission
                          ? 'Connected · live screen time active'
                          : 'Tap to connect local phone usage tracking',
                      onTap: () => viewModel.openUsageAccessSettings(),
                    ),
                    Divider(height: 1, color: cs.border),
                    _ShadSwitchRow(
                      icon: LucideIcons.scanBarcode,
                      iconColor: cs.mutedForeground,
                      title: 'Online food lookup',
                      subtitle:
                          'Allow Open Food Facts barcode search when online.',
                      value: settings.onlineFoodLookupEnabled,
                      onChanged: (value) => viewModel.updatePreferences(
                        onlineFoodLookupEnabled: value,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('FEEDBACK & UPDATES', style: theme.textTheme.labelSmall),
              const SizedBox(height: 8),
              StrataCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _SettingsNavRow(
                      icon: LucideIcons.notebookPen,
                      title: 'Wishlist & Bugs scratchpad',
                      subtitle:
                          '${viewModel.scratchpadNotes.length} notes saved locally',
                      onTap: () => context.push('/settings/scratchpad'),
                    ),
                    Divider(height: 1, color: cs.border),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.download,
                            size: 18,
                            color: viewModel.availableRelease != null
                                ? cs.primary
                                : cs.mutedForeground,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Strata v${viewModel.currentVersion}',
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  updateSubtitle,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (viewModel.availableRelease != null)
                            ShadButton(
                              size: ShadButtonSize.sm,
                              onPressed: () =>
                                  showUpdateSheet(context, viewModel),
                              child: const Text('Update'),
                            )
                          else
                            ShadButton.outline(
                              size: ShadButtonSize.sm,
                              enabled: viewModel.updateStatus !=
                                  UpdateStatus.checking,
                              onPressed: () async {
                                await viewModel.checkForUpdates();
                                if (context.mounted &&
                                    viewModel.availableRelease != null) {
                                  await showUpdateSheet(context, viewModel);
                                }
                              },
                              child: const Text('Check'),
                            ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: cs.border),
                    _ShadSwitchRow(
                      icon: LucideIcons.refreshCw,
                      iconColor: cs.mutedForeground,
                      title: 'Check on launch',
                      subtitle: 'Checks GitHub Releases silently on startup.',
                      value: settings.checkUpdatesOnLaunch,
                      onChanged: (value) => viewModel.updatePreferences(
                        checkUpdatesOnLaunch: value,
                      ),
                    ),
                    Divider(height: 1, color: cs.border),
                    _SettingsNavRow(
                      icon: LucideIcons.rotateCcw,
                      title: 'Replay first-time setup',
                      onTap: () => viewModel.resetOnboarding(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ShadSwitchRow extends StatelessWidget {
  const _ShadSwitchRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 1),
                  Text(subtitle, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ShadSwitch(
              value: value,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsNavRow extends StatelessWidget {
  const _SettingsNavRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 18, color: cs.mutedForeground),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  if (subtitle != null) ...[
                    const SizedBox(height: 1),
                    Text(subtitle!, style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: 16,
              color: cs.mutedForeground,
            ),
          ],
        ),
      ),
    );
  }
}
