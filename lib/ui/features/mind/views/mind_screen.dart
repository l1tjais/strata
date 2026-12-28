import 'package:material_ui/material_ui.dart';

import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/distraction_pause_dialog.dart';
import '../../../core/widgets/strata_card.dart';
import '../../../core/widgets/strata_ring_gauge.dart';
import '../../app_state/app_view_model.dart';

class MindScreen extends StatefulWidget {
  const MindScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<MindScreen> createState() => _MindScreenState();
}

class _MindScreenState extends State<MindScreen> {
  String _bucket = '15m';
  final Map<String, bool> _habitDone = {
    'h1': true,
    'h2': true,
    'h3': false,
    'h4': false,
  };

  static const _menuIdeas = {
    '2m': [
      ('Drink a glass of water', 'Quick reset'),
      ('Shoulder & neck stretch', 'Break screen posture'),
      ('Step outside for fresh air', 'Instant mental shift'),
    ],
    '15m': [
      ('Short walk outside', 'Sunlight and clarity'),
      ('Tidy desk or kitchen', 'Clear space, clear head'),
      ('Read 10 pages offline', 'Zero blue light'),
    ],
    '1h': [
      ('Strength workout', 'Energy and momentum'),
      ('Cook a batch meal', 'Saves cash and calories'),
      ('Coffee with a friend', 'Real life over feeds'),
    ],
  };

  void _showUnstickDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unstick Me'),
        content: const Text(
          'Shrink the goal to one low-friction 10-minute step: fill your water bottle, put on your shoes, or save one repeat meal in Body.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.strataPalette;
    final ideas = _menuIdeas[_bucket]!;
    const bars = [0.50, 0.68, 0.42, 0.82, 0.74, 0.96, 0.65];
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    const habits = [
      ('h1', 'No phone first 20 min', 'Morning', 0.86),
      ('h2', 'Weigh-in & water', 'Morning', 0.92),
      ('h3', 'Screen-free lunch', 'Daytime', 0.64),
      ('h4', 'Evening PC / TV check-in', 'Evening', 0.78),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 34),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MIND · PREVIEW (V0.3 NEXT)',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: palette.mind,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text('Focus & Plans', style: theme.textTheme.headlineMedium),
                    ],
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.mind,
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  onPressed: () =>
                      showDistractionPauseDialog(context, widget.viewModel),
                  child: const Text('5s Guard'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            StrataCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Real-life reclaimed · 7d preview',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 3),
                          Text('14h 35m', style: theme.textTheme.headlineMedium),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: palette.bodySoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '+2h 10m',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.body,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 92,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(bars.length, (i) {
                        return Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                height: 68 * bars[i],
                                margin: const EdgeInsets.symmetric(horizontal: 5),
                                decoration: BoxDecoration(
                                  color: i == 5 ? palette.mind : palette.mindSoft,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(7),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(days[i], style: theme.textTheme.bodySmall),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            StrataCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Instead of scrolling', style: theme.textTheme.titleSmall),
                      const Spacer(),
                      SegmentedButton<String>(
                        showSelectedIcon: false,
                        style: SegmentedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          textStyle: const TextStyle(fontSize: 11.5),
                        ),
                        segments: const [
                          ButtonSegment(value: '2m', label: Text('2m')),
                          ButtonSegment(value: '15m', label: Text('15m')),
                          ButtonSegment(value: '1h', label: Text('1h')),
                        ],
                        selected: {_bucket},
                        onSelectionChanged: (s) =>
                            setState(() => _bucket = s.first),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (var i = 0; i < ideas.length; i++) ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: [palette.mind, palette.body, palette.money][i],
                          shape: BoxShape.circle,
                        ),
                      ),
                      title: Text(ideas[i].$1, style: theme.textTheme.titleSmall),
                      subtitle: Text(ideas[i].$2, style: theme.textTheme.bodySmall),
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: palette.textSecondary,
                      ),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Offline idea: ${ideas[i].$1}')),
                        );
                      },
                    ),
                    if (i < ideas.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            StrataCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Habits · Forgiving flow',
                        style: theme.textTheme.titleSmall,
                      ),
                      const Spacer(),
                      Text('Grace day active', style: theme.textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < habits.length; i++) ...[
                    _HabitPreviewTile(
                      title: habits[i].$2,
                      group: habits[i].$3,
                      pct: habits[i].$4,
                      isDone: _habitDone[habits[i].$1] ?? false,
                      onTap: () => setState(() {
                        final id = habits[i].$1;
                        _habitDone[id] = !(_habitDone[id] ?? false);
                      }),
                    ),
                    if (i < habits.length - 1) const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            StrataCard(
              onTap: () => _showUnstickDialog(context),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Break a big goal into a 10-minute step',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  Text(
                    'Unstick Me →',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: palette.mind,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitPreviewTile extends StatelessWidget {
  const _HabitPreviewTile({
    required this.title,
    required this.group,
    required this.pct,
    required this.isDone,
    required this.onTap,
  });

  final String title;
  final String group;
  final double pct;
  final bool isDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.strataPalette;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDone ? palette.cardAlt : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          children: [
            StrataRingGauge(
              progress: pct,
              color: palette.body,
              trackColor: palette.bodySoft,
              size: 40,
              strokeWidth: 4,
              label: '${(pct * 100).round()}%',
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  Text(group, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isDone ? palette.body : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDone ? palette.body : palette.border,
                  width: 2,
                ),
              ),
              child: isDone
                  ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
