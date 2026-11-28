import 'package:flutter/material.dart';

class InfoLogo extends StatelessWidget {
  final double size;

  const InfoLogo({super.key, this.size = 76});

  static const Color primary = Color(0xFF91B5A3);
  static const Color surface = Color(0xFF1A2425);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(size * 0.25),
        border: Border.all(color: primary.withOpacity(0.35), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.10),
            blurRadius: 22,
            spreadRadius: 1,
          ),
        ],
      ),
      child: CustomPaint(painter: _InfoLogoPainter()),
    );
  }
}

class _InfoLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFD5E5D9), Color(0xFF91B5A3), Color(0xFF607F72)],
      ).createShader(Offset.zero & size);

    final path = Path()
      ..moveTo(size.width * 0.12, size.height * 0.88)
      ..lineTo(size.width * 0.12, size.height * 0.12)
      ..lineTo(size.width * 0.88, size.height * 0.88)
      ..lineTo(size.width * 0.88, size.height * 0.12);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
