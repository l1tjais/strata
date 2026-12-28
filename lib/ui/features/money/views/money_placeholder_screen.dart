import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_scaffold.dart';
import '../../../core/widgets/strata_card.dart';
import '../../app_state/app_view_model.dart';

class MoneyPlaceholderScreen extends StatelessWidget {
  const MoneyPlaceholderScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return ModulePlaceholderScaffold(
          icon: Icons.account_balance_wallet_rounded,
          title: 'Money & Flow',
          tagline:
              'Private clarity across every account, bill, subscription, and long-term balance sheet trend.',
          statusLabel: 'PLACEHOLDER',
          headerFooter: StrataCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.currency_exchange_rounded, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Base currency', style: theme.textTheme.bodySmall),
                      Text(
                        viewModel.settings.currencyCode,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          roadmapItems: const [
            RoadmapItem(
              icon: Icons.notifications_active_outlined,
              title: 'Manual, CSV & bank notifications',
              description:
                  'Fast manual entry, bank CSV statement import, and optional Android bank notification auto-capture.',
            ),
            RoadmapItem(
              icon: Icons.rule_rounded,
              title: 'Editable auto-categorization rules',
              description:
                  'Smart tagging plus custom rules ("if merchant contains X, set category Y & tag Z") applied to past and future entries.',
            ),
            RoadmapItem(
              icon: Icons.repeat_rounded,
              title: 'Recurring bills & price hikes',
              description:
                  'Automatically flags upcoming bills, subscriptions, and quiet price increases before they hit.',
            ),
            RoadmapItem(
              icon: Icons.waterfall_chart_rounded,
              title: 'Cash-flow forecasting',
              description:
                  'Projects upcoming balances from scheduled bills and expected income so you spot shortfalls early.',
            ),
            RoadmapItem(
              icon: Icons.account_balance_outlined,
              title: 'Net worth & debt tracking',
              description:
                  'Checking, savings, investments, crypto, and loans in one balance sheet with repayment progress.',
            ),
            RoadmapItem(
              icon: Icons.compare_arrows_rounded,
              title: 'MoM & YoY trend comparisons',
              description:
                  'Side-by-side month-over-month and year-over-year spending, savings rate, and income vs. expenses.',
            ),
          ],
        );
      },
    );
  }
}
