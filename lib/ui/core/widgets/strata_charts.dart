import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/strata_themes.dart';

/// Smooth, interactive cubic Bézier line chart with tap + horizontal drag
/// scrubbing, vertical crosshair, optional raw secondary dots, and goal line.
class StrataInteractiveLineChart extends StatefulWidget {
  const StrataInteractiveLineChart({
    super.key,
    required this.values,
    required this.labels,
    required this.lineColor,
    this.secondaryValues,
    this.secondaryDotColor,
    this.goalValue,
    this.goalLabel,
    this.selectedIndex,
    this.onSelectedIndexChanged,
    this.valueFormatter,
    this.height = 152,
  });

  final List<double> values;
  final List<String> labels;
  final Color lineColor;
  final List<double>? secondaryValues;
  final Color? secondaryDotColor;
  final double? goalValue;
  final String? goalLabel;
  final int? selectedIndex;
  final ValueChanged<int>? onSelectedIndexChanged;
  final String Function(double)? valueFormatter;
  final double height;

  @override
  State<StrataInteractiveLineChart> createState() =>
      _StrataInteractiveLineChartState();
}

class _StrataInteractiveLineChartState
    extends State<StrataInteractiveLineChart> {
  late int _activeIndex;

  @override
  void initState() {
    super.initState();
    _activeIndex =
        widget.selectedIndex ?? math.max(0, widget.values.length - 1);
  }

  @override
  void didUpdateWidget(covariant StrataInteractiveLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != null &&
        widget.selectedIndex != _activeIndex) {
      _activeIndex = widget.selectedIndex!.clamp(0, widget.values.length - 1);
    } else if (_activeIndex >= widget.values.length) {
      _activeIndex = math.max(0, widget.values.length - 1);
    }
  }

  void _scrub(double localX, double totalWidth) {
    if (widget.values.length < 2) return;
    const padLeft = 36.0;
    const padRight = 14.0;
    final usable = math.max(1.0, totalWidth - padLeft - padRight);
    final ratio = ((localX - padLeft) / usable).clamp(0.0, 1.0);
    final nextIdx = (ratio * (widget.values.length - 1)).round();
    if (nextIdx != _activeIndex) {
      HapticFeedback.selectionClick();
      setState(() => _activeIndex = nextIdx);
      widget.onSelectedIndexChanged?.call(nextIdx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.strataPalette;
    final cardColor = Theme.of(context).colorScheme.surface;

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => _scrub(d.localPosition.dx, constraints.maxWidth),
            onHorizontalDragStart: (d) =>
                _scrub(d.localPosition.dx, constraints.maxWidth),
            onHorizontalDragUpdate: (d) =>
                _scrub(d.localPosition.dx, constraints.maxWidth),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.15, end: 1.0),
              duration: const Duration(milliseconds: 620),
              curve: Curves.easeOutCubic,
              builder: (context, drawProgress, _) {
                return CustomPaint(
                  painter: _InteractiveLinePainter(
                    values: widget.values,
                    labels: widget.labels,
                    secondaryValues: widget.secondaryValues,
                    secondaryDotColor: widget.secondaryDotColor ?? palette.coral,
                    goalValue: widget.goalValue,
                    goalLabel: widget.goalLabel,
                    lineColor: widget.lineColor,
                    gridColor: palette.border,
                    labelColor: palette.textSecondary,
                    surfaceColor: cardColor,
                    selectedIndex: _activeIndex,
                    drawProgress: drawProgress,
                    valueFormatter: widget.valueFormatter,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _InteractiveLinePainter extends CustomPainter {
  _InteractiveLinePainter({
    required this.values,
    required this.labels,
    required this.secondaryValues,
    required this.secondaryDotColor,
    required this.goalValue,
    required this.goalLabel,
    required this.lineColor,
    required this.gridColor,
    required this.labelColor,
    required this.surfaceColor,
    required this.selectedIndex,
    required this.drawProgress,
    required this.valueFormatter,
  });

  final List<double> values;
  final List<String> labels;
  final List<double>? secondaryValues;
  final Color secondaryDotColor;
  final double? goalValue;
  final String? goalLabel;
  final Color lineColor;
  final Color gridColor;
  final Color labelColor;
  final Color surfaceColor;
  final int selectedIndex;
  final double drawProgress;
  final String Function(double)? valueFormatter;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    const padLeft = 36.0;
    const padRight = 14.0;
    const padTop = 26.0;
    const padBottom = 24.0;

    final chartW = size.width - padLeft - padRight;
    final chartH = size.height - padTop - padBottom;

    final all = <double>[
      ...values,
      ...?secondaryValues,
      ?goalValue,
    ];
    final rawMin = all.reduce(math.min);
    final rawMax = all.reduce(math.max);
    final span = math.max(1e-3, rawMax - rawMin);
    final minV = rawMin - span * 0.14;
    final maxV = rawMax + span * 0.14;

    double dx(int i) {
      if (values.length == 1) return padLeft + chartW / 2;
      return padLeft + (i / (values.length - 1)) * chartW;
    }

    double dy(double v) =>
        padTop + chartH - ((v - minV) / (maxV - minV)) * chartH;

    // Horizontal subtle dashed gridlines + Y labels.
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.8)
      ..strokeWidth = 1;
    final labelStyle = TextStyle(
      fontSize: 10,
      color: labelColor,
      fontWeight: FontWeight.w500,
    );

    for (final frac in const [0.0, 0.5, 1.0]) {
      final yVal = minV + (maxV - minV) * frac;
      final y = dy(yVal);
      _drawDashedLine(
        canvas,
        Offset(padLeft, y),
        Offset(size.width - padRight, y),
        gridPaint,
        dash: 4,
        gap: 4,
      );
      final text = valueFormatter != null
          ? valueFormatter!(yVal)
          : yVal.toStringAsFixed(yVal.abs() >= 100 ? 0 : 1);
      final tp = TextPainter(
        text: TextSpan(text: text, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    // Optional dashed goal reference line.
    if (goalValue != null) {
      final gy = dy(goalValue!);
      _drawDashedLine(
        canvas,
        Offset(padLeft, gy),
        Offset(size.width - padRight, gy),
        Paint()
          ..color = lineColor.withValues(alpha: 0.55)
          ..strokeWidth = 1.2,
        dash: 5,
        gap: 4,
      );
      if (goalLabel != null) {
        final gp = TextPainter(
          text: TextSpan(
            text: goalLabel!,
            style: TextStyle(
              fontSize: 9.5,
              color: lineColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        gp.paint(canvas, Offset(size.width - padRight - gp.width, gy - gp.height - 2));
      }
    }

    // Build smooth cubic Bézier path through points.
    final pts = List.generate(values.length, (i) => Offset(dx(i), dy(values[i])));
    final linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = i > 0 ? pts[i - 1] : pts[i];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = i + 2 < pts.length ? pts[i + 2] : pts[i + 1];

      final cp1 = Offset(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
      );
      final cp2 = Offset(
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
      );
      linePath.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p2.dx, p2.dy);
    }

    // Clip horizontally for smooth draw-in animation.
    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(
        padLeft - 8,
        0,
        (chartW + 16) * drawProgress,
        size.height,
      ),
    );

    final fillPath = Path.from(linePath)
      ..lineTo(pts.last.dx, padTop + chartH)
      ..lineTo(pts.first.dx, padTop + chartH)
      ..close();
    final fillShader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        lineColor.withValues(alpha: 0.24),
        lineColor.withValues(alpha: 0.0),
      ],
    ).createShader(Rect.fromLTWH(padLeft, padTop, chartW, chartH));
    canvas.drawPath(fillPath, Paint()..shader = fillShader);

    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..strokeWidth = 3.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Raw secondary dots (e.g. daily scale noise behind smoothed trend).
    if (secondaryValues != null) {
      for (var i = 0; i < secondaryValues!.length && i < values.length; i++) {
        canvas.drawCircle(
          Offset(dx(i), dy(secondaryValues![i])),
          3.4,
          Paint()..color = secondaryDotColor.withValues(alpha: 0.45),
        );
      }
    }
    canvas.restore();

    // Active scrub crosshair + glowing halo dot.
    final clampedIdx = selectedIndex.clamp(0, pts.length - 1);
    final activePt = pts[clampedIdx];
    _drawDashedLine(
      canvas,
      Offset(activePt.dx, padTop),
      Offset(activePt.dx, padTop + chartH),
      Paint()
        ..color = lineColor.withValues(alpha: 0.45)
        ..strokeWidth = 1.2,
      dash: 3,
      gap: 3,
    );
    canvas.drawCircle(
      activePt,
      10,
      Paint()..color = lineColor.withValues(alpha: 0.22),
    );
    canvas.drawCircle(activePt, 5.8, Paint()..color = surfaceColor);
    canvas.drawCircle(activePt, 4.1, Paint()..color = lineColor);

    // Floating Flexdots-style scrub tooltip pill above the active point.
    final activeVal = values[clampedIdx];
    final formattedVal = valueFormatter != null
        ? valueFormatter!(activeVal)
        : activeVal.toStringAsFixed(activeVal.abs() >= 100 ? 0 : 1);
    final activeLbl = clampedIdx < labels.length ? labels[clampedIdx] : '';
    final tipText = activeLbl.isEmpty ? formattedVal : '$activeLbl · $formattedVal';
    final tipPainter = TextPainter(
      text: TextSpan(
        text: tipText,
        style: TextStyle(
          fontSize: 10,
          color: lineColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final pillW = tipPainter.width + 12;
    final pillH = tipPainter.height + 6;
    final pillLeft = (activePt.dx - pillW / 2)
        .clamp(padLeft, math.max(padLeft, size.width - padRight - pillW))
        .toDouble();
    final pillTop = math.max(2.0, activePt.dy - 30);
    final pillRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(pillLeft, pillTop, pillW, pillH),
      const Radius.circular(6),
    );
    canvas.drawRRect(pillRect, Paint()..color = surfaceColor);
    canvas.drawRRect(
      pillRect,
      Paint()
        ..color = gridColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    tipPainter.paint(canvas, Offset(pillLeft + 6, pillTop + 3));

    // Sparse X-axis labels (first, middle, last + active highlight).
    for (var i = 0; i < labels.length; i++) {
      final show = i == 0 ||
          i == labels.length - 1 ||
          i == clampedIdx ||
          (labels.length <= 7 && i % 2 == 0);
      if (!show) continue;
      final isSel = i == clampedIdx;
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            fontSize: 10,
            color: isSel ? lineColor : labelColor,
            fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final xPos = (dx(i) - tp.width / 2).clamp(padLeft - 6, size.width - tp.width);
      tp.paint(canvas, Offset(xPos, size.height - tp.height - 2));
    }
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    final total = (end - start).distance;
    if (total <= 0) return;
    final dir = (end - start) / total;
    var dist = 0.0;
    while (dist < total) {
      final segEnd = math.min(dist + dash, total);
      canvas.drawLine(start + dir * dist, start + dir * segEnd, paint);
      dist += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _InteractiveLinePainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.drawProgress != drawProgress ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.values != values;
  }
}

/// Interactive animated bar chart with tap/drag scrubbing and optional goal line.
class StrataInteractiveBarChart extends StatefulWidget {
  const StrataInteractiveBarChart({
    super.key,
    required this.values,
    required this.labels,
    required this.barColor,
    required this.inactiveColor,
    this.goalValue,
    this.selectedIndex,
    this.onSelectedIndexChanged,
    this.height = 122,
  });

  final List<double> values;
  final List<String> labels;
  final Color barColor;
  final Color inactiveColor;
  final double? goalValue;
  final int? selectedIndex;
  final ValueChanged<int>? onSelectedIndexChanged;
  final double height;

  @override
  State<StrataInteractiveBarChart> createState() =>
      _StrataInteractiveBarChartState();
}

class _StrataInteractiveBarChartState extends State<StrataInteractiveBarChart> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex =
        widget.selectedIndex ?? math.max(0, widget.values.length - 1);
  }

  void _select(int index) {
    final clamped = index.clamp(0, widget.values.length - 1);
    if (clamped != _selectedIndex) {
      HapticFeedback.selectionClick();
      setState(() => _selectedIndex = clamped);
      widget.onSelectedIndexChanged?.call(clamped);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.strataPalette;
    final maxVal = math.max(
      widget.goalValue ?? 0,
      widget.values.isEmpty ? 1.0 : widget.values.reduce(math.max),
    );
    final safeMax = maxVal <= 0 ? 1.0 : maxVal * 1.15;

    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          void scrubBars(double localX) {
            if (widget.values.isEmpty || constraints.maxWidth <= 0) return;
            final ratio = (localX / constraints.maxWidth).clamp(0.0, 0.9999);
            _select((ratio * widget.values.length).floor());
          }

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (d) => scrubBars(d.localPosition.dx),
            onHorizontalDragUpdate: (d) => scrubBars(d.localPosition.dx),
            child: Stack(
              children: [
                if (widget.goalValue != null && widget.goalValue! > 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 22 +
                        ((widget.goalValue! / safeMax) * (widget.height - 34)),
                    child: Container(
                      height: 1,
                      color: widget.barColor.withValues(alpha: 0.35),
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(widget.values.length, (i) {
                    final active = i == _selectedIndex;
                    final rawH =
                        (widget.values[i] / safeMax) * (widget.height - 34);
                    final targetH =
                        widget.values[i] > 0 ? math.max(8.0, rawH) : 4.0;
                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _select(i),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 4, end: targetH),
                              duration: Duration(milliseconds: 380 + (i * 35)),
                              curve: Curves.easeOutCubic,
                              builder: (context, h, _) {
                                return Container(
                                  height: h,
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 5),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? widget.barColor
                                        : widget.inactiveColor,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(8),
                                      bottom: Radius.circular(3),
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 6),
                            Text(
                              widget.labels[i],
                              style: TextStyle(
                                fontSize: 10.5,
                                color: active
                                    ? widget.barColor
                                    : palette.textSecondary,
                                fontWeight:
                                    active ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
