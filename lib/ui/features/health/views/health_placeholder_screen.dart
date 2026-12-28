import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_scaffold.dart';
import '../../../core/widgets/strata_card.dart';
import '../../app_state/app_view_model.dart';

class HealthPlaceholderScreen extends StatelessWidget {
  const HealthPlaceholderScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return ModulePlaceholderScaffold(
          icon: Icons.monitor_weight_rounded,
          title: 'Health & Weight',
          tagline:
              'Noise-free weight trends, adaptive calorie targets, and frictionless food logging built for consistency.',
          statusLabel: 'PLACEHOLDER',
          headerFooter: StrataCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.straighten_rounded, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Display units', style: theme.textTheme.bodySmall),
                      Text(
                        viewModel.settings.unitSummary,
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
              icon: Icons.trending_down_rounded,
              title: 'Moving average & trend line',
              description:
                  'Smooths daily water, sodium, and digestion spikes so you see real fat loss — like Happy Scale or Libra.',
            ),
            RoadmapItem(
              icon: Icons.auto_graph_rounded,
              title: 'Adaptive TDEE engine',
              description:
                  'Continuously recalculates your maintenance calories and daily target from what you logged vs. your weight trend.',
            ),
            RoadmapItem(
              icon: Icons.qr_code_scanner_rounded,
              title: 'Frictionless food entry',
              description:
                  'Fast search, barcode scanning, and 1-tap quick-add calories when you don\'t want to log every ingredient.',
            ),
            RoadmapItem(
              icon: Icons.menu_book_outlined,
              title: 'Custom meals & recipes',
              description:
                  'Save repeat meals or home-cooked batches once and log a serving in a single tap later.',
            ),
            RoadmapItem(
              icon: Icons.verified_outlined,
              title: 'Clean, curated database',
              description:
                  'Deduplicated entries in standard units (grams, ml) instead of conflicting user-submitted versions.',
            ),
            RoadmapItem(
              icon: Icons.event_available_outlined,
              title: 'Realistic rate & milestones',
              description:
                  'Breaks larger goals into smaller milestones with projected dates based on your rolling average.',
            ),
            RoadmapItem(
              icon: Icons.photo_library_outlined,
              title: 'Measurements & private photos',
              description:
                  'Optional waist/neck tracking and private side-by-side progress photos for weeks when the scale stalls.',
            ),
            RoadmapItem(
              icon: Icons.balance_rounded,
              title: 'Maintenance mode',
              description:
                  'Transitions smoothly to holding your target weight once you arrive instead of treating it as the end.',
            ),
          ],
        );
      },
    );
  }
}
