import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/module_placeholder_scaffold.dart';
import '../../app_state/app_view_model.dart';

class PeoplePlaceholderScreen extends StatelessWidget {
  const PeoplePlaceholderScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScaffold(
      icon: Icons.people_rounded,
      title: 'People & Bonds',
      tagline:
          'Stay close to the people who matter most — without needing social media to keep up.',
      statusLabel: 'PLACEHOLDER',
      roadmapItems: [
        RoadmapItem(
          icon: Icons.favorite_outline_rounded,
          title: 'Inner circle & cadence',
          description:
              'Keep track of close friends and family with your preferred rhythm for reaching out.',
        ),
        RoadmapItem(
          icon: Icons.notifications_none_rounded,
          title: 'Gentle check-in reminders',
          description:
              'Quiet nudges when it has been a while since you caught up with someone important.',
        ),
        RoadmapItem(
          icon: Icons.cake_outlined,
          title: 'Birthdays & meaningful dates',
          description:
              'Never miss anniversaries, birthdays, or moments that deserve a real message or call.',
        ),
        RoadmapItem(
          icon: Icons.sticky_note_2_outlined,
          title: 'Personal notes & memories',
          description:
              'Jot down small details — favorite coffee, upcoming trips, or things to ask about next time.',
        ),
      ],
    );
  }
}
