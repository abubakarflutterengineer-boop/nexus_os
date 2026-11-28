import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/dashboard_theme.dart';

class DashboardLinePainter extends CustomPainter {
  final List<double> values;
  final Color color;
  final double maxValue;
  final bool showGrid;
  final double strokeWidth;

  const DashboardLinePainter({
    required this.values,
    required this.color,
    this.maxValue = 100,
    this.showGrid = true,
    this.strokeWidth = 1.8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    if (showGrid) {
      final paint = Paint()
        ..color = DashboardTheme.border
        ..strokeWidth = 0.7;

      for (int i = 0; i < 4; i++) {
        final y = size.height * i / 3;
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    }

    if (values.length < 2 || maxValue <= 0) return;

    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final normalized = (values[i] / maxValue).clamp(0.0, 1.0);
      points.add(Offset(x, size.height - normalized * size.height));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);

    for (int i = 0; i < points.length - 1; i++) {
      final a = points[i];
      final b = points[i + 1];
      final middle = (a.dx + b.dx) / 2;
      path.cubicTo(middle, a.dy, middle, b.dy, b.dx, b.dy);
    }

    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.28),
            color.withValues(alpha: 0.01),
          ],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawCircle(points.last, strokeWidth + 1, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant DashboardLinePainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.color != color ||
      oldDelegate.maxValue != maxValue ||
      oldDelegate.showGrid != showGrid;
}

class DashboardCirclePainter extends CustomPainter {
  final double progress;
  final Color color;

  const DashboardCirclePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = math.max(5.0, size.width * 0.085);
    final rect =
        Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);

    final backgroundPaint = Paint()
      ..color = const Color(0xFF34383A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final valuePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, backgroundPaint);

    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress.clamp(0, 100) / 100,
        false,
        valuePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant DashboardCirclePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class DashboardPlaceholderPainter extends CustomPainter {
  final Color color;

  const DashboardPlaceholderPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final path = Path()
      ..moveTo(0, size.height * 0.72)
      ..lineTo(size.width * 0.22, size.height * 0.60)
      ..lineTo(size.width * 0.42, size.height * 0.68)
      ..lineTo(size.width * 0.62, size.height * 0.42)
      ..lineTo(size.width * 0.82, size.height * 0.50)
      ..lineTo(size.width, size.height * 0.28);

    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.25)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant DashboardPlaceholderPainter oldDelegate) =>
      oldDelegate.color != color;
}
