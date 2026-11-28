import 'package:material_ui/material_ui.dart';
import '../../core/theme/reports_theme.dart';

class ReportLinePainter extends CustomPainter {
  final List<double> values;
  final Color color;
  final double maximum;

  const ReportLinePainter({
    required this.values,
    required this.color,
    required this.maximum,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final grid = Paint()
      ..color = ReportsTheme.border
      ..strokeWidth = 0.6;

    for (var i = 0; i < 3; i++) {
      final y = size.height * i / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    if (values.length < 2) return;

    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final normalized = (values[i] / maximum).clamp(0.0, 1.0);
      points.add(Offset(x, size.height - normalized * size.height));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      final middle = (previous.dx + current.dx) / 2;
      path.cubicTo(middle, previous.dy, middle, current.dy,
          current.dx, current.dy);
    }

    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0.25), color.withValues(alpha: 0.01)],
      ).createShader(Offset.zero & size);
    canvas.drawPath(fill, fillPaint);

    final line = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, line);
    canvas.drawCircle(points.last, 3, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant ReportLinePainter old) =>
      old.values != values || old.color != color || old.maximum != maximum;
}
