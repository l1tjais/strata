import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/strata_themes.dart';
import '../../../core/widgets/strata_card.dart';
import '../../app_state/app_view_model.dart';

enum _ThemeFilter { all, light, dark }

class ThemeStudioScreen extends StatefulWidget {
  const ThemeStudioScreen({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  State<ThemeStudioScreen> createState() => _ThemeStudioScreenState();
}

class _ThemeStudioScreenState extends State<ThemeStudioScreen> {
  _ThemeFilter _filter = _ThemeFilter.all;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final cs = ShadTheme.of(context).colorScheme;
        final theme = Theme.of(context);
        final palette = context.strataPalette;
        final settings = widget.viewModel.settings;
        final activeId = widget.viewModel.activeTheme.id;

        final filtered = strataThemes.where((preset) {
          switch (_filter) {
            case _ThemeFilter.all:
              return true;
            case _ThemeFilter.light:
              return !preset.isDark;
            case _ThemeFilter.dark:
              return preset.isDark;
          }
        }).toList(growable: false);

        return Scaffold(
          appBar: AppBar(title: const Text('Theme Studio')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
            children: [
              StrataCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.sunMoon,
                      size: 18,
                      color: cs.mutedForeground,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Auto day / night switch',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Zinc Light (06:00–19:00) · Zinc Dark at night.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    ShadSwitch(
                      value: settings.autoDayNightTheme,
                      onChanged: (enabled) =>
                          widget.viewModel.setAutoDayNight(enabled),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text('CUSTOM PRIMARY ACCENT', style: theme.textTheme.labelSmall),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final color in kCustomAccentOptions)
                    GestureDetector(
                      onTap: () => widget.viewModel.setCustomAccent(color),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: settings.customAccentArgb == color.toARGB32()
                                ? cs.foreground
                                : cs.border,
                            width: settings.customAccentArgb == color.toARGB32()
                                ? 2.5
                                : 1,
                          ),
                        ),
                      ),
                    ),
                  if (settings.customAccentArgb != null)
                    ShadButton.ghost(
                      size: ShadButtonSize.sm,
                      onPressed: () => widget.viewModel.setCustomAccent(null),
                      child: const Text('Reset'),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: cs.muted,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    for (final item in [
                      (_ThemeFilter.all, 'All (${strataThemes.length})'),
                      (_ThemeFilter.light, 'Light'),
                      (_ThemeFilter.dark, 'Dark'),
                    ])
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _filter = item.$1),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _filter == item.$1
                                  ? cs.background
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(7),
                              boxShadow: _filter == item.$1
                                  ? [
                                      BoxShadow(
                                        color: palette.shadowColor,
                                        blurRadius: 4,
                                        offset: const Offset(0, 1),
                                      ),
                                    ]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              item.$2,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: _filter == item.$1
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: _filter == item.$1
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
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.15,
                ),
                itemBuilder: (context, index) {
                  final preset = filtered[index];
                  final presetCs = preset.baseColorScheme();
                  final selected =
                      !settings.autoDayNightTheme && preset.id == activeId;

                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => widget.viewModel.setTheme(preset.id),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: presetCs.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? presetCs.primary : presetCs.border,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: presetCs.card,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: presetCs.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 14,
                                  height: 14,
                                  margin: const EdgeInsets.only(right: 5),
                                  decoration: BoxDecoration(
                                    color: presetCs.primary,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                for (final c in [
                                  preset.mind,
                                  preset.body,
                                  preset.money,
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
                                    LucideIcons.check,
                                    size: 14,
                                    color: presetCs.primary,
                                  ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Text(
                            preset.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: presetCs.foreground,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            preset.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: presetCs.mutedForeground,
                              fontSize: 11,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
