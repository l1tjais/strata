import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../domain/models/strata_module.dart';
import 'strata_motion.dart';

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
    final cs = ShadTheme.of(context).colorScheme;

    final dockModules = enabledModules.take(3).toList(growable: false);
    final leftSlot = dockModules.isNotEmpty ? dockModules[0] : null;
    final rightSlot1 = dockModules.length > 1 ? dockModules[1] : null;
    final rightSlot2 = dockModules.length > 2 ? dockModules[2] : null;

    return Container(
      decoration: BoxDecoration(
        color: cs.background,
        border: Border(top: BorderSide(color: cs.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _DockTab(
                      icon: LucideIcons.sun,
                      label: 'Today',
                      selected: currentLocation == '/today',
                      onTap: () => onSelectRoute('/today'),
                    ),
                  ),
                  Expanded(
                    child: leftSlot != null
                        ? _DockTab(
                            icon: leftSlot.icon,
                            label: leftSlot.shortLabel,
                            selected: currentLocation == leftSlot.routePath,
                            onTap: () => onSelectRoute(leftSlot.routePath),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(width: 68),
                  Expanded(
                    child: rightSlot1 != null
                        ? _DockTab(
                            icon: rightSlot1.icon,
                            label: rightSlot1.shortLabel,
                            selected: currentLocation == rightSlot1.routePath,
                            onTap: () => onSelectRoute(rightSlot1.routePath),
                          )
                        : const SizedBox.shrink(),
                  ),
                  Expanded(
                    child: rightSlot2 != null
                        ? _DockTab(
                            icon: rightSlot2.icon,
                            label: rightSlot2.shortLabel,
                            selected: currentLocation == rightSlot2.routePath,
                            onTap: () => onSelectRoute(rightSlot2.routePath),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
              Positioned(
                top: -14,
                left: 0,
                right: 0,
                child: Center(
                  child: _CenterPlusButton(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.primaryForeground,
                    ringColor: cs.background,
                    borderColor: cs.primary,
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
    final color = selected ? cs.foreground : cs.mutedForeground;

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            width: selected ? 18 : 0,
            height: 2,
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              color: selected ? cs.foreground : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
            decoration: BoxDecoration(
              color: selected ? cs.secondary : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: StrataAnimatedIcon(
              icon: icon,
              size: 19,
              color: color,
              active: selected,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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
    required this.backgroundColor,
    required this.foregroundColor,
    required this.ringColor,
    required this.borderColor,
    required this.onTap,
  });

  final Color backgroundColor;
  final Color foregroundColor;
  final Color ringColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  State<_CenterPlusButton> createState() => _CenterPlusButtonState();
}

class _CenterPlusButtonState extends State<_CenterPlusButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.92 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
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
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: widget.backgroundColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _pressed ? widget.borderColor : widget.ringColor,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: _pressed
                      ? widget.borderColor.withValues(alpha: 0.32)
                      : Colors.black.withValues(alpha: 0.14),
                  blurRadius: _pressed ? 16 : 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: AnimatedRotation(
              turns: _pressed ? 0.06 : 0.0,
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutBack,
              child: Icon(
                LucideIcons.plus,
                size: 24,
                color: widget.foregroundColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
