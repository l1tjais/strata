import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_scaffold.dart';
import '../../../core/widgets/strata_card.dart';
import '../../app_state/app_view_model.dart';

class FocusPlaceholderScreen extends StatelessWidget {
  const FocusPlaceholderScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return ModulePlaceholderScaffold(
          icon: Icons.center_focus_strong_rounded,
          title: 'Focus & Plans',
          tagline:
              'Keep your attention on real life with a calm screen-time budget, clear daily priorities, and long-term plans.',
          statusLabel: 'PLACEHOLDER',
          headerFooter: StrataCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.hourglass_bottom_rounded, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily screen-time intention',
                        style: theme.textTheme.bodySmall,
                      ),
                      Text(
                        viewModel.settings.formattedScreenTimeGoal,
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
              icon: Icons.phone_android_rounded,
              title: 'Screen-time awareness & budget',
              description:
                  'Track daily phone usage on Android and spot drifting hours before the day disappears.',
            ),
            RoadmapItem(
              icon: Icons.filter_3_rounded,
              title: 'Today\'s top 3 priorities',
              description:
                  'Pick the few things that actually matter today — no overwhelming 40-item task lists.',
            ),
            RoadmapItem(
              icon: Icons.flag_outlined,
              title: 'Plans & life milestones',
              description:
                  'Break bigger goals into calm, achievable steps with realistic timelines.',
            ),
            RoadmapItem(
              icon: Icons.show_chart_rounded,
              title: 'Progress over time',
              description:
                  'Gentle weekly and monthly trends showing where your time and energy truly went.',
            ),
            RoadmapItem(
              icon: Icons.directions_walk_rounded,
              title: 'Mindful exit nudges',
              description:
                  'Prompts that encourage closing the app and returning to what is in front of you.',
            ),
          ],
        );
      },
    );
  }
}
