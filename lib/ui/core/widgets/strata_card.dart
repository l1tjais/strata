import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../theme/strata_themes.dart';

/// Crisp `ui.shadcn.com` card built on [ShadTheme] tokens with subtle `1px`
/// border, `12px` radius, Flexdots-inspired touch spotlight highlight, optional
/// accent edge, and tactile press feedback.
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
  Offset? _pointerLocal;
  Size _cardSize = Size.zero;

  void _updatePointer(Offset? local) {
    if (_pointerLocal == local) return;
    setState(() => _pointerLocal = local);
  }

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
    final palette = context.strataPalette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(widget.borderRadius);

    Alignment spotlightAlign = Alignment.center;
    if (_pointerLocal != null && _cardSize.width > 0 && _cardSize.height > 0) {
      final ax = ((_pointerLocal!.dx / _cardSize.width) * 2 - 1).clamp(-1.0, 1.0);
      final ay = ((_pointerLocal!.dy / _cardSize.height) * 2 - 1).clamp(-1.0, 1.0);
      spotlightAlign = Alignment(ax, ay);
    }

    Widget content = Padding(padding: widget.padding, child: widget.child);
    content = Stack(
      children: [
        content,
        if (_pointerLocal != null)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: spotlightAlign,
                    radius: 0.85,
                    colors: [
                      cs.primary.withValues(alpha: isDark ? 0.10 : 0.05),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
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

    final card = LayoutBuilder(
      builder: (context, _) {
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (e) {
            final box = context.findRenderObject() as RenderBox?;
            if (box != null) _cardSize = box.size;
            _updatePointer(e.localPosition);
          },
          onPointerMove: (e) => _updatePointer(e.localPosition),
          onPointerUp: (_) => _updatePointer(null),
          onPointerCancel: (_) => _updatePointer(null),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: widget.backgroundColor ?? cs.card,
              borderRadius: radius,
              border: Border.all(
                color: widget.borderColor ?? cs.border,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: palette.shadowColor,
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: ClipRRect(borderRadius: radius, child: content),
          ),
        );
      },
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
