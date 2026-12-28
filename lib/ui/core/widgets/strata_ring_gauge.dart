import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class StrataRingGauge extends StatelessWidget {
  const StrataRingGauge({
    super.key,
    required this.progress,
    required this.color,
    required this.trackColor,
    this.size = 88,
    this.strokeWidth = 8.5,
    this.label,
    this.sublabel,
    this.center,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double size;
  final double strokeWidth;
  final String? label;
  final String? sublabel;
  final Widget? center;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clamped = progress.clamp(0.0, 1.0);

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: clamped),
        duration: const Duration(milliseconds: 620),
        curve: Curves.easeOutCubic,
        builder: (context, animatedValue, _) {
          return CustomPaint(
            painter: _RingPainter(
              progress: animatedValue,
              color: color,
              trackColor: trackColor,
              strokeWidth: strokeWidth,
            ),
            child: Center(
              child: center ??
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (label != null)
                        Text(
                          label!,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: size >= 82 ? 16.5 : 12,
                            fontWeight: FontWeight.w700,
                            height: 1.05,
                          ),
                        ),
                      if (sublabel != null)
                        Text(
                          sublabel!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 10,
                            height: 1.15,
                          ),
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

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final valuePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        valuePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
