import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/strata_module.dart';
import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/distraction_pause_dialog.dart';
import '../../../core/widgets/strata_card.dart';
import '../../../core/widgets/strata_duotone_badge.dart';
import '../../../core/widgets/strata_horizon_logo.dart';
import '../../../core/widgets/strata_motion.dart';
import '../../../core/widgets/strata_ring_gauge.dart';
import '../../../core/widgets/update_sheet.dart';
import '../../../core/widgets/weekly_story_dialog.dart';
import '../../app_state/app_view_model.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  String _greeting() {
    final hour = DateTime.now().hour;
    final prefix = hour < 12
        ? 'Good morning'
        : hour < 18
            ? 'Good afternoon'
            : 'Good evening';
    final name = viewModel.settings.displayName.trim();
    return name.isEmpty ? prefix : '$prefix, $name';
  }

  String _formatMinutes(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  Future<void> _addPriorityDialog(BuildContext context) async {
    final controller = TextEditingController();
    var pillar = 'mind';
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add priority'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'What matters most today?',
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final item in const [
                    ('mind', 'Mind'),
                    ('body', 'Body'),
                    ('money', 'Money'),
                    ('relationships', 'People'),
                  ])
                    ChoiceChip(
                      label: Text(item.$2),
                      selected: pillar == item.$1,
                      onSelected: (_) => setDialogState(() => pillar = item.$1),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    final text = controller.text.trim();
    controller.dispose();
    if (saved == true && text.isNotEmpty) {
      await viewModel.addPriority(title: text, pillarId: pillar);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final theme = Theme.of(context);
        final palette = context.strataPalette;
        final settings = viewModel.settings;
        final enabledModules = settings.orderedEnabledModules;
        final dateLabel = DateFormat('EEEE, d MMM').format(DateTime.now());
        final hasUpdate = viewModel.availableRelease != null &&
            (viewModel.updateStatus == UpdateStatus.available ||
                viewModel.updateStatus == UpdateStatus.downloading ||
                viewModel.updateStatus == UpdateStatus.readyToInstall ||
                viewModel.updateStatus == UpdateStatus.needsInstallPermission);

        final priorities = viewModel.todayPriorities;
        final doneCount = priorities.where((p) => p.isDone).length;
        final st = viewModel.screenTime;
        final goalMin = settings.dailyScreenTimeGoalMinutes;
        final ringProgress = st.hasPermission
            ? (1.0 - (st.todayPhoneMinutes / goalMin)).clamp(0.05, 1.0)
            : (viewModel.todayFocusMinutes > 0
                ? (viewModel.todayFocusMinutes / 60).clamp(0.1, 1.0)
                : 0.72);
        final ringLabel = st.hasPermission
            ? _formatMinutes(st.todayPhoneMinutes)
            : '${viewModel.todayFocusMinutes}m';
        final ringSublabel = st.hasPermission ? 'phone today' : 'focus today';
        final flowPct = (viewModel.overallHabitFlow * 100).round();

        final energies = [
          ('High', palette.body),
          ('Steady', palette.mind),
          ('Low', palette.money),
          ('Stressed', palette.relationships),
        ];

        final isNight = isNightTime(DateTime.now());

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 34),
              children: [
                // Editorial Header with living Sunrise/Sunset Logo
                StrataStaggeredReveal(
                  index: 0,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isNight
                                    ? 'Strata Sunset · evening rhythm'
                                    : 'Strata Sunrise · daytime rhythm',
                              ),
                            ),
                          );
                        },
                        child: const StrataHorizonLogo(size: 36),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dateLabel.toUpperCase(),
                              style: theme.textTheme.labelSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _greeting(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ),
                      if (settings.enabledModules
                          .contains(StrataModule.relationships))
                        IconButton(
                          tooltip: 'Relationships',
                          onPressed: () => context.go('/relationships'),
                          icon: Icon(
                            Icons.people_outline_rounded,
                            color: palette.relationships,
                          ),
                        ),
                      IconButton(
                        tooltip: 'What Strata Knows',
                        onPressed: () => context.push('/memory'),
                        icon: const Icon(Icons.lightbulb_outline_rounded),
                      ),
                      IconButton(
                        tooltip: 'Settings',
                        onPressed: () => context.push('/settings'),
                        icon: const Icon(Icons.tune_rounded),
                      ),
                    ],
                  ),
                ),

                if (hasUpdate) ...[
                  const SizedBox(height: 12),
                  StrataCard(
                    onTap: () => showUpdateSheet(context, viewModel),
                    leftAccentColor: palette.accent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.system_update_rounded,
                          color: palette.accent,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Update ${viewModel.availableRelease!.tagName} ready',
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                'Tap to read what\'s new and install.',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: palette.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                // Hero Screen-Time & Focus Ring Card
                StrataStaggeredReveal(
                  index: 1,
                  child: StrataCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        StrataRingGauge(
                          progress: ringProgress,
                          color: palette.mind,
                          trackColor: palette.mindSoft,
                          size: 92,
                          strokeWidth: 9,
                          label: ringLabel,
                          sublabel: ringSublabel,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: palette.body,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '$flowPct% habit flow · Grace day ready',
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Goal: ${settings.formattedScreenTimeGoal}',
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                st.hasPermission
                                    ? 'Short-form: ${_formatMinutes(st.shortFormMinutes)} · PC/TV: ${_formatMinutes(viewModel.todayPcTvMinutes)}'
                                    : 'Connect Usage Access inside Mind for live tracking.',
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 11),
                              Row(
                                children: [
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: palette.mind,
                                      minimumSize: const Size(0, 34),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      textStyle: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    onPressed: () => showDistractionPauseDialog(
                                      context,
                                      viewModel,
                                    ),
                                    child: const Text('Test 5s Pause'),
                                  ),
                                  const SizedBox(width: 8),
                                  if (settings.enabledModules
                                      .contains(StrataModule.mind))
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 34),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        textStyle: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      onPressed: () => context.go('/mind'),
                                      child: const Text('Mind'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 2x2 Pillar Snapshot Grid
                if (enabledModules.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  StrataStaggeredReveal(
                    index: 2,
                    child: GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 11,
                      crossAxisSpacing: 11,
                      childAspectRatio: 1.32,
                      children: [
                        for (final module in enabledModules)
                          _PillarSnapshotTile(
                            module: module,
                            primaryValue:
                                _pillarMetric(module, settings.currencyCode),
                            secondaryLabel:
                                _pillarSub(module, doneCount, priorities.length),
                            onTap: () => context.go(module.routePath),
                          ),
                      ],
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 14),
                  StrataCard(
                    onTap: () => context.push('/settings'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'All pillars are hidden',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap to turn on Mind, Body, Money, or Relationships in Settings.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],

                // Current Energy Strip
                const SizedBox(height: 14),
                StrataStaggeredReveal(
                  index: 3,
                  child: StrataCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('Current energy',
                                style: theme.textTheme.titleSmall),
                            const Spacer(),
                            Text('Adapts your day',
                                style: theme.textTheme.bodySmall),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            for (var i = 0; i < energies.length; i++) ...[
                              Expanded(
                                child: _EnergyPill(
                                  label: energies[i].$1,
                                  dotColor: energies[i].$2,
                                  selected:
                                      viewModel.currentEnergy == energies[i].$1,
                                  onTap: () =>
                                      viewModel.setEnergy(energies[i].$1),
                                ),
                              ),
                              if (i < energies.length - 1)
                                const SizedBox(width: 6),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Today's Priorities
                const SizedBox(height: 14),
                StrataStaggeredReveal(
                  index: 4,
                  child: StrataCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('Today\'s priorities',
                                style: theme.textTheme.titleSmall),
                            const Spacer(),
                            Text(
                              '$doneCount of ${priorities.length}',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () => _addPriorityDialog(context),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  Icons.add_circle_outline_rounded,
                                  size: 20,
                                  color: palette.accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        for (var i = 0; i < priorities.length; i++) ...[
                          _PriorityRow(
                            timeLabel: priorities[i].timeLabel,
                            title: priorities[i].title,
                            pillarColor:
                                palette.colorForPillar(priorities[i].pillarId),
                            isDone: priorities[i].isDone,
                            onTap: () =>
                                viewModel.togglePriority(priorities[i].id),
                          ),
                          if (i < priorities.length - 1)
                            const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
                ),

                // Question of the Day
                const SizedBox(height: 14),
                StrataStaggeredReveal(
                  index: 5,
                  child: StrataCard(
                    leftAccentColor: palette.mind,
                    padding: const EdgeInsets.fromLTRB(18, 14, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DAILY CHECK-IN',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: palette.mind,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'What usually triggers Shorts during lunch?',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final option in const [
                              'Eating alone',
                              'Quick break',
                              'Auto habit',
                            ])
                              ChoiceChip(
                                label: Text(option,
                                    style: const TextStyle(fontSize: 12)),
                                selected:
                                    viewModel.qotdAnsweredOption == option,
                                onSelected: (_) =>
                                    viewModel.answerQuestionOfTheDay(option),
                              ),
                          ],
                        ),
                        if (viewModel.qotdAnsweredOption != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Saved to What Strata Knows.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.body,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                if (viewModel.recentCaptures.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  StrataCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('RECENT CAPTURES',
                            style: theme.textTheme.labelSmall),
                        const SizedBox(height: 8),
                        for (final entry in viewModel.recentCaptures.take(3))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    entry.title,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: palette.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  entry.pillar.split('·').first.trim(),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],

                // Weekly Life Story Bar
                const SizedBox(height: 14),
                StrataCard(
                  onTap: () => showWeeklyStoryDialog(context),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Weekly Life Story',
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Preview your swipeable weekly recap',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Open →',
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
      },
    );
  }

  String _pillarMetric(StrataModule module, String currency) {
    return switch (module) {
      StrataModule.mind =>
        '${viewModel.completedHabitsToday}/${viewModel.habits.length} habits',
      StrataModule.body => '78.34 kg',
      StrataModule.money => '142 $currency',
      StrataModule.relationships => 'Alex · 6d',
    };
  }

  String _pillarSub(StrataModule module, int doneCount, int totalCount) {
    return switch (module) {
      StrataModule.mind =>
        '${(viewModel.overallHabitFlow * 100).round()}% flow · Live',
      StrataModule.body => 'Preview · v0.4 next',
      StrataModule.money => 'Safe today · v0.5',
      StrataModule.relationships => 'Bday in 10d · v0.6',
    };
  }
}

class _PillarSnapshotTile extends StatelessWidget {
  const _PillarSnapshotTile({
    required this.module,
    required this.primaryValue,
    required this.secondaryLabel,
    required this.onTap,
  });

  final StrataModule module;
  final String primaryValue;
  final String secondaryLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.strataPalette;
    final color = palette.colorForPillar(module.id);

    return StrataCard(
      onTap: onTap,
      topAccentColor: color,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StrataDuotoneBadge(
                icon: module.icon,
                color: color,
                backgroundColor: palette.softForPillar(module.id),
                size: 32,
                iconSize: 17,
              ),
              const Spacer(),
              Text(
                module.shortLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            primaryValue,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 16.5,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            secondaryLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _EnergyPill extends StatelessWidget {
  const _EnergyPill({
    required this.label,
    required this.dotColor,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color dotColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.strataPalette;
    return InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        decoration: BoxDecoration(
          color: selected ? palette.cardAlt : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: selected ? dotColor : palette.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriorityRow extends StatelessWidget {
  const _PriorityRow({
    required this.timeLabel,
    required this.title,
    required this.pillarColor,
    required this.isDone,
    required this.onTap,
  });

  final String timeLabel;
  final String title;
  final Color pillarColor;
  final bool isDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.strataPalette;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            SizedBox(
              width: 42,
              child: Text(timeLabel, style: theme.textTheme.bodySmall),
            ),
            Container(
              width: 3,
              height: 22,
              decoration: BoxDecoration(
                color: pillarColor.withValues(alpha: isDone ? 0.35 : 0.9),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDone ? palette.textSecondary : palette.textPrimary,
                  fontWeight: FontWeight.w500,
                  decoration: isDone ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            StrataSpringCheck(
              isDone: isDone,
              activeColor: palette.body,
              borderColor: palette.border,
            ),
          ],
        ),
      ),
    );
  }
}
