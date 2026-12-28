import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/strata_module.dart';
import '../theme/strata_themes.dart';

class StrataCenterDock extends StatelessWidget {
  const StrataCenterDock({
    super.key,
    required this.enabledModules,
    required this.currentLocation,
    required this.onSelectRoute,
    required this.onQuickCapture,
  });

  final List<StrataModule> enabledModules;
  final String currentLocation;
  final ValueChanged<String> onSelectRoute;
  final VoidCallback onQuickCapture;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.strataPalette;

    final dockModules = enabledModules.take(3).toList(growable: false);
    final leftSlot = dockModules.isNotEmpty ? dockModules[0] : null;
    final rightSlot1 = dockModules.length > 1 ? dockModules[1] : null;
    final rightSlot2 = dockModules.length > 2 ? dockModules[2] : null;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.96),
        border: Border(top: BorderSide(color: palette.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _DockTab(
                      icon: Icons.wb_sunny_outlined,
                      selectedIcon: Icons.wb_sunny_rounded,
                      label: 'Today',
                      activeColor: palette.accent,
                      selected: currentLocation == '/today',
                      onTap: () => onSelectRoute('/today'),
                    ),
                  ),
                  Expanded(
                    child: leftSlot != null
                        ? _DockTab(
                            icon: leftSlot.icon,
                            selectedIcon: leftSlot.selectedIcon,
                            label: leftSlot.shortLabel,
                            activeColor: palette.colorForPillar(leftSlot.id),
                            selected: currentLocation == leftSlot.routePath,
                            onTap: () => onSelectRoute(leftSlot.routePath),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(width: 72),
                  Expanded(
                    child: rightSlot1 != null
                        ? _DockTab(
                            icon: rightSlot1.icon,
                            selectedIcon: rightSlot1.selectedIcon,
                            label: rightSlot1.shortLabel,
                            activeColor: palette.colorForPillar(rightSlot1.id),
                            selected: currentLocation == rightSlot1.routePath,
                            onTap: () => onSelectRoute(rightSlot1.routePath),
                          )
                        : const SizedBox.shrink(),
                  ),
                  Expanded(
                    child: rightSlot2 != null
                        ? _DockTab(
                            icon: rightSlot2.icon,
                            selectedIcon: rightSlot2.selectedIcon,
                            label: rightSlot2.shortLabel,
                            activeColor: palette.colorForPillar(rightSlot2.id),
                            selected: currentLocation == rightSlot2.routePath,
                            onTap: () => onSelectRoute(rightSlot2.routePath),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
              Positioned(
                top: -16,
                left: 0,
                right: 0,
                child: Center(
                  child: _CenterPlusButton(
                    color: palette.accent,
                    borderColor: scheme.surface,
                    onTap: onQuickCapture,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockTab extends StatelessWidget {
  const _DockTab({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.activeColor,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final Color activeColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.strataPalette;
    final color = selected ? activeColor : palette.textSecondary;

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: selected ? 20 : 0,
            height: 3,
            margin: const EdgeInsets.only(bottom: 5),
            decoration: BoxDecoration(
              color: selected ? activeColor : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          AnimatedScale(
            scale: selected ? 1.08 : 1.0,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutBack,
            child: Icon(selected ? selectedIcon : icon, size: 22, color: color),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _CenterPlusButton extends StatefulWidget {
  const _CenterPlusButton({
    required this.color,
    required this.borderColor,
    required this.onTap,
  });

  final Color color;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  State<_CenterPlusButton> createState() => _CenterPlusButtonState();
}

class _CenterPlusButtonState extends State<_CenterPlusButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final onColor = ThemeData.estimateBrightnessForColor(widget.color) ==
            Brightness.dark
        ? Colors.white
        : const Color(0xFF111318);

    return AnimatedScale(
      scale: _pressed ? 0.90 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutBack,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () {
          setState(() => _pressed = false);
          HapticFeedback.mediumImpact();
          widget.onTap();
        },
        child: Semantics(
          button: true,
          label: 'Quick Capture',
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
              border: Border.all(color: widget.borderColor, width: 3.5),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.34),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(Icons.add_rounded, size: 30, color: onColor),
          ),
        ),
      ),
    );
  }
}
