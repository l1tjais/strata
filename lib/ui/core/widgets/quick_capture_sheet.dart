import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/use_cases/smart_capture_parser.dart';
import '../../features/app_state/app_view_model.dart';
import '../theme/strata_themes.dart';

Future<void> showQuickCaptureSheet(
  BuildContext context,
  AppViewModel viewModel,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _QuickCaptureSheetBody(viewModel: viewModel),
  );
}

class _QuickCaptureSheetBody extends StatefulWidget {
  const _QuickCaptureSheetBody({required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<_QuickCaptureSheetBody> createState() => _QuickCaptureSheetBodyState();
}

class _QuickCaptureSheetBodyState extends State<_QuickCaptureSheetBody> {
  final TextEditingController _controller = TextEditingController();
  ParsedCapture? _parsed;

  static const _samples = [
    '78.2 kg',
    '45 lei Lidl',
    '620 kcal 52p',
    '90m PC gaming',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {
      _parsed = parseSmartCapture(
        value,
        defaultCurrency: widget.viewModel.settings.currencyCode,
      );
    });
  }

  Future<void> _saveParsed() async {
    final parsed = _parsed;
    if (parsed == null) return;
    HapticFeedback.mediumImpact();
    await widget.viewModel.saveSmartCapture(parsed);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved to ${parsed.pillarLabel}')),
    );
  }

  Future<void> _openAddPriority() async {
    Navigator.of(context).pop();
    final controller = TextEditingController();
    var pillar = 'mind';
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New priority'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'What matters most today?',
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final entry in const [
                    ('mind', 'Mind'),
                    ('body', 'Body'),
                    ('money', 'Money'),
                    ('relationships', 'People'),
                  ])
                    ChoiceChip(
                      label: Text(entry.$2),
                      selected: pillar == entry.$1,
                      onSelected: (_) => setDialogState(() => pillar = entry.$1),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    final text = controller.text.trim();
    controller.dispose();
    if (saved == true && text.isNotEmpty) {
      await widget.viewModel.addPriority(title: text, pillarId: pillar);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.strataPalette;
    final parsed = _parsed;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final tiles = <(String, String, Color, VoidCallback)>[
      ('Weight', '78.2 kg', palette.body, () {
        _controller.text = '78.2 kg';
        _onChanged(_controller.text);
      }),
      ('Meal', '620 kcal 52p', palette.coral, () {
        _controller.text = '620 kcal 52p';
        _onChanged(_controller.text);
      }),
      ('Expense', '45 lei Lidl', palette.money, () {
        _controller.text = '45 lei Lidl';
        _onChanged(_controller.text);
      }),
      ('Priority', '', palette.mind, _openAddPriority),
      ('Energy', '', palette.relationships, () {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tap your energy pill right on Today')),
        );
      }),
      ('PC / TV', '60m PC', palette.mind, () {
        _controller.text = '60m PC';
        _onChanged(_controller.text);
      }),
      ('Sleep', '7h 30m sleep', palette.body, () {
        _controller.text = '7h 30m sleep';
        _onChanged(_controller.text);
      }),
      ('Note', 'Idea: ', palette.money, () {
        _controller.text = 'Idea: ';
        _controller.selection =
            TextSelection.collapsed(offset: _controller.text.length);
        _onChanged(_controller.text);
      }),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Quick Capture', style: theme.textTheme.headlineSmall),
                const Spacer(),
                Text('100% on-device', style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              autofocus: false,
              onChanged: _onChanged,
              onSubmitted: (_) => _saveParsed(),
              decoration: const InputDecoration(
                hintText: 'Try "78.2 kg", "45 lei Lidl", "90m PC"...',
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final sample in _samples)
                  ActionChip(
                    label: Text(sample, style: const TextStyle(fontSize: 12)),
                    onPressed: () {
                      _controller.text = sample;
                      _onChanged(sample);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (parsed != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.cardAlt,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: palette.colorForPillar(parsed.pillarId)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            parsed.pillarLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: palette.colorForPillar(parsed.pillarId),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(parsed.title, style: theme.textTheme.titleSmall),
                          const SizedBox(height: 2),
                          Text(parsed.detail, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: _saveParsed,
                      child: const Text('Save'),
                    ),
                  ],
                ),
              )
            else
              Text(
                'Type anything above or tap a quick tile below.',
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.45,
              children: [
                for (final tile in tiles)
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      tile.$4();
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: palette.cardAlt,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: palette.border),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: tile.$3,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            tile.$1,
                            style: theme.textTheme.labelLarge?.copyWith(fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
