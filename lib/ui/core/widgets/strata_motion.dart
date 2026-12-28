import 'package:material_ui/material_ui.dart';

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

/// Tactile circular checkbox with smooth spring pop on toggle.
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
    return AnimatedScale(
      scale: isDone ? 1.0 : 0.94,
      duration: const Duration(milliseconds: 220),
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
                Icons.check_rounded,
                size: size * 0.64,
                color: Colors.white,
              )
            : null,
      ),
    );
  }
}
