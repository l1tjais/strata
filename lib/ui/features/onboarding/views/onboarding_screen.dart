import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/app_settings.dart';
import '../../../../domain/models/strata_module.dart';
import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/strata_card.dart';
import '../../../core/widgets/strata_duotone_badge.dart';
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

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_totalSteps, (index) {
                        final active = index == _step;
                        final done = index < _step;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: active ? 22 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: active || done ? palette.accent : palette.border,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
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
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: StrataDuotoneBadge(
            icon: Icons.layers_rounded,
            color: palette.mind,
            backgroundColor: palette.mindSoft,
            size: 52,
            iconSize: 26,
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Organize life, spend less time on screens.',
          style: theme.textTheme.displaySmall,
        ),
        const SizedBox(height: 10),
        Text(
          'A quick setup tailors Mind, Body, Money, and Relationships to your real routine — 100% private on your phone.',
          style: theme.textTheme.bodyLarge?.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: 28),
        Text('FIRST NAME', style: theme.textTheme.labelSmall),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'What should Strata call you?',
          ),
        ),
        const SizedBox(height: 20),
        StrataCard(
          padding: const EdgeInsets.all(14),
          backgroundColor: palette.cardAlt,
          child: Row(
            children: [
              Icon(Icons.verified_user_outlined, size: 19, color: palette.body),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'No account, no cloud AI, instant startup. Everything Strata learns stays editable in Memory.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGoalsStep(ThemeData theme, StrataPalette palette) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
      children: [
        Text('GET TO KNOW YOU', style: theme.textTheme.labelSmall),
        const SizedBox(height: 6),
        Text('What matters most right now?', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Pick as many as apply. Strata highlights these inside Today and Memory.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final goal in kStarterFocusGoals)
              FilterChip(
                label: Text(goal),
                selected: _focusGoals.contains(goal),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _focusGoals.add(goal);
                    } else {
                      _focusGoals.remove(goal);
                    }
                  });
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildScreenTrapsStep(ThemeData theme, StrataPalette palette) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
      children: [
        Text('MIND · SCREEN-TIME', style: theme.textTheme.labelSmall),
        const SizedBox(height: 6),
        Text(
          'When do screen traps happen most?',
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Strata will place a calm 5-second intention pause around these moments.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final trap in kStarterScreenTraps)
              FilterChip(
                label: Text(trap),
                selected: _screenTraps.contains(trap),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _screenTraps.add(trap);
                    } else {
                      _screenTraps.remove(trap);
                    }
                  });
                },
              ),
          ],
        ),
        const SizedBox(height: 28),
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
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
      children: [
        Text('YOUR PILLARS', style: theme.textTheme.labelSmall),
        const SizedBox(height: 6),
        Text('Keep only what helps', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Toggle off any pillar anytime in Settings to keep your dock minimal.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        for (final module in StrataModule.values) ...[
          StrataCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            topAccentColor:
                _enabledModules.contains(module) ? palette.colorForPillar(module.id) : null,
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
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
      children: [
        Text('APPEARANCE', style: theme.textTheme.labelSmall),
        const SizedBox(height: 6),
        Text('Choose your look', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Tap any theme to preview it live across Strata.',
          style: theme.textTheme.bodyMedium,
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
            childAspectRatio: 1.55,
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
                padding: const EdgeInsets.all(12),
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
                            width: 11,
                            height: 11,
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
        const SizedBox(height: 18),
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
                  width: 32,
                  height: 32,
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
