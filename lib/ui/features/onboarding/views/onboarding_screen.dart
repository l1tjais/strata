import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../domain/models/app_settings.dart';
import '../../../../domain/models/strata_module.dart';
import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/strata_card.dart';
import '../../../core/widgets/strata_duotone_badge.dart';
import '../../../core/widgets/strata_horizon_logo.dart';
import '../../../core/widgets/strata_motion.dart';
import '../../../core/widgets/strata_ring_gauge.dart';
import '../../app_state/app_view_model.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _totalSteps = 6;

  final PageController _pageController = PageController();
  late final TextEditingController _nameController;

  int _step = 0;
  late String _themeId;
  int? _customAccentArgb;
  late Set<StrataModule> _enabledModules;
  late List<String> _focusGoals;
  late List<String> _screenTraps;
  late bool _useMetricUnits;
  late String _currencyCode;
  late int _screenTimeMinutes;

  static const _goalIcons = <String, IconData>{
    'Cut short-form video': LucideIcons.timerOff,
    'Steady fat loss': LucideIcons.trendingDown,
    'Master Revolut / BT': LucideIcons.wallet,
    'Stay closer to people': LucideIcons.users,
    'Better daily rhythm': LucideIcons.sun,
    'Save more money': LucideIcons.piggyBank,
  };

  static const _trapIcons = <String, IconData>{
    'First thing in morning': LucideIcons.alarmClock,
    'While eating': LucideIcons.utensils,
    'Midday dip': LucideIcons.cloudSun,
    'Evening crash': LucideIcons.sofa,
    'Late at night': LucideIcons.moon,
    'PC / TV drift': LucideIcons.monitor,
  };

  @override
  void initState() {
    super.initState();
    final s = widget.viewModel.settings;
    _nameController = TextEditingController(text: s.displayName);
    _themeId = s.themeId;
    _customAccentArgb = s.customAccentArgb;
    _enabledModules = Set<StrataModule>.from(s.enabledModules);
    _focusGoals = List<String>.from(s.focusGoals);
    _screenTraps = List<String>.from(s.screenTraps);
    _useMetricUnits = s.useMetricUnits;
    _currencyCode = s.currencyCode;
    _screenTimeMinutes = s.dailyScreenTimeGoalMinutes;
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _goToStep(int index) {
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    setState(() => _step = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _next() {
    if (_step < _totalSteps - 1) {
      _goToStep(_step + 1);
    } else {
      _finish();
    }
  }

  void _back() {
    if (_step > 0) _goToStep(_step - 1);
  }

  Future<void> _finish() async {
    HapticFeedback.mediumImpact();
    await widget.viewModel.completeOnboarding(
      displayName: _nameController.text,
      themeId: _themeId,
      customAccentArgb: _customAccentArgb,
      enabledModules: _enabledModules,
      focusGoals: _focusGoals,
      screenTraps: _screenTraps,
      useMetricUnits: _useMetricUnits,
      currencyCode: _currencyCode,
      dailyScreenTimeGoalMinutes: _screenTimeMinutes,
    );
  }

  String _formatGoal(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
    final theme = Theme.of(context);
    final palette = context.strataPalette;
    final progress = (_step + 1) / _totalSteps;
    final sunElevation = 0.15 + (_step / (_totalSteps - 1)) * 0.80;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            StrataDotGridBackground(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 44,
                      child: _step > 0
                          ? ShadIconButton.ghost(
                              icon: const Icon(LucideIcons.arrowLeft, size: 18),
                              onPressed: _back,
                            )
                          : null,
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          StrataHorizonLogo(size: 32, sunElevation: sunElevation),
                          const SizedBox(height: 8),
                          ShadProgress(value: progress, minHeight: 4),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 44,
                      child: Text(
                        '${_step + 1}/$_totalSteps',
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildWelcomeStep(theme, cs, palette),
                  _buildGoalsStep(theme, cs, palette),
                  _buildScreenTrapsStep(theme, cs, palette),
                  _buildPillarsStep(theme, cs, palette),
                  _buildThemeStep(theme, cs, palette),
                  _buildPreferencesAndSummaryStep(theme, cs, palette),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: ShadButton(
                width: double.infinity,
                onPressed: _next,
                child: Text(
                  _step == _totalSteps - 1 ? 'Enter Today' : 'Continue',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeStep(
    ThemeData theme,
    ShadColorScheme cs,
    StrataPalette palette,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      children: [
        StrataStaggeredReveal(
          index: 0,
          child: Row(
            children: [
              const StrataHorizonLogo(size: 58, sunElevation: 0.3),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STRATA',
                      style: theme.textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.6,
                        color: cs.foreground,
                      ),
                    ),
                    const SizedBox(height: 3),
                    ShadBadge.secondary(
                      child: Text(
                        isNightTime(DateTime.now())
                            ? 'Sunset mode'
                            : 'Sunrise mode',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        StrataStaggeredReveal(
          index: 1,
          child: Text(
            'Organize life, spend less time on screens.',
            style: theme.textTheme.displaySmall,
          ),
        ),
        const SizedBox(height: 10),
        StrataStaggeredReveal(
          index: 2,
          child: Text(
            'A quick 2-minute setup shapes Mind, Body, Money, and Relationships around your real routine — 100% private on your phone.',
            style: theme.textTheme.bodyLarge?.copyWith(color: cs.mutedForeground),
          ),
        ),
        const SizedBox(height: 24),
        StrataStaggeredReveal(
          index: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('FIRST NAME', style: theme.textTheme.labelSmall),
              const SizedBox(height: 8),
              ShadInput(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                placeholder: const Text('What should Strata call you?'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        StrataStaggeredReveal(
          index: 4,
          child: StrataCard(
            padding: const EdgeInsets.all(14),
            backgroundColor: cs.muted,
            child: Row(
              children: [
                Icon(LucideIcons.shieldCheck, size: 18, color: palette.body),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'No account, no cloud AI, instant startup. Everything stays editable inside What Strata Knows.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGoalsStep(
    ThemeData theme,
    ShadColorScheme cs,
    StrataPalette palette,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      children: [
        Text('GET TO KNOW YOU', style: theme.textTheme.labelSmall),
        const SizedBox(height: 6),
        Text('What matters most right now?', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Pick as many as apply. Strata saves these privately to guide your Today screen.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 18),
        for (var i = 0; i < kStarterFocusGoals.length; i++) ...[
          _SelectableOptionCard(
            icon: _goalIcons[kStarterFocusGoals[i]] ?? LucideIcons.check,
            label: kStarterFocusGoals[i],
            selected: _focusGoals.contains(kStarterFocusGoals[i]),
            onTap: () {
              setState(() {
                final goal = kStarterFocusGoals[i];
                if (_focusGoals.contains(goal)) {
                  _focusGoals.remove(goal);
                } else {
                  _focusGoals.add(goal);
                }
              });
            },
          ),
          if (i < kStarterFocusGoals.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildScreenTrapsStep(
    ThemeData theme,
    ShadColorScheme cs,
    StrataPalette palette,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      children: [
        Text('MIND · SCREEN-TIME', style: theme.textTheme.labelSmall),
        const SizedBox(height: 6),
        Text(
          'When do screen traps happen most?',
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Strata places calm 5-second intention pauses around these moments.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 18),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: kStarterScreenTraps.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.25,
          ),
          itemBuilder: (context, i) {
            final trap = kStarterScreenTraps[i];
            final selected = _screenTraps.contains(trap);
            return StrataCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              borderColor: selected ? cs.foreground : cs.border,
              backgroundColor: selected ? cs.secondary : cs.card,
              onTap: () {
                setState(() {
                  if (selected) {
                    _screenTraps.remove(trap);
                  } else {
                    _screenTraps.add(trap);
                  }
                });
              },
              child: Row(
                children: [
                  Icon(
                    _trapIcons[trap] ?? LucideIcons.smartphone,
                    size: 16,
                    color: selected ? cs.foreground : cs.mutedForeground,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      trap,
                      maxLines: 2,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.foreground,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Text('DAILY PHONE GOAL', style: theme.textTheme.labelSmall),
            const Spacer(),
            ShadBadge.outline(child: Text(_formatGoal(_screenTimeMinutes))),
          ],
        ),
        const SizedBox(height: 8),
        StrataCard(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Column(
            children: [
              Slider(
                value: _screenTimeMinutes.toDouble(),
                min: 30,
                max: 360,
                divisions: 22,
                onChanged: (v) => setState(() => _screenTimeMinutes = v.round()),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('30m', style: theme.textTheme.bodySmall),
                  Text('2h', style: theme.textTheme.bodySmall),
                  Text('6h', style: theme.textTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPillarsStep(
    ThemeData theme,
    ShadColorScheme cs,
    StrataPalette palette,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      children: [
        Text('YOUR PILLARS', style: theme.textTheme.labelSmall),
        const SizedBox(height: 6),
        Text('Keep only what helps', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Toggle off any pillar anytime in Settings to keep your dock minimal.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 18),
        for (final module in StrataModule.values) ...[
          StrataCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            onTap: () {
              setState(() {
                if (_enabledModules.contains(module)) {
                  _enabledModules.remove(module);
                } else {
                  _enabledModules.add(module);
                }
              });
            },
            child: Row(
              children: [
                StrataDuotoneBadge(
                  icon: module.icon,
                  color: palette.colorForPillar(module.id),
                  backgroundColor: palette.softForPillar(module.id),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(module.title, style: theme.textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(module.subtitle, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                ShadSwitch(
                  value: _enabledModules.contains(module),
                  onChanged: (value) {
                    setState(() {
                      if (value) {
                        _enabledModules.add(module);
                      } else {
                        _enabledModules.remove(module);
                      }
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildThemeStep(
    ThemeData theme,
    ShadColorScheme cs,
    StrataPalette palette,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      children: [
        Text('APPEARANCE', style: theme.textTheme.labelSmall),
        const SizedBox(height: 6),
        Text('Pick a shadcn theme', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 14),
        StrataCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              StrataRingGauge(
                progress: 0.72,
                color: palette.mind,
                trackColor: cs.muted,
                size: 52,
                strokeWidth: 5.5,
                label: '72%',
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Live preview', style: theme.textTheme.titleSmall),
                    Text(
                      'Official ui.shadcn.com color tokens.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              ShadButton(
                size: ShadButtonSize.sm,
                onPressed: () {},
                child: const Text('Button'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: strataThemes.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.78,
          ),
          itemBuilder: (context, index) {
            final preset = strataThemes[index];
            final selected = _themeId == preset.id;
            return InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                setState(() => _themeId = preset.id);
                widget.viewModel.setTheme(preset.id);
              },
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: preset.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected ? preset.textPrimary : preset.border,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: preset.defaultAccent,
                            shape: BoxShape.circle,
                            border: Border.all(color: preset.border),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: preset.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: preset.border),
                          ),
                        ),
                        const Spacer(),
                        if (selected)
                          Icon(
                            LucideIcons.check,
                            size: 14,
                            color: preset.textPrimary,
                          ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      preset.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: preset.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Text('CUSTOM PRIMARY', style: theme.textTheme.labelSmall),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final color in kCustomAccentOptions)
              GestureDetector(
                onTap: () {
                  setState(() => _customAccentArgb = color.toARGB32());
                  widget.viewModel.setCustomAccent(color);
                },
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _customAccentArgb == color.toARGB32()
                          ? cs.foreground
                          : cs.border,
                      width: _customAccentArgb == color.toARGB32() ? 2.5 : 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildPreferencesAndSummaryStep(
    ThemeData theme,
    ShadColorScheme cs,
    StrataPalette palette,
  ) {
    final chosenTheme = resolveStrataTheme(_themeId);
    final name = _nameController.text.trim();
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
      children: [
        Text('FINAL DETAILS', style: theme.textTheme.labelSmall),
        const SizedBox(height: 6),
        Text(
          name.isEmpty ? 'Your workspace is ready' : 'Ready, $name',
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 18),
        Text('UNITS', style: theme.textTheme.labelSmall),
        const SizedBox(height: 8),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment<bool>(value: true, label: Text('Metric (kg, cm)')),
            ButtonSegment<bool>(value: false, label: Text('Imperial (lbs, in)')),
          ],
          selected: {_useMetricUnits},
          onSelectionChanged: (s) => setState(() => _useMetricUnits = s.first),
        ),
        const SizedBox(height: 18),
        Text('CURRENCY', style: theme.textTheme.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final code in kSupportedCurrencies)
              ChoiceChip(
                label: Text(code),
                selected: _currencyCode == code,
                onSelected: (_) => setState(() => _currencyCode = code),
              ),
          ],
        ),
        const SizedBox(height: 22),
        StrataCard(
          child: Column(
            children: [
              _SummaryRow(label: 'Theme', value: chosenTheme.name),
              const Divider(height: 20),
              _SummaryRow(
                label: 'Phone goal',
                value: '${_formatGoal(_screenTimeMinutes)} / day',
              ),
              const Divider(height: 20),
              _SummaryRow(
                label: 'Active pillars',
                value: StrataModule.values
                    .where(_enabledModules.contains)
                    .map((m) => m.title)
                    .join(', '),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SelectableOptionCard extends StatelessWidget {
  const _SelectableOptionCard({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
    return StrataCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      borderColor: selected ? cs.foreground : cs.border,
      backgroundColor: selected ? cs.secondary : cs.card,
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: selected ? cs.foreground : cs.mutedForeground,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.titleSmall),
          ),
          StrataSpringCheck(
            isDone: selected,
            activeColor: cs.primary,
            borderColor: cs.border,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value.isEmpty ? 'Today only' : value,
            textAlign: TextAlign.end,
            style: theme.textTheme.titleSmall,
          ),
        ),
      ],
    );
  }
}
