import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../controllers/performance_controller.dart';
import '../../core/theme/performance_theme.dart';

import 'package:nexus_os/widgets/performance/legend_row.dart';

class PerformanceMemoryPanel extends StatelessWidget {
  final PerformanceController controller;

  const PerformanceMemoryPanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final total = controller.totalRam;
    final used = controller.usedRam;
    final available = controller.availableRam;
    final other = math.max(0.0, total - used - available);

    final usedFraction = total > 0
        ? (used / total).clamp(0.0, 1.0).toDouble()
        : 0.0;

    final availableFraction = total > 0
        ? (available / total).clamp(0.0, 1.0).toDouble()
        : 0.0;

    final otherFraction = total > 0
        ? (other / total).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: PerformanceTheme.panelDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Memory composition',
            style: PerformanceTheme.headingStyle,
          ),
          const SizedBox(height: 5),
          const Text(
            'Actual physical memory allocation reported by Windows',
            style: PerformanceTheme.mutedStyle,
          ),
          const SizedBox(height: 24),
          Center(
            child: SizedBox(
              width: 190,
              height: 190,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(190, 190),
                    painter: _MemoryDonutPainter(
                      usedFraction: usedFraction,
                      availableFraction: availableFraction,
                      otherFraction: otherFraction,
                      usedColor: PerformanceTheme.memory,
                      availableColor: PerformanceTheme.border,
                      otherColor: PerformanceTheme.storage,
                      backgroundColor: PerformanceTheme.surface,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'TOTAL RAM',
                        style: TextStyle(
                          color: PerformanceTheme.muted,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        controller.formatMemoryMb(total),
                        style: const TextStyle(
                          color: PerformanceTheme.heading,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(usedFraction * 100).toStringAsFixed(1)}% used',
                        style: const TextStyle(
                          color: PerformanceTheme.memory,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 25),
          LegendRow(
            color: PerformanceTheme.memory,
            title: 'In use',
            value: controller.formatMemoryMb(used),
          ),
          const SizedBox(height: 13),
          LegendRow(
            color: PerformanceTheme.border,
            title: 'Available',
            value: controller.formatMemoryMb(available),
          ),
          const SizedBox(height: 13),
          LegendRow(
            color: PerformanceTheme.storage,
            title: 'Other / rounding',
            value: controller.formatMemoryMb(other),
          ),
          const SizedBox(height: 15),
          const Divider(color: PerformanceTheme.border),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Installed physical RAM',
                style: TextStyle(color: PerformanceTheme.muted, fontSize: 12),
              ),
              Text(
                controller.formatMemoryMb(total),
                style: const TextStyle(
                  color: PerformanceTheme.heading,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MemoryDonutPainter extends CustomPainter {
  final double usedFraction;
  final double availableFraction;
  final double otherFraction;
  final Color usedColor;
  final Color availableColor;
  final Color otherColor;
  final Color backgroundColor;

  const _MemoryDonutPainter({
    required this.usedFraction,
    required this.availableFraction,
    required this.otherFraction,
    required this.usedColor,
    required this.availableColor,
    required this.otherColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 17.0;
    const gap = 0.035;
    const startAngle = -math.pi / 2;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final rect = Rect.fromCircle(center: center, radius: radius);

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    final segments = [
      (fraction: usedFraction, color: usedColor),
      (fraction: availableFraction, color: availableColor),
      (fraction: otherFraction, color: otherColor),
    ];

    var currentAngle = startAngle;

    for (final segment in segments) {
      if (segment.fraction <= 0) continue;

      final sweepAngle = segment.fraction * 2 * math.pi;

      if (sweepAngle <= gap) {
        currentAngle += sweepAngle;
        continue;
      }

      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt
        ..isAntiAlias = true;

      canvas.drawArc(
        rect,
        currentAngle + gap / 2,
        sweepAngle - gap,
        false,
        paint,
      );

      currentAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _MemoryDonutPainter oldDelegate) {
    return oldDelegate.usedFraction != usedFraction ||
        oldDelegate.availableFraction != availableFraction ||
        oldDelegate.otherFraction != otherFraction ||
        oldDelegate.usedColor != usedColor ||
        oldDelegate.availableColor != availableColor ||
        oldDelegate.otherColor != otherColor ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
