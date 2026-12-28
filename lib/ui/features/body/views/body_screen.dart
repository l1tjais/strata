import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/strata_card.dart';
import '../../../core/widgets/strata_charts.dart';
import '../../../core/widgets/strata_motion.dart';
import '../../../core/widgets/strata_ring_gauge.dart';
import '../../app_state/app_view_model.dart';

class BodyScreen extends StatefulWidget {
  const BodyScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<BodyScreen> createState() => _BodyScreenState();
}

class _BodyScreenState extends State<BodyScreen> {
  int _selectedIdx = 10;
  int _calories = 1420;
  int _protein = 112;
  static const int _calGoal = 2050;
  static const int _protGoal = 155;

  static const _points = [
    ('Dec 18', 79.4, 79.10),
    ('Dec 19', 79.0, 79.00),
    ('Dec 20', 79.6, 78.95),
    ('Dec 21', 78.7, 78.82),
    ('Dec 22', 78.5, 78.70),
    ('Dec 23', 78.9, 78.66),
    ('Dec 24', 78.6, 78.58),
    ('Dec 25', 79.1, 78.54),
    ('Dec 26', 78.3, 78.46),
    ('Dec 27', 78.1, 78.38),
    ('Dec 28', 78.4, 78.34),
  ];

  void _showTdeeWhy(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adaptive TDEE · Why?'),
        content: const Text(
          'Sample calculation: over 21 days averaging 2,060 kcal/day (2 untracked days excluded) while smoothed trend dropped 0.42 kg/week, estimated burn sits near 2,480 kcal/day. Live Health Connect syncing and food logging arrive in v0.4.0.',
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

  void _logMeal(int kcal, int prot, String name) {
    setState(() {
      _calories += kcal;
      _protein += prot;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Preview logged: $name (+$kcal kcal)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.strataPalette;
    final selected = _points[_selectedIdx];
    final calLeft = math.max(0, _calGoal - _calories);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 34),
          children: [
            StrataStaggeredReveal(
              index: 0,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'BODY · PREVIEW (V0.4 NEXT)',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: palette.body,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text('Weight & Fuel',
                            style: theme.textTheme.headlineMedium),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      textStyle: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () => _showTdeeWhy(context),
                    child: Text(
                      'TDEE 2,480 · Why?',
                      style: TextStyle(color: palette.body),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            StrataStaggeredReveal(
              index: 1,
              child: StrataCard(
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
                              '${selected.$1} · Smoothed trend',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 2),
                            StrataAnimatedNumber(
                              value: selected.$3,
                              formatter: (v) => '${v.toStringAsFixed(2)} kg',
                              style: theme.textTheme.displaySmall,
                            ),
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
                            'Scale ${selected.$2.toStringAsFixed(1)} kg',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.body,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    StrataInteractiveLineChart(
                      values: _points.map((p) => p.$3).toList(),
                      secondaryValues: _points.map((p) => p.$2).toList(),
                      labels: _points.map((p) => p.$1.split(' ').last).toList(),
                      lineColor: palette.body,
                      secondaryDotColor: palette.coral,
                      goalValue: 78.0,
                      goalLabel: 'Milestone 78.0',
                      selectedIndex: _selectedIdx,
                      onSelectedIndexChanged: (i) =>
                          setState(() => _selectedIdx = i),
                      valueFormatter: (v) => v.toStringAsFixed(1),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Drag across the curve to compare raw scale spikes vs. trend.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            StrataStaggeredReveal(
              index: 2,
              child: StrataCard(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        StrataRingGauge(
                          progress: _calories / _calGoal,
                          color: palette.coral,
                          trackColor: palette.cardAlt,
                          size: 92,
                          label: '$calLeft',
                          sublabel: 'kcal left',
                        ),
                        StrataRingGauge(
                          progress: _protein / _protGoal,
                          color: palette.body,
                          trackColor: palette.bodySoft,
                          size: 92,
                          label: '${_protein}g',
                          sublabel: 'of ${_protGoal}g P',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _MacroBar(
                            label: 'Carbs',
                            value: '134 / 190g',
                            progress: 0.70,
                            color: palette.money,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _MacroBar(
                            label: 'Fat',
                            value: '44 / 68g',
                            progress: 0.65,
                            color: palette.relationships,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            StrataStaggeredReveal(
              index: 3,
              child: StrataCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Likely right now', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 10),
                    _MealTile(
                      name: 'Skyr + oats bowl',
                      detail: '340 kcal · 28g protein',
                      onLog: () => _logMeal(340, 28, 'Skyr + oats bowl'),
                    ),
                    const SizedBox(height: 8),
                    _MealTile(
                      name: 'Chicken rice batch',
                      detail: '480 kcal · 42g protein',
                      onLog: () => _logMeal(480, 42, 'Chicken rice batch'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (final label in const ['Barcode', 'Vault', 'Maintain']) ...[
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 38),
                                padding: EdgeInsets.zero,
                                textStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('$label arrives in Strata v0.4.0'),
                                  ),
                                );
                              },
                              child: Text(label),
                            ),
                          ),
                          if (label != 'Maintain') const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroBar extends StatelessWidget {
  const _MacroBar({
    required this.label,
    required this.value,
    required this.progress,
    required this.color,
  });

  final String label;
  final String value;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.strataPalette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress),
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) {
              return LinearProgressIndicator(
                value: v,
                minHeight: 7,
                backgroundColor: palette.cardAlt,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MealTile extends StatelessWidget {
  const _MealTile({
    required this.name,
    required this.detail,
    required this.onLog,
  });

  final String name;
  final String detail;
  final VoidCallback onLog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.strataPalette;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onLog,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: palette.cardAlt,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.titleSmall),
                  Text(detail, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Text(
              '+ Log',
              style: theme.textTheme.labelLarge?.copyWith(color: palette.body),
            ),
          ],
        ),
      ),
    );
  }
}
