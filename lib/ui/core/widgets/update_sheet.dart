import 'package:material_ui/material_ui.dart';

import '../../features/app_state/app_view_model.dart';
import '../theme/strata_themes.dart';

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
        final theme = Theme.of(context);
        final palette = context.strataPalette;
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
                const SizedBox(height: 8),
                Text(
                  'You are running version v${viewModel.currentVersion}.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Done'),
                  ),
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: palette.accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'NEW UPDATE',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: palette.accent,
                          ),
                        ),
                      ),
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
                          color: palette.cardAlt,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: palette.border),
                        ),
                        child: Text(
                          release.changelog,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (isDownloading) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: viewModel.downloadProgress > 0
                            ? viewModel.downloadProgress
                            : null,
                        minHeight: 8,
                        backgroundColor: palette.cardAlt,
                      ),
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
                        color: palette.accent,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (hasError && viewModel.updateError != null) ...[
                    Text(
                      viewModel.updateError!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.coral,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: needsPermission
                        ? FilledButton.icon(
                            onPressed: viewModel.openInstallPermissionSettings,
                            icon: const Icon(Icons.settings_outlined),
                            label: const Text('Allow App Updates'),
                          )
                        : FilledButton.icon(
                            onPressed: isDownloading
                                ? null
                                : () => viewModel.downloadAndInstallUpdate(),
                            icon: Icon(
                              isReady
                                  ? Icons.install_mobile_rounded
                                  : Icons.download_rounded,
                            ),
                            label: Text(
                              isDownloading
                                  ? 'Downloading…'
                                  : isReady
                                      ? 'Install Update'
                                      : 'Update Now',
                            ),
                          ),
                  ),
                  if (needsPermission) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => viewModel.downloadAndInstallUpdate(),
                        child: const Text('I\'ve Enabled It — Install'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
