import 'package:material_ui/material_ui.dart';

class DashboardLineChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final double maxValue;

  const DashboardLineChartPainter({
    required this.values, required this.lineColor, this.maxValue = 100,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final grid = Paint()..color = const Color(0xFF303337)..strokeWidth = 0.7;
    for (var i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    if (values.length < 2 || maxValue <= 0) return;
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final ratio = (values[i] / maxValue).clamp(0.0, 1.0);
      points.add(Offset(x, size.height - ratio * size.height));
    }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final a = points[i], b = points[i + 1], mid = (a.dx + b.dx) / 2;
      path.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    final fill = Path.from(path)..lineTo(size.width, size.height)
      ..lineTo(0, size.height)..close();
    final gradient = Paint()..shader = LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [lineColor.withValues(alpha: .28), lineColor.withValues(alpha: .01)],
    ).createShader(Offset.zero & size);
    canvas.drawPath(fill, gradient);
    final line = Paint()..color = lineColor..strokeWidth = 1.8
      ..style = PaintingStyle.stroke..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, line);
    canvas.drawCircle(points.last, 3, Paint()..color = lineColor);
  }

  @override
  bool shouldRepaint(covariant DashboardLineChartPainter old) =>
      old.values != values || old.lineColor != lineColor || old.maxValue != maxValue;
}
