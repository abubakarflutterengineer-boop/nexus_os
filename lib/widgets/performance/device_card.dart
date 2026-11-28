import 'package:flutter/material.dart';
import 'package:nexus_os/core/constants/app_colors.dart';
import 'package:nexus_os/core/theme/performance_theme.dart';

import '../../data/models/perfromance_models.dart';
import '../../painters/performance_chart_painter.dart';

class DeviceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String value;
  final Color color;
  final IconData icon;
  final List<double> history;
  final List<PerformanceDetailData> rows;
  final String error;

  const DeviceCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.color,
    required this.icon,
    required this.history,
    required this.rows,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: PerformanceTheme.panelDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: PerformanceTheme.heading,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: PerformanceTheme.muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (history.length >= 2)
            SizedBox(
              height: 95,
              width: double.infinity,
              child: CustomPaint(
                painter: PerformanceChartPainter(
                  values: history,
                  lineColor: color,
                  gridColor: PerformanceTheme.border,
                ),
              ),
            )
          else
            Container(
              height: 95,
              width: double.infinity,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                error.isEmpty ? 'Collecting data...' : error,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: PerformanceTheme.muted,
                  fontSize: 10,
                ),
              ),
            ),
          const SizedBox(height: 17),
          ...rows.map(
            (row) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      row.label,
                      style: const TextStyle(
                        color: PerformanceTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      row.value,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        color: PerformanceTheme.heading,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (error.isNotEmpty) ...[
            const Divider(color: PerformanceTheme.border),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: PerformanceTheme.storage,
                  size: 14,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    error,
                    style: const TextStyle(
                      color: PerformanceTheme.muted,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
