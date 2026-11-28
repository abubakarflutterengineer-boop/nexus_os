import 'package:flutter/material.dart';

import '../../core/theme/simulator_theme.dart';

class SimulatorSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;

  const SimulatorSection({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: SimulatorTheme.panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: SimulatorTheme.sage.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: SimulatorTheme.sage, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: SimulatorTheme.headingStyle()),
                    const SizedBox(height: 3),
                    Text(subtitle, style: SimulatorTheme.mutedStyle),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          child,
        ],
      ),
    );
  }
}

class SimulatorEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const SimulatorEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 25),
      decoration: SimulatorTheme.innerDecoration(),
      child: Column(
        children: [
          Icon(icon, color: SimulatorTheme.sage, size: 27),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: SimulatorTheme.headingStyle(size: 11),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: SimulatorTheme.muted,
              fontSize: 9,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class SimulatorActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  const SimulatorActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = primary
        ? SimulatorTheme.background
        : SimulatorTheme.sage;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: primary ? SimulatorTheme.sage : SimulatorTheme.panelLight,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: primary ? SimulatorTheme.sage : SimulatorTheme.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: foreground, size: 15),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: foreground,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SimulatorRing extends StatelessWidget {
  final double size;
  final double progress;
  final Color color;
  final double strokeWidth;
  final Widget? center;

  const SimulatorRing({
    super.key,
    required this.size,
    required this.progress,
    required this.color,
    this.strokeWidth = 4.5,
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SimulatorRingPainter(
          progress: progress,
          color: color,
          strokeWidth: strokeWidth,
        ),
        child: Center(child: center),
      ),
    );
  }
}

class _SimulatorRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  const _SimulatorRingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;

    final track = Paint()
      ..color = SimulatorTheme.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final active = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, track);

    final safeProgress = progress.clamp(0.0, 1.0);

    if (safeProgress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -1.57079632679,
        6.28318530718 * safeProgress,
        false,
        active,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SimulatorRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
