import 'package:flutter/material.dart';

import '../../core/utils/report_formatters.dart';
import 'report_circular_metric_card.dart';
import 'reports_view_style.dart';

class ReportSystemMetrics extends StatelessWidget {
  final double width;
  final int processCount;
  final double? systemCpu;
  final double? ramUsage;
  final double? usedRamMb;
  final double? totalRamMb;

  const ReportSystemMetrics({
    super.key,
    required this.width,
    required this.processCount,
    required this.systemCpu,
    required this.ramUsage,
    required this.usedRamMb,
    required this.totalRamMb,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth > 0
            ? constraints.maxWidth
            : width;

        final columns = availableWidth >= 950
            ? 3
            : availableWidth >= 600
            ? 2
            : 1;

        final cardWidth = columns == 1
            ? availableWidth
            : (availableWidth - (columns - 1) * 14) / columns;

        final metrics = [
          _MetricData(
            title: 'PROCESSES',
            value: '$processCount',
            subtitle: 'Running processes',
            progress: processCount > 0 ? 1 : 0,
            color: ReportViewStyles.green,
            icon: Icons.memory_rounded,
            footer: 'Currently detected',
          ),
          _MetricData(
            title: 'CPU USAGE',
            value: systemCpu == null
                ? '--'
                : '${systemCpu!.toStringAsFixed(1)}%',
            subtitle: 'Overall system CPU',
            progress: _getProgress(systemCpu),
            color: ReportViewStyles.orange,
            icon: Icons.speed_rounded,
            footer: 'Live system utilization',
          ),
          _MetricData(
            title: 'RAM USAGE',
            value: ramUsage == null ? '--' : '${ramUsage!.toStringAsFixed(1)}%',
            subtitle: 'Physical memory usage',
            progress: _getProgress(ramUsage),
            color: ReportViewStyles.purple,
            icon: Icons.storage_rounded,
            footer: _buildRamDetail(),
          ),
        ];

        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: metrics.map((metric) {
            return SizedBox(
              width: cardWidth,
              child: ReportCircularMetricCard(
                title: metric.title,
                value: metric.value,
                subtitle: metric.subtitle,
                progress: metric.progress,
                color: metric.color,
                icon: metric.icon,
                footer: metric.footer,
              ),
            );
          }).toList(),
        );
      },
    );
  }

  double _getProgress(double? value) {
    if (value == null || !value.isFinite) return 0;
    return (value / 100).clamp(0.0, 1.0).toDouble();
  }

  String _buildRamDetail() {
    if (usedRamMb == null || totalRamMb == null) {
      return 'System memory information';
    }

    return '${formatReportMemory(usedRamMb!)} used of '
        '${formatReportMemory(totalRamMb!)}';
  }
}

class _MetricData {
  final String title;
  final String value;
  final String subtitle;
  final double progress;
  final Color color;
  final IconData icon;
  final String footer;

  const _MetricData({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.progress,
    required this.color,
    required this.icon,
    required this.footer,
  });
}
