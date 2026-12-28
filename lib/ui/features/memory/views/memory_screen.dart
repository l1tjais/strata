import 'package:material_ui/material_ui.dart';

import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/strata_card.dart';
import '../../app_state/app_view_model.dart';

class MemoryScreen extends StatelessWidget {
  const MemoryScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  Future<void> _addNoteDialog(BuildContext context) async {
    final textController = TextEditingController();
    var dimension = 'Personal Rule';
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add memory'),
        content: TextField(
          controller: textController,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Something Strata should remember about you...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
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
        final theme = Theme.of(context);
        final palette = context.strataPalette;
        final memories = viewModel.memories;

        return Scaffold(
          appBar: AppBar(
            title: const Text('What Strata Knows'),
            actions: [
              IconButton(
                tooltip: 'Add note',
                onPressed: () => _addNoteDialog(context),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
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
                            Text(
                              memories[i].confidence,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(memories[i].text, style: theme.textTheme.bodyMedium?.copyWith(
                          color: palette.textPrimary,
                        )),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: palette.bodySoft,
                                foregroundColor: palette.body,
                                minimumSize: const Size(0, 34),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                textStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: () =>
                                  viewModel.confirmMemory(memories[i].id),
                              child: Text(
                                memories[i].isConfirmed ? 'Confirmed' : 'Confirm',
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 34),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                textStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: () =>
                                  viewModel.deleteMemory(memories[i].id),
                              child: const Text('Remove'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (i < memories.length - 1) const SizedBox(height: 11),
                ],
            ],
          ),
        );
      },
    );
  }
}
