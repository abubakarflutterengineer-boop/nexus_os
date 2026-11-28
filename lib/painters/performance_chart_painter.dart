import 'package:flutter/material.dart';

class PerformanceChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color gridColor;

  const PerformanceChartPainter({
    required this.values,
    required this.lineColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.65)
      ..strokeWidth = 0.7;

    for (int i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final safeValues = values
        .where((value) => value.isFinite)
        .toList(growable: false);

    if (safeValues.isEmpty) return;

    final points = <Offset>[];

    for (int i = 0; i < safeValues.length; i++) {
      final x = safeValues.length == 1
          ? size.width
          : size.width * i / (safeValues.length - 1);

      final normalized = safeValues[i].clamp(0.0, 100.0) / 100;
      final y = size.height - (normalized * size.height * 0.85) - 5;

      points.add(Offset(x, y));
    }

    if (points.length == 1) {
      canvas.drawLine(
        Offset(0, points.first.dy),
        Offset(size.width, points.first.dy),
        Paint()
          ..color = lineColor.withValues(alpha: 0.35)
          ..strokeWidth = 1.5,
      );

      canvas.drawCircle(points.first, 3.5, Paint()..color = lineColor);

      return;
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          lineColor.withValues(alpha: 0.22),
          lineColor.withValues(alpha: 0.01),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);

    canvas.drawCircle(points.last, 4, Paint()..color = lineColor);

    canvas.drawCircle(
      points.last,
      7,
      Paint()..color = lineColor.withValues(alpha: 0.18),
    );
  }

  @override
  bool shouldRepaint(covariant PerformanceChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor;
  }
}
