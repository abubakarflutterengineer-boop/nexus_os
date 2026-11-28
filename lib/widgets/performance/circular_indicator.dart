import 'package:flutter/material.dart';

import '../../core/theme/performance_theme.dart';

class CircularIndicator extends StatelessWidget {
  final double progress;
  final Color color;
  final double size;

  const CircularIndicator({super.key, 
    required this.progress,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = progress.isFinite
        ? progress.clamp(0.0, 1.0).toDouble()
        : 0.0;

    return SizedBox(
      height: size,
      width: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            height: size,
            width: size,
            child: CircularProgressIndicator(
              value: 1,
              strokeWidth: 5,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation(
                PerformanceTheme.border.withValues(alpha: 0.8),
              ),
            ),
          ),
          SizedBox(
            height: size,
            width: size,
            child: CircularProgressIndicator(
              value: normalized,
              strokeWidth: 5,
              strokeCap: StrokeCap.round,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          Icon(Icons.circle, size: 7, color: color.withValues(alpha: 0.9)),
        ],
      ),
    );
  }
}
