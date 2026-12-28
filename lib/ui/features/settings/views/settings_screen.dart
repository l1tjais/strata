import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/app_settings.dart';
import '../../../../domain/models/strata_module.dart';
import '../../../core/widgets/strata_card.dart';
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
            Text('Default currency', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            for (final code in kSupportedCurrencies)
              ListTile(
                title: Text(code),
                trailing: code == current
                    ? Icon(
                        Icons.check_rounded,
                        color: Theme.of(context).colorScheme.primary,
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
                    'Daily screen-time goal',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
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
        final scheme = theme.colorScheme;
        final settings = viewModel.settings;
        final activeTheme = viewModel.activeTheme;

        final updateSubtitle = switch (viewModel.updateStatus) {
          UpdateStatus.checking => 'Checking GitHub Releases…',
          UpdateStatus.upToDate => 'You\'re up to date (v${viewModel.currentVersion}).',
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
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
            children: [
              Text('APPEARANCE', style: theme.textTheme.labelSmall),
              const SizedBox(height: 10),
              StrataCard(
                onTap: () => context.push('/settings/themes'),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: activeTheme.background,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: activeTheme.primary, width: 2),
                      ),
                      child: Center(
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: activeTheme.primary,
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
                          const SizedBox(height: 2),
                          Text(
                            '${activeTheme.name} · 12 themes',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              Text('MODULES', style: theme.textTheme.labelSmall),
              const SizedBox(height: 6),
              Text(
                'Hide any module you don\'t use to keep navigation minimal.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              StrataCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < StrataModule.values.length; i++) ...[
                      SwitchListTile(
                        secondary: Icon(
                          StrataModule.values[i].icon,
                          color: scheme.primary,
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
              const SizedBox(height: 26),
              Text('PREFERENCES', style: theme.textTheme.labelSmall),
              const SizedBox(height: 10),
              StrataCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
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
                      title: Text(
                        'Screen-time goal',
                        style: theme.textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        settings.formattedScreenTimeGoal,
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _editScreenTimeGoal(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              Text('APP UPDATES', style: theme.textTheme.labelSmall),
              const SizedBox(height: 10),
              StrataCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.system_update_rounded,
                        color: viewModel.availableRelease != null
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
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
                        'Silently checks GitHub Releases for new versions.',
                        style: theme.textTheme.bodySmall,
                      ),
                      value: settings.checkUpdatesOnLaunch,
                      onChanged: (value) => viewModel.updatePreferences(
                        checkUpdatesOnLaunch: value,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              Text('SETUP', style: theme.textTheme.labelSmall),
              const SizedBox(height: 10),
              StrataCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.replay_rounded),
                  title: Text(
                    'Replay first-time setup',
                    style: theme.textTheme.titleSmall,
                  ),
                  subtitle: Text(
                    'Walk through the welcome screen again without erasing preferences.',
                    style: theme.textTheme.bodySmall,
                  ),
                  onTap: () => viewModel.resetOnboarding(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
