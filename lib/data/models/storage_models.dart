part of '../../views/storage_view.dart';

class _SummaryData {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String description;

  const _SummaryData({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.description,
  });
}

class _BreakdownData {
  final String name;
  final int bytes;
  final Color color;

  const _BreakdownData({
    required this.name,
    required this.bytes,
    required this.color,
  });
}

class _StorageDonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  const _StorageDonutPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || colors.isEmpty) return;

    final total = values.fold<double>(0, (sum, value) => sum + value);

    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    const strokeWidth = 18.0;

    final backgroundPaint = Paint()
      ..color = const Color(0xFF27343F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, backgroundPaint);

    var startAngle = -math.pi / 2;

    for (var i = 0; i < values.length && i < colors.length; i++) {
      final sweepAngle = values[i] / total * math.pi * 2;

      if (sweepAngle > 0) {
        final paint = Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.butt;

        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          startAngle,
          math.max(0, sweepAngle - 0.025).toDouble(),
          false,
          paint,
        );
      }

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _StorageDonutPainter oldDelegate) {
    if (oldDelegate.values.length != values.length ||
        oldDelegate.colors.length != colors.length) {
      return true;
    }

    for (var i = 0; i < values.length; i++) {
      if (oldDelegate.values[i] != values[i]) return true;
    }

    for (var i = 0; i < colors.length; i++) {
      if (oldDelegate.colors[i] != colors[i]) return true;
    }

    return false;
  }
}
