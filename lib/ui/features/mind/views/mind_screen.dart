import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/mind_models.dart';
import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/distraction_pause_dialog.dart';
import '../../../core/widgets/strata_card.dart';
import '../../../core/widgets/strata_charts.dart';
import '../../../core/widgets/strata_motion.dart';
import '../../../core/widgets/strata_ring_gauge.dart';
import '../../app_state/app_view_model.dart';
import 'focus_session_sheet.dart';

enum _MindTab { focus, habits, journal }

class MindScreen extends StatefulWidget {
  const MindScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<MindScreen> createState() => _MindScreenState();
}

class _MindScreenState extends State<MindScreen> {
  _MindTab _tab = _MindTab.focus;
  String _ideaBucket = '15m';
  int _selectedBarIdx = 6;
  String _journalSearch = '';
  final TextEditingController _journalController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _journalController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String _formatMinutes(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  List<String> _last7DayLabels() {
    final now = DateTime.now();
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return List.generate(7, (i) {
      final d = now.subtract(Duration(days: 6 - i));
      return letters[d.weekday - 1];
    });
  }

  Future<void> _showLogPcTvDialog(BuildContext context) async {
    String source = 'PC';
    double minutes = 45;
    final noteController = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Log PC / TV time'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final s in const ['PC', 'TV', 'Console', 'Tablet'])
                    ChoiceChip(
                      label: Text(s),
                      selected: source == s,
                      onSelected: (_) => setDialogState(() => source = s),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Duration: ${_formatMinutes(minutes.round())}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Slider(
                value: minutes,
                min: 15,
                max: 240,
                divisions: 15,
                onChanged: (v) => setDialogState(() => minutes = v),
              ),
              ShadInput(
                controller: noteController,
                placeholder: const Text('Optional note (e.g. YouTube)'),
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
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    final note = noteController.text.trim();
    noteController.dispose();
    if (saved == true) {
      await widget.viewModel.logPcTvMinutes(
        source: source,
        minutes: minutes.round(),
        note: note,
      );
    }
  }

  Future<void> _showAddIdeaDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final subCtrl = TextEditingController();
    var bucket = _ideaBucket;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add offline idea'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  for (final b in const ['2m', '15m', '1h'])
                    ChoiceChip(
                      label: Text(b),
                      selected: bucket == b,
                      onSelected: (_) => setDialogState(() => bucket = b),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              ShadInput(
                controller: titleCtrl,
                autofocus: true,
                placeholder: const Text('Activity title'),
              ),
              const SizedBox(height: 8),
              ShadInput(
                controller: subCtrl,
                placeholder: const Text('Short why (optional)'),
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
    final t = titleCtrl.text.trim();
    final s = subCtrl.text.trim();
    titleCtrl.dispose();
    subCtrl.dispose();
    if (saved == true && t.isNotEmpty) {
      await widget.viewModel.addRealLifeIdea(
        bucket: bucket,
        title: t,
        subtitle: s,
      );
    }
  }

  Future<void> _showAddHabitDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    var group = 'Morning';
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShadInput(
                controller: ctrl,
                autofocus: true,
                placeholder: const Text('Habit name'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final g in const ['Morning', 'Daytime', 'Evening'])
                    ChoiceChip(
                      label: Text(g),
                      selected: group == g,
                      onSelected: (_) => setDialogState(() => group = g),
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
    final title = ctrl.text.trim();
    ctrl.dispose();
    if (saved == true && title.isNotEmpty) {
      await widget.viewModel.addHabit(title: title, timeGroup: group);
    }
  }

  Future<void> _showAddGoalDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    var tier = 'Active';
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New life goal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  for (final t in const ['Vision', 'Quarter', 'Active'])
                    ChoiceChip(
                      label: Text(t),
                      selected: tier == t,
                      onSelected: (_) => setDialogState(() => tier = t),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              ShadInput(
                controller: ctrl,
                autofocus: true,
                maxLines: 2,
                placeholder: const Text('Goal description'),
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
    final title = ctrl.text.trim();
    ctrl.dispose();
    if (saved == true && title.isNotEmpty) {
      await widget.viewModel.addLifeGoal(tier: tier, title: title);
    }
  }

  Future<void> _showUnstickMe(BuildContext context, LifeGoal goal) async {
    final ctrl = TextEditingController(text: '10m step: ${goal.title}');
    final addIt = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unstick Me'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Shrink "${goal.title}" into one tiny step you can finish in 10 minutes.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            ShadInput(
              controller: ctrl,
              autofocus: true,
              placeholder: const Text('Tiny 10-minute step'),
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
            child: const Text('Add to Today'),
          ),
        ],
      ),
    );
    final step = ctrl.text.trim();
    ctrl.dispose();
    if (addIt == true && step.isNotEmpty) {
      await widget.viewModel.addPriority(title: step, pillarId: 'mind');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added 10-minute step to Today')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final cs = ShadTheme.of(context).colorScheme;
        final theme = Theme.of(context);
        final palette = context.strataPalette;

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 34),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('MIND', style: theme.textTheme.labelSmall),
                          const SizedBox(height: 2),
                          Text('Focus & Plans',
                              style: theme.textTheme.headlineMedium),
                        ],
                      ),
                    ),
                    ShadButton(
                      size: ShadButtonSize.sm,
                      leading: const Icon(LucideIcons.timer, size: 15),
                      onPressed: () =>
                          showFocusSessionSheet(context, widget.viewModel),
                      child: const Text('Focus'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: cs.muted,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: cs.border),
                  ),
                  child: Row(
                    children: [
                      for (final item in const [
                        (_MindTab.focus, 'Focus'),
                        (_MindTab.habits, 'Habits & Plans'),
                        (_MindTab.journal, 'Journal'),
                      ])
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _tab = item.$1);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: _tab == item.$1
                                    ? cs.card
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item.$2,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: _tab == item.$1
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: _tab == item.$1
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
                const SizedBox(height: 14),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: switch (_tab) {
                    _MindTab.focus => _buildFocusView(theme, cs, palette),
                    _MindTab.habits =>
                      _buildHabitsAndPlansView(theme, cs, palette),
                    _MindTab.journal => _buildJournalView(theme, cs, palette),
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFocusView(
    ThemeData theme,
    ShadColorScheme cs,
    StrataPalette palette,
  ) {
    final vm = widget.viewModel;
    final st = vm.screenTime;
    final weeklyValues = st.hasPermission
        ? st.dailyPhoneMinutes7d.map((m) => m.toDouble()).toList()
        : vm.weeklyFocusMinutes7d.map((m) => m.toDouble()).toList();
    final chartLabels = _last7DayLabels();
    final safeIdx = _selectedBarIdx.clamp(0, weeklyValues.length - 1);
    final selectedMins = weeklyValues[safeIdx].round();
    final ideas = vm.realLifeIdeas.where((i) => i.bucket == _ideaBucket).toList();

    return Column(
      key: const ValueKey('mind_focus'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StrataStaggeredReveal(
          index: 0,
          child: StrataCard(
            leftAccentColor: st.hasPermission ? palette.body : palette.mind,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: st.hasPermission
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ShadBadge.secondary(
                            child: const Text('Live Android Usage'),
                          ),
                          const Spacer(),
                          ShadIconButton.ghost(
                            icon: const Icon(LucideIcons.refreshCw, size: 15),
                            onPressed: vm.refreshScreenTime,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          StrataAnimatedNumber(
                            value: st.todayPhoneMinutes.toDouble(),
                            formatter: (v) => _formatMinutes(v.round()),
                            style: theme.textTheme.displaySmall,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'of ${vm.settings.formattedScreenTimeGoal}\nShort-form: ${_formatMinutes(st.shortFormMinutes)}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      if (st.topApps.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        for (final app in st.topApps.take(3))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    app.appName,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: cs.foreground,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Text(
                                  _formatMinutes(app.minutes),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Connect Android Screen Time',
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(
                        'Grant Usage Access once so Strata reads your real daily phone usage and short-form video time 100% locally.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      ShadButton(
                        size: ShadButtonSize.sm,
                        leading: const Icon(LucideIcons.shield, size: 15),
                        onPressed: vm.openUsageAccessSettings,
                        child: const Text('Enable Usage Access'),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        StrataStaggeredReveal(
          index: 1,
          child: StrataCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      st.hasPermission
                          ? 'Phone usage · 7 days'
                          : 'Focus minutes · 7 days',
                      style: theme.textTheme.titleSmall,
                    ),
                    const Spacer(),
                    ShadBadge.outline(child: Text(_formatMinutes(selectedMins))),
                  ],
                ),
                const SizedBox(height: 12),
                StrataInteractiveBarChart(
                  values: weeklyValues,
                  labels: chartLabels,
                  barColor: palette.mind,
                  inactiveColor: palette.mindSoft,
                  goalValue: st.hasPermission
                      ? vm.settings.dailyScreenTimeGoalMinutes.toDouble()
                      : 45,
                  selectedIndex: safeIdx,
                  onSelectedIndexChanged: (i) =>
                      setState(() => _selectedBarIdx = i),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        StrataStaggeredReveal(
          index: 2,
          child: Row(
            children: [
              Expanded(
                child: StrataCard(
                  onTap: () => showDistractionPauseDialog(context, vm),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(LucideIcons.wind, color: cs.foreground, size: 18),
                      const SizedBox(height: 8),
                      Text('5s Pause Guard', style: theme.textTheme.titleSmall),
                      Text('Interrupt scroll urge',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StrataCard(
                  onTap: () => _showLogPcTvDialog(context),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(LucideIcons.monitor, color: cs.foreground, size: 18),
                      const SizedBox(height: 8),
                      Text('PC / TV Time', style: theme.textTheme.titleSmall),
                      Text('${_formatMinutes(vm.todayPcTvMinutes)} today',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        StrataStaggeredReveal(
          index: 3,
          child: StrataCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Instead of scrolling',
                        style: theme.textTheme.titleSmall),
                    const Spacer(),
                    ShadIconButton.ghost(
                      icon: const Icon(LucideIcons.plus, size: 17),
                      onPressed: () => _showAddIdeaDialog(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                  segments: const [
                    ButtonSegment(value: '2m', label: Text('2 min')),
                    ButtonSegment(value: '15m', label: Text('15 min')),
                    ButtonSegment(value: '1h', label: Text('1 hour')),
                  ],
                  selected: {_ideaBucket},
                  onSelectionChanged: (s) => setState(() => _ideaBucket = s.first),
                ),
                const SizedBox(height: 10),
                if (ideas.isEmpty)
                  Text('No ideas yet. Tap + to add one.',
                      style: theme.textTheme.bodySmall)
                else
                  for (var i = 0; i < ideas.length; i++) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(ideas[i].title,
                                  style: theme.textTheme.titleSmall),
                              Text(ideas[i].subtitle,
                                  style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                        ShadIconButton.ghost(
                          icon: const Icon(LucideIcons.x, size: 15),
                          onPressed: () => vm.deleteRealLifeIdea(ideas[i].id),
                        ),
                      ],
                    ),
                    if (i < ideas.length - 1) const Divider(height: 10),
                  ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHabitsAndPlansView(
    ThemeData theme,
    ShadColorScheme cs,
    StrataPalette palette,
  ) {
    final vm = widget.viewModel;
    final flowPct = (vm.overallHabitFlow * 100).round();

    return Column(
      key: const ValueKey('mind_habits'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StrataCard(
          child: Row(
            children: [
              StrataRingGauge(
                progress: vm.overallHabitFlow,
                color: palette.body,
                trackColor: cs.muted,
                size: 60,
                strokeWidth: 6,
                label: '$flowPct%',
                sublabel: 'flow',
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Forgiving momentum', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      '${vm.completedHabitsToday} of ${vm.habits.length} done today. Missing 1 day per week never breaks your flow.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              ShadIconButton.ghost(
                icon: const Icon(LucideIcons.plus, size: 18),
                onPressed: () => _showAddHabitDialog(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final group in const ['Morning', 'Daytime', 'Evening']) ...[
          () {
            final groupHabits =
                vm.habits.where((h) => h.timeGroup == group).toList();
            if (groupHabits.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: StrataCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(group.toUpperCase(), style: theme.textTheme.labelSmall),
                    const SizedBox(height: 10),
                    for (var i = 0; i < groupHabits.length; i++) ...[
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => vm.toggleHabit(groupHabits[i].id),
                        onLongPress: () => vm.deleteHabit(groupHabits[i].id),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              StrataRingGauge(
                                progress: vm.habitFlowFor(groupHabits[i].id),
                                color: palette.body,
                                trackColor: cs.muted,
                                size: 34,
                                strokeWidth: 3.5,
                                label:
                                    '${(vm.habitFlowFor(groupHabits[i].id) * 100).round()}',
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  groupHabits[i].title,
                                  style: theme.textTheme.titleSmall,
                                ),
                              ),
                              StrataSpringCheck(
                                isDone: vm.isHabitDoneToday(groupHabits[i].id),
                                activeColor: cs.primary,
                                borderColor: cs.border,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (i < groupHabits.length - 1) const Divider(height: 10),
                    ],
                  ],
                ),
              ),
            );
          }(),
        ],
        Row(
          children: [
            Text('CONNECTED LIFE PYRAMID', style: theme.textTheme.labelSmall),
            const Spacer(),
            ShadButton.ghost(
              size: ShadButtonSize.sm,
              leading: const Icon(LucideIcons.plus, size: 15),
              onPressed: () => _showAddGoalDialog(context),
              child: const Text('Goal'),
            ),
          ],
        ),
        for (final goal in vm.lifeGoals) ...[
          StrataCard(
            leftAccentColor: switch (goal.tier) {
              'Vision' => palette.mind,
              'Quarter' => palette.money,
              _ => palette.body,
            },
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ShadBadge.outline(child: Text(goal.tier)),
                    const Spacer(),
                    ShadButton.ghost(
                      size: ShadButtonSize.sm,
                      onPressed: () => _showUnstickMe(context, goal),
                      child: const Text('Unstick Me'),
                    ),
                    ShadIconButton.ghost(
                      icon: const Icon(LucideIcons.x, size: 15),
                      onPressed: () => vm.deleteLifeGoal(goal.id),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(goal.title, style: theme.textTheme.titleSmall),
                Slider(
                  value: goal.progress,
                  onChanged: (v) => vm.updateLifeGoalProgress(goal.id, v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildJournalView(
    ThemeData theme,
    ShadColorScheme cs,
    StrataPalette palette,
  ) {
    final vm = widget.viewModel;
    final query = _journalSearch.trim().toLowerCase();
    final filtered = query.isEmpty
        ? vm.journalEntries
        : vm.journalEntries
            .where((e) => e.body.toLowerCase().contains(query))
            .toList();

    return Column(
      key: const ValueKey('mind_journal'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StrataCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Brain dump', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              ShadInput(
                controller: _journalController,
                maxLines: 3,
                placeholder:
                    const Text('Unload a thought instead of scrolling...'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  ShadBadge.secondary(child: Text(vm.currentEnergy)),
                  const Spacer(),
                  ShadButton(
                    size: ShadButtonSize.sm,
                    onPressed: () async {
                      final text = _journalController.text.trim();
                      if (text.isEmpty) return;
                      _journalController.clear();
                      await vm.addJournalEntry(text);
                    },
                    child: const Text('Save note'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ShadInput(
          controller: _searchController,
          onChanged: (v) => setState(() => _journalSearch = v),
          leading: Icon(LucideIcons.search, size: 16, color: cs.mutedForeground),
          placeholder: const Text('Search journal offline...'),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          StrataCard(
            backgroundColor: cs.muted,
            child: Text(
              query.isEmpty
                  ? 'Your private offline journal is empty.'
                  : 'No notes match "$query".',
              style: theme.textTheme.bodySmall,
            ),
          )
        else
          for (final entry in filtered) ...[
            StrataCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${entry.dayKey} · ${entry.energy}',
                        style: theme.textTheme.bodySmall,
                      ),
                      const Spacer(),
                      ShadIconButton.ghost(
                        icon: const Icon(LucideIcons.x, size: 15),
                        onPressed: () => vm.deleteJournalEntry(entry.id),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.foreground,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}
