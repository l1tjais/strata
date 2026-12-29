import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/widgets/strata_card.dart';
import '../../app_state/app_view_model.dart';

class ScratchpadScreen extends StatefulWidget {
  const ScratchpadScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<ScratchpadScreen> createState() => _ScratchpadScreenState();
}

class _ScratchpadScreenState extends State<ScratchpadScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    await widget.viewModel.addScratchpadNote(text);
  }

  Future<void> _copyAll() async {
    final notes = widget.viewModel.scratchpadNotes;
    if (notes.isEmpty) return;
    final formatted = notes.map((n) => '- ${n.text}').join('\n');
    await Clipboard.setData(ClipboardData(text: formatted));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied all notes to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final cs = ShadTheme.of(context).colorScheme;
        final theme = Theme.of(context);
        final notes = widget.viewModel.scratchpadNotes;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Wishlist & Bugs'),
            actions: [
              if (notes.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ShadIconButton.ghost(
                    onPressed: _copyAll,
                    icon: const Icon(LucideIcons.copy, size: 17),
                  ),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                'Jot down ideas or tiny annoyances while using Strata during your week, then copy and share them anytime.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ShadInput(
                      controller: _controller,
                      onSubmitted: (_) => _add(),
                      placeholder: const Text('Idea or bug note...'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ShadButton(
                    onPressed: _add,
                    child: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (notes.isEmpty)
                StrataCard(
                  backgroundColor: cs.muted.withValues(alpha: 0.45),
                  child: Text(
                    'Nothing jotted down yet.',
                    style: theme.textTheme.bodySmall,
                  ),
                )
              else
                for (var i = 0; i < notes.length; i++) ...[
                  StrataCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            notes[i].text,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: cs.foreground,
                            ),
                          ),
                        ),
                        ShadIconButton.ghost(
                          icon: const Icon(LucideIcons.x, size: 16),
                          onPressed: () =>
                              widget.viewModel.deleteScratchpadNote(notes[i].id),
                        ),
                      ],
                    ),
                  ),
                  if (i < notes.length - 1) const SizedBox(height: 8),
                ],
            ],
          ),
        );
      },
    );
  }
}
