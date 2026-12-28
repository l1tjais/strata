import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/app_settings.dart';
import '../../../../domain/models/strata_module.dart';
import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/strata_card.dart';
import '../../app_state/app_view_model.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _totalSteps = 5;

  final PageController _pageController = PageController();
  late final TextEditingController _nameController;

  int _step = 0;
  late String _themeId;
  late Set<StrataModule> _enabledModules;
  late bool _useMetricUnits;
  late String _currencyCode;
  late int _screenTimeMinutes;

  @override
  void initState() {
    super.initState();
    final s = widget.viewModel.settings;
    _nameController = TextEditingController(text: s.displayName);
    _themeId = s.themeId;
    _enabledModules = Set<StrataModule>.from(s.enabledModules);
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
      duration: const Duration(milliseconds: 300),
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
      enabledModules: _enabledModules,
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
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 40,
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
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: active || done
                                ? scheme.primary
                                : scheme.outline,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildWelcomeStep(theme, scheme),
                  _buildThemeStep(theme, scheme),
                  _buildModulesStep(theme, scheme),
                  _buildPreferencesStep(theme, scheme),
                  _buildSummaryStep(theme, scheme),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(
                    _step == _totalSteps - 1 ? 'Enter Strata' : 'Continue',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeStep(ThemeData theme, ColorScheme scheme) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      children: [
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: scheme.primary.withValues(alpha: 0.3)),
          ),
          child: Icon(Icons.layers_rounded, color: scheme.primary, size: 28),
        ),
        const SizedBox(height: 24),
        Text(
          'Your life, off the\nendless scroll.',
          style: theme.textTheme.displaySmall,
        ),
        const SizedBox(height: 12),
        Text(
          'Strata is a quiet, private space for your focus, health, money, and people — designed to get you oriented fast and back to real life.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 30),
        Text('WHAT SHOULD WE CALL YOU?', style: theme.textTheme.labelSmall),
        const SizedBox(height: 10),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Your first name (optional)',
          ),
        ),
        const SizedBox(height: 22),
        StrataCard(
          padding: const EdgeInsets.all(14),
          backgroundColor: scheme.secondaryContainer.withValues(alpha: 0.6),
          child: Row(
            children: [
              Icon(Icons.lock_outline_rounded, size: 19, color: scheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '100% local-first. Your data lives on your phone — no accounts, no cloud, instant startup.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildThemeStep(ThemeData theme, ColorScheme scheme) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      children: [
        Text('Pick your atmosphere', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Tap any theme to preview it live. You can switch anytime from Settings.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: strataThemes.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.48,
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
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: preset.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? preset.primary : preset.border,
                    width: selected ? 2.2 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: preset.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: preset.secondary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const Spacer(),
                        if (selected)
                          Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: preset.primary,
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
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      preset.isDark ? 'Dark' : 'Light',
                      style: TextStyle(
                        color: preset.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildModulesStep(ThemeData theme, ColorScheme scheme) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      children: [
        Text('Keep only what helps', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Toggle off anything you don\'t need so Strata stays calm and clutter-free.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),
        for (final module in StrataModule.values) ...[
          StrataCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _enabledModules.contains(module)
                        ? scheme.primary.withValues(alpha: 0.14)
                        : scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    module.icon,
                    size: 20,
                    color: _enabledModules.contains(module)
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(module.title, style: theme.textTheme.titleSmall),
                      const SizedBox(height: 3),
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
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildPreferencesStep(ThemeData theme, ColorScheme scheme) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      children: [
        Text('Everyday defaults', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Set your units, currency, and a realistic daily screen-time intention.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        Text('UNITS', style: theme.textTheme.labelSmall),
        const SizedBox(height: 10),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment<bool>(value: true, label: Text('Metric (kg, cm)')),
            ButtonSegment<bool>(value: false, label: Text('Imperial (lbs, in)')),
          ],
          selected: {_useMetricUnits},
          onSelectionChanged: (selection) {
            setState(() => _useMetricUnits = selection.first);
          },
        ),
        const SizedBox(height: 24),
        Text('CURRENCY', style: theme.textTheme.labelSmall),
        const SizedBox(height: 10),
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
        const SizedBox(height: 26),
        Row(
          children: [
            Text('DAILY SCREEN-TIME GOAL', style: theme.textTheme.labelSmall),
            const Spacer(),
            Text(
              _formatGoal(_screenTimeMinutes),
              style: theme.textTheme.titleSmall?.copyWith(color: scheme.primary),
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
                label: _formatGoal(_screenTimeMinutes),
                onChanged: (value) {
                  setState(() => _screenTimeMinutes = value.round());
                },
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

  Widget _buildSummaryStep(ThemeData theme, ColorScheme scheme) {
    final chosenTheme = resolveStrataTheme(_themeId);
    final greetingName = _nameController.text.trim();
    final activeModules =
        StrataModule.values.where(_enabledModules.contains).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      children: [
        Icon(Icons.check_circle_outline_rounded, size: 44, color: scheme.primary),
        const SizedBox(height: 18),
        Text(
          greetingName.isEmpty ? 'You\'re all set.' : 'Welcome, $greetingName.',
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Here is your starting setup. Everything stays offline on your phone and can be changed anytime.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        StrataCard(
          child: Column(
            children: [
              _SummaryRow(label: 'Theme', value: chosenTheme.name),
              const Divider(height: 22),
              _SummaryRow(
                label: 'Units',
                value: _useMetricUnits ? 'Metric (kg, cm)' : 'Imperial (lbs, in)',
              ),
              const Divider(height: 22),
              _SummaryRow(label: 'Currency', value: _currencyCode),
              const Divider(height: 22),
              _SummaryRow(
                label: 'Screen-time goal',
                value: '${_formatGoal(_screenTimeMinutes)} / day',
              ),
              const Divider(height: 22),
              _SummaryRow(
                label: 'Active pillars',
                value: activeModules.isEmpty
                    ? 'Today only'
                    : activeModules.map((m) => m.shortLabel).join(', '),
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
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.titleSmall,
          ),
        ),
      ],
    );
  }
}
