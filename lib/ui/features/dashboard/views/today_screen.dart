import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/strata_module.dart';
import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/distraction_pause_dialog.dart';
import '../../../core/widgets/strata_card.dart';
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
              ShadInput(
                controller: controller,
                autofocus: true,
                placeholder: const Text('What matters most today?'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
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
            ShadButton.ghost(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ShadButton(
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
        final cs = ShadTheme.of(context).colorScheme;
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
        final ringSublabel = st.hasPermission ? 'phone' : 'focus';
        final flowPct = (viewModel.overallHabitFlow * 100).round();

        final energies = ['High', 'Steady', 'Low', 'Stressed'];
        final isNight = isNightTime(DateTime.now());

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 34),
              children: [
                // Header with living Sunrise/Sunset Logo & shadcn icon buttons
                StrataStaggeredReveal(
                  index: 0,
                  child: StrataDotGridBackground(
                    borderRadius: 12,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 10,
                      ),
                      child: Row(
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
                            ShadIconButton.ghost(
                              icon: const Icon(LucideIcons.users, size: 18),
                              onPressed: () => context.go('/relationships'),
                            ),
                          ShadIconButton.ghost(
                            icon: const Icon(LucideIcons.lightbulb, size: 18),
                            onPressed: () => context.push('/memory'),
                          ),
                          ShadIconButton.ghost(
                            icon: const Icon(
                              LucideIcons.slidersHorizontal,
                              size: 18,
                            ),
                            onPressed: () => context.push('/settings'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                if (hasUpdate) ...[
                  const SizedBox(height: 12),
                  StrataCard(
                    onTap: () => showUpdateSheet(context, viewModel),
                    leftAccentColor: cs.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(LucideIcons.download, size: 18, color: cs.foreground),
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
                                'Tap to view notes and install in 1 tap.',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 16,
                          color: cs.mutedForeground,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),

                // Hero Card
                StrataStaggeredReveal(
                  index: 1,
                  child: StrataCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        StrataRingGauge(
                          progress: ringProgress,
                          color: cs.primary,
                          trackColor: cs.muted,
                          size: 86,
                          strokeWidth: 7.5,
                          label: ringLabel,
                          sublabel: ringSublabel,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ShadBadge.secondary(
                                child: Text('$flowPct% flow · Grace day'),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Goal: ${settings.formattedScreenTimeGoal}',
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                st.hasPermission
                                    ? 'Short-form: ${_formatMinutes(st.shortFormMinutes)} · PC/TV: ${_formatMinutes(viewModel.todayPcTvMinutes)}'
                                    : 'Connect Usage Access in Mind for live tracking.',
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  ShadButton(
                                    size: ShadButtonSize.sm,
                                    onPressed: () => showDistractionPauseDialog(
                                      context,
                                      viewModel,
                                    ),
                                    child: const Text('5s Pause'),
                                  ),
                                  if (settings.enabledModules
                                      .contains(StrataModule.mind))
                                    ShadButton.outline(
                                      size: ShadButtonSize.sm,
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

                // Classic shadcn 2x2 KPI Stat Cards
                if (enabledModules.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  StrataStaggeredReveal(
                    index: 2,
                    child: GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.48,
                      children: [
                        for (final module in enabledModules)
                          _ShadKpiTile(
                            module: module,
                            value: _pillarMetric(module, settings.currencyCode),
                            subtitle: _pillarSub(module),
                            accentColor: palette.colorForPillar(module.id),
                            onTap: () => context.go(module.routePath),
                          ),
                      ],
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  StrataCard(
                    onTap: () => context.push('/settings'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('All pillars are hidden',
                            style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Tap to enable Mind, Body, Money, or Relationships in Settings.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],

                // Current Energy
                const SizedBox(height: 12),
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
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: cs.muted,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              for (final label in energies)
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => viewModel.setEnergy(label),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 160),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: viewModel.currentEnergy == label
                                            ? cs.card
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        label,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight:
                                              viewModel.currentEnergy == label
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                          color: viewModel.currentEnergy == label
                                              ? cs.foreground
                                              : cs.mutedForeground,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Today's Priorities
                const SizedBox(height: 12),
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
                            ShadBadge.secondary(
                              child: Text('$doneCount/${priorities.length}'),
                            ),
                            const SizedBox(width: 6),
                            ShadIconButton.ghost(
                              icon: const Icon(LucideIcons.plus, size: 17),
                              onPressed: () => _addPriorityDialog(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        for (var i = 0; i < priorities.length; i++) ...[
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () =>
                                viewModel.togglePriority(priorities[i].id),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 42,
                                    child: Text(
                                      priorities[i].timeLabel,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      priorities[i].title,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: priorities[i].isDone
                                            ? cs.mutedForeground
                                            : cs.foreground,
                                        fontWeight: FontWeight.w500,
                                        decoration: priorities[i].isDone
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                  ),
                                  StrataSpringCheck(
                                    isDone: priorities[i].isDone,
                                    activeColor: cs.primary,
                                    borderColor: cs.border,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (i < priorities.length - 1) const Divider(height: 8),
                        ],
                      ],
                    ),
                  ),
                ),

                // Daily Check-in
                const SizedBox(height: 12),
                StrataStaggeredReveal(
                  index: 5,
                  child: StrataCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DAILY CHECK-IN', style: theme.textTheme.labelSmall),
                        const SizedBox(height: 6),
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
                              viewModel.qotdAnsweredOption == option
                                  ? ShadButton(
                                      size: ShadButtonSize.sm,
                                      onPressed: () => viewModel
                                          .answerQuestionOfTheDay(option),
                                      child: Text(option),
                                    )
                                  : ShadButton.outline(
                                      size: ShadButtonSize.sm,
                                      onPressed: () => viewModel
                                          .answerQuestionOfTheDay(option),
                                      child: Text(option),
                                    ),
                          ],
                        ),
                        if (viewModel.qotdAnsweredOption != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Saved to What Strata Knows.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.body,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                if (viewModel.recentCaptures.isNotEmpty) ...[
                  const SizedBox(height: 12),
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
                                      color: cs.foreground,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                ShadBadge.outline(
                                  child: Text(
                                    entry.pillar.split('·').first.trim(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],

                // Weekly Life Story
                const SizedBox(height: 12),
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
                            Text(
                              'Preview your swipeable weekly recap',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        LucideIcons.arrowRight,
                        size: 16,
                        color: cs.mutedForeground,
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

  String _pillarSub(StrataModule module) {
    return switch (module) {
      StrataModule.mind =>
        '${(viewModel.overallHabitFlow * 100).round()}% flow · Live',
      StrataModule.body => 'Preview · v0.4 next',
      StrataModule.money => 'Safe today · v0.5',
      StrataModule.relationships => 'Bday in 10d · v0.6',
    };
  }
}

class _ShadKpiTile extends StatelessWidget {
  const _ShadKpiTile({
    required this.module,
    required this.value,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
  });

  final StrataModule module;
  final String value;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
    final theme = Theme.of(context);

    return StrataCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                module.title,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.foreground,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Icon(module.icon, size: 15, color: accentColor),
            ],
          ),
          const Spacer(),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
