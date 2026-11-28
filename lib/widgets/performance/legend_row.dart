import 'package:flutter/material.dart';

import '../../core/theme/performance_theme.dart';

class LegendRow extends StatelessWidget {
  final Color color;
  final String title;
  final String value;

  const LegendRow({super.key, 
    required this.color,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(color: PerformanceTheme.muted, fontSize: 12),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: PerformanceTheme.heading,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
