import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/strata_card.dart';
import '../../app_state/app_view_model.dart';

class MemoryScreen extends StatelessWidget {
  const MemoryScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  Future<void> _addNoteDialog(BuildContext context) async {
    final textController = TextEditingController();
    const dimension = 'Personal Rule';
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add memory'),
        content: ShadInput(
          controller: textController,
          autofocus: true,
          maxLines: 3,
          placeholder:
              const Text('Something Strata should remember about you...'),
        ),
        actions: [
          ShadButton.ghost(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ShadButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    final text = textController.text.trim();
    textController.dispose();
    if (saved == true && text.isNotEmpty) {
      await viewModel.addCustomMemory(dimension: dimension, text: text);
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
        final memories = viewModel.memories;

        return Scaffold(
          appBar: AppBar(
            title: const Text('What Strata Knows'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ShadIconButton.ghost(
                  onPressed: () => _addNoteDialog(context),
                  icon: const Icon(LucideIcons.plus, size: 18),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                '100% on-device. Inspect, confirm, or remove anything Strata has learned about you.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              if (memories.isEmpty)
                StrataCard(
                  child: Text(
                    'No saved memories yet. Answer Question of the Day on Today or tap + to add one.',
                    style: theme.textTheme.bodyMedium,
                  ),
                )
              else
                for (var i = 0; i < memories.length; i++) ...[
                  StrataCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                memories[i].dimension.toUpperCase(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: palette.mind,
                                ),
                              ),
                            ),
                            ShadBadge.outline(
                              child: Text(memories[i].confidence),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          memories[i].text,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: cs.foreground,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            memories[i].isConfirmed
                                ? ShadButton.secondary(
                                    size: ShadButtonSize.sm,
                                    leading: const Icon(
                                      LucideIcons.check,
                                      size: 13,
                                    ),
                                    onPressed: () =>
                                        viewModel.confirmMemory(memories[i].id),
                                    child: const Text('Confirmed'),
                                  )
                                : ShadButton(
                                    size: ShadButtonSize.sm,
                                    onPressed: () =>
                                        viewModel.confirmMemory(memories[i].id),
                                    child: const Text('Confirm'),
                                  ),
                            const SizedBox(width: 8),
                            ShadButton.outline(
                              size: ShadButtonSize.sm,
                              onPressed: () =>
                                  viewModel.deleteMemory(memories[i].id),
                              child: const Text('Remove'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (i < memories.length - 1) const SizedBox(height: 10),
                ],
            ],
          ),
        );
      },
    );
  }
}
