import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../theme/strata_themes.dart';

Future<void> showWeeklyStoryDialog(BuildContext context) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Weekly Life Story',
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, _, _) => const _WeeklyStoryScreen(),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
  );
}

class _WeeklyStoryScreen extends StatefulWidget {
  const _WeeklyStoryScreen();

  @override
  State<_WeeklyStoryScreen> createState() => _WeeklyStoryScreenState();
}

class _WeeklyStoryScreenState extends State<_WeeklyStoryScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
    final theme = Theme.of(context);
    final palette = context.strataPalette;

    final slides = [
      (
        'WEEKLY REVIEW · 1/3',
        '14h 35m',
        'Sample preview: real-life hours reclaimed once live Android tracking builds up.',
        palette.mind,
      ),
      (
        'CROSS-LIFE PATTERN · 2/3',
        '-38%',
        'Sample preview: see how lower screen time correlates with fewer delivery orders.',
        palette.money,
      ),
      (
        'BODY PROGRESS · 3/3',
        '78.34 kg',
        'Sample preview: smoothed trend highlights and weekly consistency arrive in v0.4.0.',
        palette.body,
      ),
    ];

    final slide = slides[_index];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          child: Column(
            children: [
              Row(
                children: List.generate(slides.length, (i) {
                  return Expanded(
                    child: Container(
                      height: 3,
                      margin: EdgeInsets.only(right: i == slides.length - 1 ? 0 : 6),
                      decoration: BoxDecoration(
                        color: i <= _index ? cs.foreground : cs.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ShadBadge.outline(child: Text(slide.$1)),
                  const Spacer(),
                  ShadButton.ghost(
                    size: ShadButtonSize.sm,
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
              const Spacer(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Column(
                  key: ValueKey(_index),
                  children: [
                    Text(
                      slide.$2,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontSize: 44,
                        color: slide.$4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 290),
                      child: Text(
                        slide.$3,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: cs.mutedForeground,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: ShadButton.outline(
                      enabled: _index > 0,
                      onPressed: () => setState(() => _index -= 1),
                      child: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ShadButton(
                      onPressed: () {
                        if (_index < slides.length - 1) {
                          setState(() => _index += 1);
                        } else {
                          Navigator.of(context).pop();
                        }
                      },
                      child: Text(_index == slides.length - 1 ? 'Done' : 'Next'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
