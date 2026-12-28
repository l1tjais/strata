import 'package:material_ui/material_ui.dart';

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
    final theme = Theme.of(context);
    final palette = context.strataPalette;

    final slides = [
      (
        'WEEKLY REVIEW · 1/3',
        '14h 35m',
        'Sample preview: real-life hours reclaimed once live Android tracking begins in v0.3.0.',
        palette.mind,
      ),
      (
        'CROSS-LIFE PATTERN · 2/3',
        '-38%',
        'Sample preview: see how lower screen time correlates with fewer delivery orders in v0.5.0.',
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
                      height: 4,
                      margin: EdgeInsets.only(right: i == slides.length - 1 ? 0 : 6),
                      decoration: BoxDecoration(
                        color: i <= _index ? slide.$4 : palette.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    slide.$1,
                    style: theme.textTheme.labelSmall?.copyWith(color: slide.$4),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
              const Spacer(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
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
                          color: palette.textSecondary,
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
                    child: OutlinedButton(
                      onPressed: _index > 0
                          ? () => setState(() => _index -= 1)
                          : null,
                      child: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: slide.$4),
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
