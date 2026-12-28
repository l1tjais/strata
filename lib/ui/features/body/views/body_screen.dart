import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/strata_card.dart';
import '../../../core/widgets/strata_ring_gauge.dart';
import '../../app_state/app_view_model.dart';

class BodyScreen extends StatefulWidget {
  const BodyScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<BodyScreen> createState() => _BodyScreenState();
}

class _BodyScreenState extends State<BodyScreen> {
  int _selectedIdx = 6;
  int _calories = 1420;
  int _protein = 112;
  static const int _calGoal = 2050;
  static const int _protGoal = 155;

  static const _points = [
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
          'Sample calculation: over 21 days averaging 2,060 kcal/day (2 untracked days excluded) while smoothed trend dropped 0.42 kg/week, estimated burn sits near 2,480 kcal/day. Live syncing and food logging arrive in v0.4.0.',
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BODY · PREVIEW (V0.4)',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: palette.body,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text('Weight & Fuel', style: theme.textTheme.headlineMedium),
                    ],
                  ),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                  onPressed: () => _showTdeeWhy(context),
                  child: Text(
                    'TDEE 2,480 · Why?',
                    style: TextStyle(color: palette.body),
                  ),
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
                            'Smoothed trend weight',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${selected.$3.toStringAsFixed(2)} kg',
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
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 120,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _WeightTrendPainter(
                        points: _points,
                        selectedIdx: _selectedIdx,
                        trendColor: palette.body,
                        rawColor: palette.coral,
                        cardColor: theme.colorScheme.surface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(_points.length, (i) {
                      final active = i == _selectedIdx;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedIdx = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: active ? palette.bodySoft : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _points[i].$1.split(' ').last,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: active ? palette.body : palette.textSecondary,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            StrataCard(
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
            const SizedBox(height: 14),
            StrataCard(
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
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: palette.cardAlt,
            valueColor: AlwaysStoppedAnimation<Color>(color),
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

class _WeightTrendPainter extends CustomPainter {
  _WeightTrendPainter({
    required this.points,
    required this.selectedIdx,
    required this.trendColor,
    required this.rawColor,
    required this.cardColor,
  });

  final List<(String, double, double)> points;
  final int selectedIdx;
  final Color trendColor;
  final Color rawColor;
  final Color cardColor;

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 12.0;
    const padY = 14.0;
    final allVals = points.expand((p) => [p.$2, p.$3]).toList();
    final minV = allVals.reduce(math.min) - 0.12;
    final maxV = allVals.reduce(math.max) + 0.12;

    double dx(int i) =>
        padX + (i / (points.length - 1)) * (size.width - padX * 2);
    double dy(double v) =>
        size.height - padY - ((v - minV) / (maxV - minV)) * (size.height - padY * 2);

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final p = Offset(dx(i), dy(points[i].$3));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }

    final fillPath = Path.from(path)
      ..lineTo(dx(points.length - 1), size.height - padY)
      ..lineTo(dx(0), size.height - padY)
      ..close();
    canvas.drawPath(fillPath, Paint()..color = trendColor.withValues(alpha: 0.12));

    canvas.drawPath(
      path,
      Paint()
        ..color = trendColor
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(
        Offset(dx(i), dy(points[i].$2)),
        3.5,
        Paint()..color = rawColor.withValues(alpha: 0.45),
      );
      final isSelected = i == selectedIdx;
      final pt = Offset(dx(i), dy(points[i].$3));
      canvas.drawCircle(
        pt,
        isSelected ? 6.5 : 4,
        Paint()..color = cardColor,
      );
      canvas.drawCircle(
        pt,
        isSelected ? 4.8 : 2.8,
        Paint()..color = isSelected ? rawColor : trendColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeightTrendPainter oldDelegate) =>
      oldDelegate.selectedIdx != selectedIdx ||
      oldDelegate.trendColor != trendColor;
}
