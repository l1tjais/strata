import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../theme/strata_themes.dart';

/// Crisp `ui.shadcn.com` card built on [ShadTheme] tokens with subtle `1px`
/// border, `12px` radius, optional accent edge, and tactile press feedback.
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
    this.borderRadius = 12,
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

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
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
              height: 2.5,
              child: ColoredBox(color: widget.topAccentColor!),
            ),
          if (widget.leftAccentColor != null)
            Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              width: 3,
              child: ColoredBox(color: widget.leftAccentColor!),
            ),
        ],
      );
    }

    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? cs.card,
        borderRadius: radius,
        border: Border.all(color: widget.borderColor ?? cs.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: palette.shadowColor,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: radius, child: content),
    );

    if (widget.onTap == null) return card;

    return AnimatedScale(
      scale: _pressed ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () {
          setState(() => _pressed = false);
          HapticFeedback.selectionClick();
          widget.onTap!();
        },
        child: card,
      ),
    );
  }
}
