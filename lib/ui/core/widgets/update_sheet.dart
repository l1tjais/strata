import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../features/app_state/app_view_model.dart';

Future<void> showUpdateSheet(BuildContext context, AppViewModel viewModel) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _UpdateSheetContent(viewModel: viewModel),
  );
}

class _UpdateSheetContent extends StatelessWidget {
  const _UpdateSheetContent({required this.viewModel});

  final AppViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final cs = ShadTheme.of(context).colorScheme;
        final theme = Theme.of(context);
        final release = viewModel.availableRelease;
        final status = viewModel.updateStatus;

        if (release == null) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Strata is up to date', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  'You are running version v${viewModel.currentVersion}.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                ShadButton(
                  width: double.infinity,
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Done'),
                ),
              ],
            ),
          );
        }

        final isDownloading = status == UpdateStatus.downloading;
        final isReady = status == UpdateStatus.readyToInstall;
        final needsPermission = status == UpdateStatus.needsInstallPermission;
        final hasError = status == UpdateStatus.error;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.72,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const ShadBadge(child: Text('Update available')),
                      const Spacer(),
                      if (release.formattedSize.isNotEmpty)
                        Text(
                          release.formattedSize,
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(release.title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    'v${viewModel.currentVersion} → ${release.tagName}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  Text('WHAT\'S NEW', style: theme.textTheme.labelSmall),
                  const SizedBox(height: 8),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cs.muted,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: cs.border),
                        ),
                        child: Text(
                          release.changelog,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: cs.foreground,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (isDownloading) ...[
                    ShadProgress(
                      value: viewModel.downloadProgress > 0
                          ? viewModel.downloadProgress
                          : null,
                      minHeight: 8,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Downloading update… ${(viewModel.downloadProgress * 100).round()}%',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (needsPermission) ...[
                    Text(
                      'Allow Strata to install updates in Android settings, then tap Install again.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.foreground,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (hasError && viewModel.updateError != null) ...[
                    Text(
                      viewModel.updateError!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.destructive,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (needsPermission) ...[
                    ShadButton(
                      width: double.infinity,
                      leading: const Icon(LucideIcons.settings, size: 16),
                      onPressed: viewModel.openInstallPermissionSettings,
                      child: const Text('Allow App Updates'),
                    ),
                    const SizedBox(height: 8),
                    ShadButton.outline(
                      width: double.infinity,
                      onPressed: () => viewModel.downloadAndInstallUpdate(),
                      child: const Text('I\'ve Enabled It — Install'),
                    ),
                  ] else
                    ShadButton(
                      width: double.infinity,
                      enabled: !isDownloading,
                      leading: Icon(
                        isReady ? LucideIcons.smartphone : LucideIcons.download,
                        size: 16,
                      ),
                      onPressed: () => viewModel.downloadAndInstallUpdate(),
                      child: Text(
                        isDownloading
                            ? 'Downloading…'
                            : isReady
                                ? 'Install Update'
                                : 'Update Now',
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
