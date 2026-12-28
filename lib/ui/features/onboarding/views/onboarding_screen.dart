import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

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
    'Cut short-form video': Icons.timer_off_outlined,
    'Steady fat loss': Icons.trending_down_rounded,
    'Master Revolut / BT': Icons.account_balance_wallet_outlined,
    'Stay closer to people': Icons.people_outline_rounded,
    'Better daily rhythm': Icons.wb_sunny_outlined,
    'Save more money': Icons.savings_outlined,
  };

  static const _trapIcons = <String, IconData>{
    'First thing in morning': Icons.bed_outlined,
    'While eating': Icons.restaurant_outlined,
    'Midday dip': Icons.wb_twilight_rounded,
    'Evening crash': Icons.weekend_outlined,
    'Late at night': Icons.bedtime_outlined,
    'PC / TV drift': Icons.tv_outlined,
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
      duration: const Duration(milliseconds: 320),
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
    final theme = Theme.of(context);
    final palette = context.strataPalette;
    final progress = (_step + 1) / _totalSteps;
    final sunElevation = 0.15 + (_step / (_totalSteps - 1)) * 0.80;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: _step > 0
                        ? IconButton(
                            onPressed: _back,
                            icon: const Icon(Icons.arrow_back_rounded),
                            tooltip: 'Back',
                          )
                        : null,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        StrataHorizonLogo(
                          size: 32,
                          sunElevation: sunElevation,
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: progress),
                            duration: const Duration(milliseconds: 340),
                            curve: Curves.easeOutCubic,
                            builder: (context, val, _) {
                              return LinearProgressIndicator(
                                value: val,
                                minHeight: 4,
                                backgroundColor: palette.border,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(palette.accent),
                              );
                            },
                          ),
                        ),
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
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildWelcomeStep(theme, palette),
                  _buildGoalsStep(theme, palette),
                  _buildScreenTrapsStep(theme, palette),
                  _buildPillarsStep(theme, palette),
                  _buildThemeStep(theme, palette),
                  _buildPreferencesAndSummaryStep(theme, palette),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(
                    _step == _totalSteps - 1 ? 'Enter Today' : 'Continue',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeStep(ThemeData theme, StrataPalette palette) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      children: [
        StrataStaggeredReveal(
          index: 0,
          child: Row(
            children: [
              const StrataHorizonLogo(size: 64, sunElevation: 0.3),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STRATA',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: palette.accent,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isNightTime(DateTime.now())
                          ? 'Sunset mode active'
                          : 'Sunrise mode active',
                      style: theme.textTheme.bodySmall,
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
            style:
                theme.textTheme.bodyLarge?.copyWith(color: palette.textSecondary),
          ),
        ),
        const SizedBox(height: 26),
        StrataStaggeredReveal(
          index: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('FIRST NAME', style: theme.textTheme.labelSmall),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'What should Strata call you?',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        StrataStaggeredReveal(
          index: 4,
          child: StrataCard(
            padding: const EdgeInsets.all(14),
            backgroundColor: palette.cardAlt,
            child: Row(
              children: [
                Icon(Icons.verified_user_outlined, size: 19, color: palette.body),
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

  Widget _buildGoalsStep(ThemeData theme, StrataPalette palette) {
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
            icon: _goalIcons[kStarterFocusGoals[i]] ?? Icons.check_circle_outline,
            label: kStarterFocusGoals[i],
            selected: _focusGoals.contains(kStarterFocusGoals[i]),
            accentColor: palette.accent,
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
          if (i < kStarterFocusGoals.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildScreenTrapsStep(ThemeData theme, StrataPalette palette) {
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
          'Strata will place calm 5-second intention pauses around these moments.',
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
            childAspectRatio: 2.15,
          ),
          itemBuilder: (context, i) {
            final trap = kStarterScreenTraps[i];
            final selected = _screenTraps.contains(trap);
            return StrataCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              borderColor: selected ? palette.mind : palette.border,
              backgroundColor: selected ? palette.mindSoft : theme.colorScheme.surface,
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
                    _trapIcons[trap] ?? Icons.phone_android_rounded,
                    size: 18,
                    color: selected ? palette.mind : palette.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      trap,
                      maxLines: 2,
                      style: theme.textTheme.labelLarge?.copyWith(fontSize: 12),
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
            Text(
              _formatGoal(_screenTimeMinutes),
              style: theme.textTheme.titleSmall?.copyWith(color: palette.mind),
            ),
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

  Widget _buildPillarsStep(ThemeData theme, StrataPalette palette) {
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
            topAccentColor: _enabledModules.contains(module)
                ? palette.colorForPillar(module.id)
                : null,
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
                Switch(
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

  Widget _buildThemeStep(ThemeData theme, StrataPalette palette) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      children: [
        Text('APPEARANCE', style: theme.textTheme.labelSmall),
        const SizedBox(height: 6),
        Text('Choose your look', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 14),
        // Live mini-Today preview
        StrataCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              StrataRingGauge(
                progress: 0.72,
                color: palette.mind,
                trackColor: palette.mindSoft,
                size: 56,
                strokeWidth: 6,
                label: '72%',
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Live preview', style: theme.textTheme.titleSmall),
                    Text(
                      'See how rings and accents feel instantly.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        for (final c in [
                          palette.mind,
                          palette.body,
                          palette.money,
                          palette.relationships,
                        ])
                          Container(
                            width: 18,
                            height: 6,
                            margin: const EdgeInsets.only(right: 5),
                            decoration: BoxDecoration(
                              color: c,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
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
            childAspectRatio: 1.65,
          ),
          itemBuilder: (context, index) {
            final preset = strataThemes[index];
            final selected = _themeId == preset.id;
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                setState(() => _themeId = preset.id);
                widget.viewModel.setTheme(preset.id);
              },
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: preset.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? preset.defaultAccent : preset.border,
                    width: selected ? 2.2 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        for (final c in [
                          preset.mind,
                          preset.body,
                          preset.money,
                          preset.relationships,
                        ])
                          Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.only(right: 5),
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                            ),
                          ),
                        const Spacer(),
                        if (selected)
                          Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: preset.defaultAccent,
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
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      preset.isDark ? 'Dark' : 'Light',
                      style: TextStyle(
                        color: preset.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Text('CUSTOM ACCENT', style: theme.textTheme.labelSmall),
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
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _customAccentArgb == color.toARGB32()
                          ? palette.textPrimary
                          : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildPreferencesAndSummaryStep(ThemeData theme, StrataPalette palette) {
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
        Text('CURRENCY (SINGLE CURRENCY)', style: theme.textTheme.labelSmall),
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
    required this.accentColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.strataPalette;
    return StrataCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      borderColor: selected ? accentColor : palette.border,
      backgroundColor:
          selected ? accentColor.withValues(alpha: 0.08) : Theme.of(context).colorScheme.surface,
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20, color: selected ? accentColor : palette.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.titleSmall),
          ),
          StrataSpringCheck(
            isDone: selected,
            activeColor: accentColor,
            borderColor: palette.border,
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
