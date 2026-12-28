import 'package:material_ui/material_ui.dart';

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
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 36),
            children: [
              StrataCard(
                padding: EdgeInsets.zero,
                child: SwitchListTile(
                  secondary: const Icon(Icons.brightness_auto_outlined),
                  title: Text(
                    'Auto day / night switch',
                    style: theme.textTheme.titleSmall,
                  ),
                  subtitle: Text(
                    'Daylight Crisp (06:00–19:00) · Graphite Vivid at night.',
                    style: theme.textTheme.bodySmall,
                  ),
                  value: settings.autoDayNightTheme,
                  onChanged: (enabled) => widget.viewModel.setAutoDayNight(enabled),
                ),
              ),
              const SizedBox(height: 18),
              Text('CUSTOM PRIMARY ACCENT', style: theme.textTheme.labelSmall),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final color in kCustomAccentOptions)
                    GestureDetector(
                      onTap: () => widget.viewModel.setCustomAccent(color),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: settings.customAccentArgb == color.toARGB32()
                                ? palette.textPrimary
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                      ),
                    ),
                  if (settings.customAccentArgb != null)
                    TextButton(
                      onPressed: () => widget.viewModel.setCustomAccent(null),
                      child: const Text('Reset'),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              SegmentedButton<_ThemeFilter>(
                segments: const [
                  ButtonSegment(value: _ThemeFilter.all, label: Text('All (8)')),
                  ButtonSegment(value: _ThemeFilter.light, label: Text('Light')),
                  ButtonSegment(value: _ThemeFilter.dark, label: Text('Dark')),
                ],
                selected: {_filter},
                onSelectionChanged: (s) => setState(() => _filter = s.first),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 11,
                  mainAxisSpacing: 11,
                  childAspectRatio: 1.15,
                ),
                itemBuilder: (context, index) {
                  final preset = filtered[index];
                  final selected =
                      !settings.autoDayNightTheme && preset.id == activeId;

                  return InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => widget.viewModel.setTheme(preset.id),
                    child: Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: preset.background,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? preset.defaultAccent : preset.border,
                          width: selected ? 2.2 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: preset.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: preset.border),
                            ),
                            child: Row(
                              children: [
                                for (final c in [
                                  preset.mind,
                                  preset.body,
                                  preset.money,
                                  preset.relationships,
                                ])
                                  Container(
                                    width: 12,
                                    height: 12,
                                    margin: const EdgeInsets.only(right: 6),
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
                          ),
                          const Spacer(),
                          Text(
                            preset.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: preset.textPrimary,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            preset.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: preset.textSecondary,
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
