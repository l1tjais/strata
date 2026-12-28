import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'First name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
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
                        Icons.check_rounded,
                        color: context.strataPalette.accent,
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
                    child: FilledButton(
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
          UpdateStatus.needsInstallPermission => 'Tap to allow installing updates.',
          UpdateStatus.readyToInstall => 'Downloaded and ready to install.',
          UpdateStatus.error =>
            viewModel.updateError ?? 'Could not check for updates.',
          UpdateStatus.idle => 'Current version: v${viewModel.currentVersion}',
        };

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 36),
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
                          Text('Strata', style: theme.textTheme.titleMedium),
                          Text(
                            'v${viewModel.currentVersion} · ${isNightTime(DateTime.now()) ? "Sunset" : "Sunrise"} emblem',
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
              const SizedBox(height: 10),
              StrataCard(
                onTap: () => context.push('/settings/themes'),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: activeTheme.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: palette.accent, width: 2),
                      ),
                      child: Center(
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: palette.accent,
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
                          Text('Theme Studio', style: theme.textTheme.titleMedium),
                          Text(
                            '${activeTheme.name} · 8 themes + custom accent',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: palette.textSecondary),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text('CORE PILLARS', style: theme.textTheme.labelSmall),
              const SizedBox(height: 8),
              StrataCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < StrataModule.values.length; i++) ...[
                      SwitchListTile(
                        secondary: Icon(
                          StrataModule.values[i].icon,
                          color: palette.colorForPillar(StrataModule.values[i].id),
                        ),
                        title: Text(
                          StrataModule.values[i].title,
                          style: theme.textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          StrataModule.values[i].subtitle,
                          style: theme.textTheme.bodySmall,
                        ),
                        value: settings.enabledModules
                            .contains(StrataModule.values[i]),
                        onChanged: (enabled) => viewModel.toggleModule(
                          StrataModule.values[i],
                          enabled,
                        ),
                      ),
                      if (i < StrataModule.values.length - 1)
                        const Divider(height: 1),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text('MINI-MODULES (PLANNED)', style: theme.textTheme.labelSmall),
              const SizedBox(height: 8),
              StrataCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < kPlannedMiniModules.length; i++) ...[
                      SwitchListTile(
                        secondary: Icon(
                          kPlannedMiniModules[i].icon,
                          color: palette.textSecondary,
                        ),
                        title: Text(
                          kPlannedMiniModules[i].title,
                          style: theme.textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          kPlannedMiniModules[i].subtitle,
                          style: theme.textTheme.bodySmall,
                        ),
                        value: settings.enabledMiniModules
                            .contains(kPlannedMiniModules[i].id),
                        onChanged: (enabled) => viewModel.toggleMiniModule(
                          kPlannedMiniModules[i].id,
                          enabled,
                        ),
                      ),
                      if (i < kPlannedMiniModules.length - 1)
                        const Divider(height: 1),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text('PREFERENCES & PRIVACY', style: theme.textTheme.labelSmall),
              const SizedBox(height: 8),
              StrataCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.lightbulb_outline_rounded),
                      title: Text(
                        'What Strata Knows',
                        style: theme.textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        '${viewModel.memories.length} editable on-device insights',
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push('/memory'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.person_outline_rounded),
                      title: Text('Name', style: theme.textTheme.titleSmall),
                      subtitle: Text(
                        settings.displayName.isEmpty
                            ? 'Not set'
                            : settings.displayName,
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _editName(context),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.straighten_rounded),
                      title: Text('Metric units', style: theme.textTheme.titleSmall),
                      subtitle: Text(
                        settings.unitSummary,
                        style: theme.textTheme.bodySmall,
                      ),
                      value: settings.useMetricUnits,
                      onChanged: (value) =>
                          viewModel.updatePreferences(useMetricUnits: value),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.currency_exchange_rounded),
                      title: Text('Currency', style: theme.textTheme.titleSmall),
                      subtitle: Text(
                        settings.currencyCode,
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _editCurrency(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.hourglass_bottom_rounded),
                      title: Text('Phone goal', style: theme.textTheme.titleSmall),
                      subtitle: Text(
                        settings.formattedScreenTimeGoal,
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _editScreenTimeGoal(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.security_rounded),
                      title: Text(
                        'Android Usage Access',
                        style: theme.textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        viewModel.screenTime.hasPermission
                            ? 'Connected · live screen time active'
                            : 'Tap to connect local phone usage tracking',
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => viewModel.openUsageAccessSettings(),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.qr_code_scanner_rounded),
                      title: Text(
                        'Online food lookup',
                        style: theme.textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        'Allow Open Food Facts barcode search when online.',
                        style: theme.textTheme.bodySmall,
                      ),
                      value: settings.onlineFoodLookupEnabled,
                      onChanged: (value) => viewModel.updatePreferences(
                        onlineFoodLookupEnabled: value,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text('FEEDBACK & UPDATES', style: theme.textTheme.labelSmall),
              const SizedBox(height: 8),
              StrataCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.edit_note_rounded),
                      title: Text(
                        'Wishlist & Bugs scratchpad',
                        style: theme.textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        '${viewModel.scratchpadNotes.length} notes saved locally',
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push('/settings/scratchpad'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.system_update_rounded,
                        color: viewModel.availableRelease != null
                            ? palette.accent
                            : palette.textSecondary,
                      ),
                      title: Text(
                        'Strata v${viewModel.currentVersion}',
                        style: theme.textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        updateSubtitle,
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: viewModel.availableRelease != null
                          ? FilledButton(
                              onPressed: () => showUpdateSheet(context, viewModel),
                              child: const Text('Update'),
                            )
                          : OutlinedButton(
                              onPressed: viewModel.updateStatus ==
                                      UpdateStatus.checking
                                  ? null
                                  : () async {
                                      await viewModel.checkForUpdates();
                                      if (context.mounted &&
                                          viewModel.availableRelease != null) {
                                        await showUpdateSheet(context, viewModel);
                                      }
                                    },
                              child: const Text('Check'),
                            ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.autorenew_rounded),
                      title: Text(
                        'Check on launch',
                        style: theme.textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        'Checks GitHub Releases silently on startup.',
                        style: theme.textTheme.bodySmall,
                      ),
                      value: settings.checkUpdatesOnLaunch,
                      onChanged: (value) => viewModel.updatePreferences(
                        checkUpdatesOnLaunch: value,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.replay_rounded),
                      title: Text(
                        'Replay first-time setup',
                        style: theme.textTheme.titleSmall,
                      ),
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
