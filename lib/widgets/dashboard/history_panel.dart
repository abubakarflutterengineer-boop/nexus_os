import 'package:flutter/material.dart';

import '../../core/theme/dashboard_theme.dart';
import '../../painters/dashboard_painters.dart';
import 'dashboard_common.dart';

class HistoryPanel extends StatelessWidget {
  final String title;
  final List<double> values;
  final Color color;
  final double maxValue;

  const HistoryPanel({
    super.key,
    required this.title,
    required this.values,
    required this.color,
    required this.maxValue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 275,
      width: double.infinity,
      decoration: BoxDecoration(
        color: DashboardTheme.panel,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: DashboardTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(13),
            child: Text(
              title,
              style: const TextStyle(
                color: DashboardTheme.text,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Divider(height: 1, color: DashboardTheme.border),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: values.length < 2
                  ? DashboardCommon.empty(
                      'Collecting samples...',
                      Icons.show_chart_rounded,
                    )
                  : CustomPaint(
                      painter: DashboardLinePainter(
                        values: values,
                        color: color,
                        maxValue: maxValue,
                      ),
                      child: const SizedBox.expand(),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
