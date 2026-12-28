import 'package:material_ui/material_ui.dart';

import '../../../core/theme/strata_themes.dart';
import '../../app_state/app_view_model.dart';

enum _ThemeFilter { all, dark, light }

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
        final activeId = widget.viewModel.settings.themeId;

        final filtered = strataThemes.where((preset) {
          switch (_filter) {
            case _ThemeFilter.all:
              return true;
            case _ThemeFilter.dark:
              return preset.isDark;
            case _ThemeFilter.light:
              return !preset.isDark;
          }
        }).toList(growable: false);

        return Scaffold(
          appBar: AppBar(title: const Text('Theme Studio')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                '${strataThemes.length} calm atmospheres. Tap any card to apply it instantly across Strata.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              SegmentedButton<_ThemeFilter>(
                segments: const [
                  ButtonSegment(value: _ThemeFilter.all, label: Text('All (12)')),
                  ButtonSegment(value: _ThemeFilter.dark, label: Text('Dark')),
                  ButtonSegment(value: _ThemeFilter.light, label: Text('Light')),
                ],
                selected: {_filter},
                onSelectionChanged: (selection) {
                  setState(() => _filter = selection.first);
                },
              ),
              const SizedBox(height: 20),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.98,
                ),
                itemBuilder: (context, index) {
                  final preset = filtered[index];
                  final selected = preset.id == activeId;

                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => widget.viewModel.setTheme(preset.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: preset.background,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selected ? preset.primary : preset.border,
                          width: selected ? 2.4 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Mini interface preview card inside the swatch.
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: preset.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: preset.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 34,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: preset.textPrimary,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                      ),
                                      const Spacer(),
                                      if (selected)
                                        Icon(
                                          Icons.check_circle_rounded,
                                          size: 16,
                                          color: preset.primary,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    width: 56,
                                    height: 5,
                                    decoration: BoxDecoration(
                                      color: preset.textSecondary
                                          .withValues(alpha: 0.6),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  const Spacer(),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          height: 18,
                                          decoration: BoxDecoration(
                                            color: preset.primary,
                                            borderRadius:
                                                BorderRadius.circular(7),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color: preset.secondary,
                                          borderRadius:
                                              BorderRadius.circular(7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            preset.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: preset.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            preset.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: preset.textSecondary,
                              fontSize: 11.5,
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
