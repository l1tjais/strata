import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/strata_themes.dart';

class StrataCard extends StatefulWidget {
  const StrataCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.backgroundColor,
    this.topAccentColor,
    this.leftAccentColor,
    this.borderRadius = 22,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? backgroundColor;
  final Color? topAccentColor;
  final Color? leftAccentColor;
  final double borderRadius;

  @override
  State<StrataCard> createState() => _StrataCardState();
}

class _StrataCardState extends State<StrataCard> {
  bool _pressed = false;

  void _handleTapDown(TapDownDetails _) {
    if (widget.onTap != null) {
      setState(() => _pressed = true);
    }
  }

  void _handleTapCancel() {
    if (_pressed) setState(() => _pressed = false);
  }

  void _handleTap() {
    if (_pressed) setState(() => _pressed = false);
    if (widget.onTap != null) {
      HapticFeedback.selectionClick();
      widget.onTap!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.strataPalette;
    final radius = BorderRadius.circular(widget.borderRadius);

    Widget content = Padding(padding: widget.padding, child: widget.child);

    if (widget.topAccentColor != null || widget.leftAccentColor != null) {
      content = Stack(
        children: [
          content,
          if (widget.topAccentColor != null)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 3,
              child: ColoredBox(color: widget.topAccentColor!),
            ),
          if (widget.leftAccentColor != null)
            Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              width: 3.5,
              child: ColoredBox(color: widget.leftAccentColor!),
            ),
        ],
      );
    }

    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? scheme.surface,
        borderRadius: radius,
        border: Border.all(color: widget.borderColor ?? palette.border, width: 1),
        boxShadow: palette.shadowColor.a > 0
            ? [
                BoxShadow(
                  color: palette.shadowColor,
                  blurRadius: 14,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: content,
      ),
    );

    if (widget.onTap == null) return card;

    return AnimatedScale(
      scale: _pressed ? 0.975 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _handleTapDown,
        onTapCancel: _handleTapCancel,
        onTap: _handleTap,
        child: card,
      ),
    );
  }
}
