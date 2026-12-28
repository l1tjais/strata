import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/strata_card.dart';
import '../../../core/widgets/strata_ring_gauge.dart';
import '../../app_state/app_view_model.dart';

class MoneyScreen extends StatefulWidget {
  const MoneyScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends State<MoneyScreen> {
  int _forecastDays = 90;
  double _extraLoanPay = 300;
  final List<(String, String, String, String, String)> _pending = [
    ('t1', 'Revolut', 'Mega Image', '-48.50', 'Groceries'),
    ('t2', 'BT Pay', 'Bolt Food *Cluj', '-64.00', 'Delivery'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.strataPalette;
    final currency = widget.viewModel.settings.currencyCode;

    final forecast = switch (_forecastDays) {
      30 => (
          '4,820 $currency',
          'Smooth cushion all month',
          const [3400.0, 3120.0, 2850.0, 2400.0, 2190.0, 6200.0, 5600.0, 5210.0, 4820.0],
        ),
      365 => (
          '18,900 $currency',
          'Emergency goal reached Aug',
          const [3400.0, 5100.0, 6800.0, 8100.0, 9900.0, 11400.0, 13200.0, 15800.0, 18900.0],
        ),
      _ => (
          '7,640 $currency',
          '+4,240 $currency saved in 90d',
          const [3400.0, 2900.0, 5900.0, 4820.0, 4200.0, 7100.0, 6100.0, 8200.0, 7640.0],
        ),
    };

    final monthsSaved = (_extraLoanPay / 300 * 11).round();
    final interestSaved = (monthsSaved * 145).round();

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
                        'MONEY · PREVIEW (V0.5)',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: palette.money,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text('Cash & Flow', style: theme.textTheme.headlineMedium),
                    ],
                  ),
                ),
                Text('Revolut · BT · Cash', style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 16),
            StrataCard(
              topAccentColor: palette.money,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Safe to spend today', style: theme.textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Text('142 $currency', style: theme.textTheme.displaySmall),
                        const SizedBox(height: 4),
                        Text(
                          'Net worth 14,820 $currency · 24% savings rate',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  StrataRingGauge(
                    progress: 0.62,
                    color: palette.money,
                    trackColor: palette.moneySoft,
                    size: 64,
                    strokeWidth: 6.5,
                    label: '62%',
                    sublabel: 'left',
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
                      Text('Pending inbox', style: theme.textTheme.titleSmall),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: palette.moneySoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${_pending.length}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.money,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_pending.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Center(
                        child: Text(
                          'All caught up. Rules handle known merchants automatically.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.body,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                  else
                    for (var i = 0; i < _pending.length; i++) ...[
                      Container(
                        padding: const EdgeInsets.all(11),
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
                                  Text(
                                    '${_pending[i].$3} · ${_pending[i].$2}',
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  Text(
                                    '${_pending[i].$4} $currency · ${_pending[i].$5}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: palette.body,
                                minimumSize: const Size(0, 34),
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                textStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: () {
                                setState(() => _pending.removeAt(i));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Confirmed & rule saved (preview)'),
                                  ),
                                );
                              },
                              child: const Text('Confirm'),
                            ),
                          ],
                        ),
                      ),
                      if (i < _pending.length - 1) const SizedBox(height: 8),
                    ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            StrataCard(
              leftAccentColor: palette.coral,
              padding: const EdgeInsets.fromLTRB(18, 13, 16, 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Price hike detected · Spotify',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '26.00 → 29.00 $currency (+11.5%) · Renews in 4 days',
                    style: theme.textTheme.bodySmall,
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
                      Text('Cash-flow forecast', style: theme.textTheme.titleSmall),
                      const Spacer(),
                      SegmentedButton<int>(
                        showSelectedIcon: false,
                        style: SegmentedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          textStyle: const TextStyle(fontSize: 11),
                        ),
                        segments: const [
                          ButtonSegment(value: 30, label: Text('30d')),
                          ButtonSegment(value: 90, label: Text('90d')),
                          ButtonSegment(value: 365, label: Text('1Y')),
                        ],
                        selected: {_forecastDays},
                        onSelectionChanged: (s) =>
                            setState(() => _forecastDays = s.first),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(forecast.$1, style: theme.textTheme.headlineSmall),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          forecast.$2,
                          textAlign: TextAlign.end,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.body,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 92,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _ForecastPainter(
                        values: forecast.$3,
                        color: palette.mind,
                      ),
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
                      Text(
                        'Loan extra-payment simulator',
                        style: theme.textTheme.titleSmall,
                      ),
                      const Spacer(),
                      Text(
                        '+${_extraLoanPay.round()} $currency/mo',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: palette.body,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _extraLoanPay,
                    min: 0,
                    max: 900,
                    divisions: 9,
                    onChanged: (v) => setState(() => _extraLoanPay = v),
                  ),
                  Text(
                    'Debt-free $monthsSaved months earlier (~$interestSaved $currency interest saved).',
                    style: theme.textTheme.bodySmall,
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

class _ForecastPainter extends CustomPainter {
  _ForecastPainter({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 8.0;
    final minV = values.reduce(math.min) * 0.9;
    final maxV = values.reduce(math.max) * 1.06;

    double dx(int i) =>
        pad + (i / (values.length - 1)) * (size.width - pad * 2);
    double dy(double v) =>
        size.height - pad - ((v - minV) / (maxV - minV)) * (size.height - pad * 2);

    final line = Path();
    for (var i = 0; i < values.length; i++) {
      final p = Offset(dx(i), dy(values[i]));
      if (i == 0) {
        line.moveTo(p.dx, p.dy);
      } else {
        line.lineTo(p.dx, p.dy);
      }
    }

    final fill = Path.from(line)
      ..lineTo(dx(values.length - 1), size.height - pad)
      ..lineTo(dx(0), size.height - pad)
      ..close();

    canvas.drawPath(fill, Paint()..color = color.withValues(alpha: 0.11));
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..strokeWidth = 2.6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ForecastPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}
