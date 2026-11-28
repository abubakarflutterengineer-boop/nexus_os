import 'package:flutter/material.dart';

import '../../controllers/performance_controller.dart';
import '../../core/theme/performance_theme.dart';
import '../../data/models/perfromance_models.dart';

class PerformanceSummary extends StatelessWidget {
  final PerformanceController controller;

  const PerformanceSummary({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final items = [
      PerformanceSummaryData(
        title: 'CPU',
        value: controller.formatPercentage(controller.cpuUsage),
        subtitle: 'Processor utilization',
        icon: Icons.memory_rounded,
        color: PerformanceTheme.cpu,
        progress: controller.cpuUsage / 100,
      ),
      PerformanceSummaryData(
        title: 'Memory',
        value: controller.formatPercentage(controller.ramUsage),
        subtitle:
            '${controller.formatMemoryMb(controller.usedRam)} / '
            '${controller.formatMemoryMb(controller.totalRam)}',
        icon: Icons.storage_rounded,
        color: PerformanceTheme.memory,
        progress: controller.ramUsage / 100,
      ),
      PerformanceSummaryData(
        title: 'GPU',
        value: controller.formatPercentage(controller.gpuUsage),
        subtitle: controller.gpuName,
        icon: Icons.developer_board_rounded,
        color: PerformanceTheme.gpu,
        progress: (controller.gpuUsage ?? 0) / 100,
      ),
      PerformanceSummaryData(
        title: 'Storage',
        value: controller.formatPercentage(controller.storageUsage),
        subtitle:
            '${controller.formatGb(controller.storageUsedGb)} / '
            '${controller.formatGb(controller.storageTotalGb)}',
        icon: Icons.disc_full_rounded,
        color: PerformanceTheme.storage,
        progress: (controller.storageUsage ?? 0) / 100,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1000
            ? 4
            : constraints.maxWidth >= 560
            ? 2
            : 1;

        const spacing = 14.0;

        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items.map((item) {
            return SizedBox(
              width: itemWidth,
              height: 154,
              child: _SummaryCard(data: item),
            );
          }).toList(),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final PerformanceSummaryData data;

  const _SummaryCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: PerformanceTheme.cardDecoration,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Icon(data.icon, color: data.color, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        data.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: PerformanceTheme.muted,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                Text(
                  data.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: PerformanceTheme.heading,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  data.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: PerformanceTheme.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _CircularIndicator(
            progress: data.progress,
            color: data.color,
            size: 58,
          ),
        ],
      ),
    );
  }
}

class _CircularIndicator extends StatelessWidget {
  final double progress;
  final Color color;
  final double size;

  const _CircularIndicator({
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
