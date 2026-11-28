import 'package:flutter/material.dart';

import '../../controllers/performance_controller.dart';
import '../../core/theme/performance_theme.dart';
import '../../data/models/perfromance_models.dart';
import '../../painters/performance_chart_painter.dart';

class PerformanceResourcePanel extends StatelessWidget {
  final PerformanceController controller;

  const PerformanceResourcePanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final cpu = _ResourcePanel(
      title: 'CPU utilization',
      value: controller.formatPercentage(controller.cpuUsage),
      subtitle: 'Overall Windows processor utilization',
      color: PerformanceTheme.cpu,
      history: controller.cpuHistory,
      range: controller.selectedRange,
      details: [
        PerformanceDetailData(
          'Logical processors',
          '${controller.processorCount}',
        ),
        PerformanceDetailData(
          'Running processes',
          '${controller.processCount}',
        ),
        const PerformanceDetailData('Monitoring interval', '1 second'),
        PerformanceDetailData(
          'Current usage',
          controller.formatPercentage(controller.cpuUsage),
        ),
      ],
    );

    final memory = _ResourcePanel(
      title: 'Memory utilization',
      value: controller.formatPercentage(controller.ramUsage),
      subtitle: 'Physical memory usage',
      color: PerformanceTheme.memory,
      history: controller.memoryHistory,
      range: controller.selectedRange,
      details: [
        PerformanceDetailData(
          'In use',
          controller.formatMemoryMb(controller.usedRam),
        ),
        PerformanceDetailData(
          'Available',
          controller.formatMemoryMb(controller.availableRam),
        ),
        PerformanceDetailData(
          'Total memory',
          controller.formatMemoryMb(controller.totalRam),
        ),
        PerformanceDetailData(
          'Usage',
          controller.formatPercentage(controller.ramUsage),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 850) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: cpu),
              const SizedBox(width: 16),
              Expanded(child: memory),
            ],
          );
        }

        return Column(children: [cpu, const SizedBox(height: 16), memory]);
      },
    );
  }
}

class _ResourcePanel extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final List<double> history;
  final String range;
  final List<PerformanceDetailData> details;

  const _ResourcePanel({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.history,
    required this.range,
    required this.details,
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
          Text(
            title,
            style: const TextStyle(
              color: PerformanceTheme.heading,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(color: PerformanceTheme.muted, fontSize: 11),
          ),
          const SizedBox(height: 15),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 32,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(
              painter: PerformanceChartPainter(
                values: history,
                lineColor: color,
                gridColor: PerformanceTheme.border,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                range,
                style: const TextStyle(
                  color: PerformanceTheme.muted,
                  fontSize: 10,
                ),
              ),
              const Text(
                'Now',
                style: TextStyle(color: PerformanceTheme.muted, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(color: PerformanceTheme.border, height: 1),
          const SizedBox(height: 14),
          ...details.map(
            (detail) => Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      detail.label,
                      style: const TextStyle(
                        color: PerformanceTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Text(
                    detail.value,
                    style: const TextStyle(
                      color: PerformanceTheme.heading,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
