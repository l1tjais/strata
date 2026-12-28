import 'package:material_ui/material_ui.dart';

bool isNightTime(DateTime time) => time.hour < 6 || time.hour >= 19;

/// Layered-horizon Strata emblem: golden **Sunrise** by day, coral-twilight
/// **Sunset** at night. Uses a finite [TweenAnimationBuilder] so widget tests
/// settle cleanly without infinite animation loops.
class StrataHorizonLogo extends StatelessWidget {
  const StrataHorizonLogo({
    super.key,
    this.size = 40,
    this.isNightOverride,
    this.sunElevation = 0.7,
    this.animate = true,
  });

  final double size;
  final bool? isNightOverride;
  final double sunElevation;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final isNight = isNightOverride ?? isNightTime(DateTime.now());
    final clamped = sunElevation.clamp(0.0, 1.0);

    return SizedBox(
      width: size,
      height: size,
      child: animate
          ? TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: (clamped - 0.25).clamp(0.0, 1.0), end: clamped),
              duration: const Duration(milliseconds: 520),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return CustomPaint(
                  painter: _HorizonLogoPainter(
                    isNight: isNight,
                    sunElevation: value,
                  ),
                );
              },
            )
          : CustomPaint(
              painter: _HorizonLogoPainter(
                isNight: isNight,
                sunElevation: clamped,
              ),
            ),
    );
  }
}

class _HorizonLogoPainter extends CustomPainter {
  _HorizonLogoPainter({
    required this.isNight,
    required this.sunElevation,
  });

  final bool isNight;
  final double sunElevation;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(w * 0.28));

    // Backdrop gradient (day sunrise vs twilight sunset).
    final bgGradient = isNight
        ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0E1428), Color(0xFF212442), Color(0xFF3A203B)],
          )
        : const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF8E8), Color(0xFFFFE9CF), Color(0xFFEAF0FF)],
          );

    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(rect, Paint()..shader = bgGradient.createShader(rect));

    // Subtle twilight stars at night.
    if (isNight) {
      final starPaint = Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.85);
      canvas.drawCircle(Offset(w * 0.26, h * 0.24), w * 0.028, starPaint);
      canvas.drawCircle(Offset(w * 0.76, h * 0.19), w * 0.022, starPaint);
    }

    // Sun position drifts cleanly across horizon bands based on sunElevation.
    final sunRadius = w * 0.22;
    final minCy = h * 0.54; // tucked near horizon
    final maxCy = h * 0.34; // lifted above horizon
    final cy = isNight
        ? maxCy + (minCy - maxCy) * (0.45 + (1 - sunElevation) * 0.55)
        : minCy - (minCy - maxCy) * sunElevation;
    final center = Offset(w * 0.5, cy);

    // Soft outer solar halo.
    canvas.drawCircle(
      center,
      sunRadius * 1.48,
      Paint()
        ..color = (isNight ? const Color(0xFFF43F5E) : const Color(0xFFF59E0B))
            .withValues(alpha: isNight ? 0.28 : 0.22),
    );

    // Sun disc gradient.
    final sunRect = Rect.fromCircle(center: center, radius: sunRadius);
    final sunShader = (isNight
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFB923C), Color(0xFFF43F5E)],
              )
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
              ))
        .createShader(sunRect);
    canvas.drawCircle(center, sunRadius, Paint()..shader = sunShader);

    // Clip below horizon line cleanly so the sun rises/sets behind strata bands.
    final bands = isNight
        ? const [
            (0.55, 0.70, Color(0xFF3E5185)),
            (0.68, 0.58, Color(0xFF2A375D)),
            (0.81, 0.44, Color(0xFF1A233D)),
          ]
        : const [
            (0.55, 0.70, Color(0xFF2E5BFF)),
            (0.68, 0.58, Color(0xFF5B82FF)),
            (0.81, 0.44, Color(0xFF96B4FF)),
          ];

    // Mask space beneath top band so sun doesn't peek between bands.
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.58, w, h * 0.45),
      Paint()
        ..color = isNight ? const Color(0xFF12182B) : const Color(0xFFEAF0FF),
    );

    final bandHeight = h * 0.088;
    for (final band in bands) {
      final topY = h * band.$1;
      final bandWidth = w * band.$2;
      final left = (w - bandWidth) / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, topY, bandWidth, bandHeight),
          Radius.circular(bandHeight / 2),
        ),
        Paint()..color = band.$3,
      );
    }

    canvas.restore();

    // Subtle crisp hairline frame.
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = (isNight ? Colors.white : const Color(0xFF111827))
            .withValues(alpha: isNight ? 0.12 : 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _HorizonLogoPainter oldDelegate) {
    return oldDelegate.isNight != isNight ||
        oldDelegate.sunElevation != sunElevation;
  }
}
