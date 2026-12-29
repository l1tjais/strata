import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../theme/strata_themes.dart';

/// Smooth finite entrance animation (fade + subtle slide + scale) for 120Hz OLED.
class StrataStaggeredReveal extends StatelessWidget {
  const StrataStaggeredReveal({
    super.key,
    required this.child,
    this.index = 0,
  });

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    final delayMs = (index * 45).clamp(0, 270);
    final totalMs = 260 + delayMs;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(
        delayMs / totalMs,
        1.0,
        curve: Curves.easeOutCubic,
      ),
      builder: (context, t, child) {
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 14),
            child: Transform.scale(
              scale: 0.985 + (0.015 * t),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// Smooth rolling number transition for key daily KPIs.
class StrataAnimatedNumber extends StatelessWidget {
  const StrataAnimatedNumber({
    super.key,
    required this.value,
    required this.formatter,
    this.style,
    this.duration = const Duration(milliseconds: 420),
  });

  final double value;
  final String Function(double value) formatter;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: value * 0.85, end: value),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, current, _) {
        return Text(formatter(current), style: style);
      },
    );
  }
}

/// Flexdots-inspired squishy circular checkbox with elastic pop, subtle outer
/// halo pulse on completion, and pure Lucide checkmark.
class StrataSpringCheck extends StatelessWidget {
  const StrataSpringCheck({
    super.key,
    required this.isDone,
    required this.activeColor,
    required this.borderColor,
    this.size = 22,
  });

  final bool isDone;
  final Color activeColor;
  final Color borderColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: isDone ? 1.0 : 0.0),
            duration: const Duration(milliseconds: 360),
            curve: Curves.easeOutCubic,
            builder: (context, halo, _) {
              if (!isDone || halo <= 0 || halo >= 1.0) {
                return const SizedBox.shrink();
              }
              return IgnorePointer(
                child: Transform.scale(
                  scale: 0.9 + (halo * 0.75),
                  child: Opacity(
                    opacity: (1.0 - halo) * 0.45,
                    child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: activeColor, width: 2),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          AnimatedScale(
            scale: isDone ? 1.0 : 0.94,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutBack,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: isDone ? activeColor : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDone ? activeColor : borderColor,
                  width: 2,
                ),
              ),
              child: isDone
                  ? Icon(
                      LucideIcons.check,
                      size: size * 0.62,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Flexdots-inspired subtle radial dot-matrix background with soft edge vignette.
class StrataDotGridBackground extends StatelessWidget {
  const StrataDotGridBackground({
    super.key,
    required this.child,
    this.spacing = 18,
    this.dotRadius = 1.05,
    this.borderRadius = 0,
  });

  final Widget child;
  final double spacing;
  final double dotRadius;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dotColor = cs.mutedForeground.withValues(alpha: isDark ? 0.20 : 0.16);

    final content = Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _DotGridPainter(
                color: dotColor,
                spacing: spacing,
                dotRadius: dotRadius,
              ),
            ),
          ),
        ),
        child,
      ],
    );

    if (borderRadius <= 0) return content;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: content,
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter({
    required this.color,
    required this.spacing,
    required this.dotRadius,
  });

  final Color color;
  final double spacing;
  final double dotRadius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final maxDist = Offset(size.width * 0.55, size.height * 0.55).distance;
    final paint = Paint()..style = PaintingStyle.fill;

    final startX = (size.width % spacing) / 2;
    final startY = (size.height % spacing) / 2;

    for (var x = startX; x <= size.width; x += spacing) {
      for (var y = startY; y <= size.height; y += spacing) {
        final dist = (Offset(x, y) - center).distance;
        final fade = (1.0 - (dist / maxDist)).clamp(0.0, 1.0);
        if (fade <= 0.04) continue;
        paint.color = color.withValues(alpha: color.a * fade * fade);
        canvas.drawCircle(Offset(x, y), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.spacing != spacing ||
        oldDelegate.dotRadius != dotRadius;
  }
}

/// Flexdots-inspired sliding pill segmented tab bar built on `shadcn_ui` tokens.
class StrataGlideTabs<T> extends StatelessWidget {
  const StrataGlideTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.compact = false,
  });

  final List<(T value, String label)> items;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
    final palette = context.strataPalette;
    final idx = items.indexWhere((e) => e.$1 == selected).clamp(0, items.length - 1);
    final count = items.length;
    final alignX = count <= 1 ? 0.0 : -1.0 + (2.0 * idx / (count - 1));
    final radius = compact ? 8.0 : 10.0;
    final pillRadius = compact ? 6.0 : 7.0;
    final pad = compact ? 3.0 : 4.0;
    final vPad = compact ? 5.0 : 8.0;

    return Container(
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
        color: cs.muted,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              alignment: Alignment(alignX, 0),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: FractionallySizedBox(
                widthFactor: 1 / count,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: cs.background,
                    borderRadius: BorderRadius.circular(pillRadius),
                    border: Border.all(color: cs.border, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: palette.shadowColor,
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final item in items)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (item.$1 != selected) {
                        HapticFeedback.selectionClick();
                        onChanged(item.$1);
                      }
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 8 : 6,
                        vertical: vPad,
                      ),
                      child: Center(
                        child: Text(
                          item.$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: compact ? 11.5 : 12.5,
                            fontWeight: item.$1 == selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: item.$1 == selected
                                ? cs.foreground
                                : cs.mutedForeground,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Crisp Lucide icon with finite micro-bounce scale and tiny lift when active.
class StrataAnimatedIcon extends StatelessWidget {
  const StrataAnimatedIcon({
    super.key,
    required this.icon,
    required this.color,
    this.size = 20,
    this.active = false,
  });

  final IconData icon;
  final Color color;
  final double size;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(active),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        final bounce = active
            ? (t < 0.45
                ? 1.0 + (0.14 * (t / 0.45))
                : 1.14 - (0.14 * ((t - 0.45) / 0.55)))
            : 1.0;
        final liftY = active ? -1.5 * (1.0 - (t - 0.5).abs() * 2).clamp(0.0, 1.0) : 0.0;
        return Transform.translate(
          offset: Offset(0, liftY),
          child: Transform.scale(
            scale: bounce,
            child: Icon(icon, size: size, color: color),
          ),
        );
      },
    );
  }
}

/// Flexdots-inspired press-and-hold confirmation button with smooth horizontal
/// progress fill and haptic completion. Uses a bounded finite controller.
class StrataHoldToConfirmButton extends StatefulWidget {
  const StrataHoldToConfirmButton({
    super.key,
    required this.label,
    this.holdingLabel = 'Keep holding…',
    this.icon,
    this.holdDuration = const Duration(milliseconds: 900),
    required this.onConfirmed,
  });

  final String label;
  final String holdingLabel;
  final IconData? icon;
  final Duration holdDuration;
  final VoidCallback onConfirmed;

  @override
  State<StrataHoldToConfirmButton> createState() =>
      _StrataHoldToConfirmButtonState();
}

class _StrataHoldToConfirmButtonState extends State<StrataHoldToConfirmButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.holdDuration,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && !_confirmed) {
          _confirmed = true;
          HapticFeedback.heavyImpact();
          widget.onConfirmed();
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startHold() {
    _confirmed = false;
    HapticFeedback.selectionClick();
    _controller.forward();
  }

  void _cancelHold() {
    if (!_confirmed && _controller.isAnimating) {
      _controller.reverse();
    } else if (!_confirmed && _controller.value > 0) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
    final radius = BorderRadius.circular(8);

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _startHold(),
      onPointerUp: (_) => _cancelHold(),
      onPointerCancel: (_) => _cancelHold(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final progress = _controller.value;
          final isHolding = progress > 0.02;
          return Container(
            width: double.infinity,
            height: 44,
            decoration: BoxDecoration(
              color: cs.card,
              borderRadius: radius,
              border: Border.all(
                color: isHolding ? cs.destructive : cs.border,
                width: 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (progress > 0)
                    Positioned.fill(
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: progress.clamp(0.0, 1.0),
                        child: ColoredBox(
                          color: cs.destructive.withValues(alpha: 0.16),
                        ),
                      ),
                    ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          size: 15,
                          color: isHolding ? cs.destructive : cs.mutedForeground,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        isHolding ? widget.holdingLabel : widget.label,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: isHolding ? cs.destructive : cs.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
