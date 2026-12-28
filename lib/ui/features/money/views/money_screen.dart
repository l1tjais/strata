import 'package:material_ui/material_ui.dart';

import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/strata_card.dart';
import '../../../core/widgets/strata_charts.dart';
import '../../../core/widgets/strata_motion.dart';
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
  int _selectedForecastIdx = 8;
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
          'Smooth cushion all month',
          const [3400.0, 3120.0, 2850.0, 2400.0, 2190.0, 6200.0, 5600.0, 5210.0, 4820.0],
          const ['Now', 'D4', 'D8', 'D12', 'D15', 'Pay', 'D22', 'D26', 'D30'],
        ),
      365 => (
          'Emergency goal reached Aug',
          const [3400.0, 5100.0, 6800.0, 8100.0, 9900.0, 11400.0, 13200.0, 15800.0, 18900.0],
          const ['Now', 'Feb', 'Mar', 'May', 'Jun', 'Aug', 'Sep', 'Nov', 'Dec'],
        ),
      _ => (
          '+4,240 $currency saved in 90d',
          const [3400.0, 2900.0, 5900.0, 4820.0, 4200.0, 7100.0, 6100.0, 8200.0, 7640.0],
          const ['Now', 'W2', 'W4', 'W6', 'W8', 'W9', 'W10', 'W12', 'D90'],
        ),
    };

    final idx = _selectedForecastIdx.clamp(0, forecast.$2.length - 1);
    final activeBalance = forecast.$2[idx];
    final activeLabel = forecast.$3[idx];
    final monthsSaved = (_extraLoanPay / 300 * 11).round();
    final interestSaved = (monthsSaved * 145).round();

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
            ),
            const SizedBox(height: 16),
            StrataStaggeredReveal(
              index: 1,
              child: StrataCard(
                topAccentColor: palette.money,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Safe to spend today',
                              style: theme.textTheme.bodySmall),
                          const SizedBox(height: 4),
                          StrataAnimatedNumber(
                            value: 142,
                            formatter: (v) => '${v.round()} $currency',
                            style: theme.textTheme.displaySmall,
                          ),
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
            ),
            const SizedBox(height: 14),
            StrataStaggeredReveal(
              index: 2,
              child: StrataCard(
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
            StrataStaggeredReveal(
              index: 3,
              child: StrataCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Cash-flow forecast',
                            style: theme.textTheme.titleSmall),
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
                          onSelectionChanged: (s) => setState(() {
                            _forecastDays = s.first;
                            _selectedForecastIdx = 8;
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${activeBalance.round()} $currency',
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          activeLabel,
                          style: theme.textTheme.bodySmall,
                        ),
                        const Spacer(),
                        Flexible(
                          child: Text(
                            forecast.$1,
                            overflow: TextOverflow.ellipsis,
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
                    StrataInteractiveLineChart(
                      values: forecast.$2,
                      labels: forecast.$3,
                      lineColor: palette.mind,
                      selectedIndex: idx,
                      onSelectedIndexChanged: (i) =>
                          setState(() => _selectedForecastIdx = i),
                      valueFormatter: (v) => '${(v / 1000).toStringAsFixed(1)}k',
                      height: 136,
                    ),
                  ],
                ),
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
