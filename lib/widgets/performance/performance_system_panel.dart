import 'package:flutter/material.dart';

import '../../controllers/performance_controller.dart';
import '../../core/theme/performance_theme.dart';

class PerformanceSystemPanel extends StatelessWidget {
  final PerformanceController controller;

  const PerformanceSystemPanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: PerformanceTheme.panelDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'System information',
            style: PerformanceTheme.headingStyle,
          ),
          const SizedBox(height: 5),
          const Text(
            'Information collected from the Windows system',
            style: PerformanceTheme.mutedStyle,
          ),
          const SizedBox(height: 18),
          _SystemRow(title: 'Operating system', value: 'Windows'),
          _SystemRow(
            title: 'Logical processors',
            value: controller.processorCount > 0
                ? '${controller.processorCount}'
                : 'Unavailable',
          ),
          _SystemRow(
            title: 'Installed RAM',
            value: controller.totalRam > 0
                ? controller.formatMemoryMb(controller.totalRam)
                : 'Unavailable',
          ),
          _SystemRow(
            title: 'Running processes',
            value: '${controller.processCount}',
          ),
          _SystemRow(title: 'GPU', value: controller.gpuName),
          _SystemRow(title: 'Primary drive', value: controller.storageName),
          _SystemRow(
            title: 'Drive capacity',
            value: controller.formatGb(controller.storageTotalGb),
          ),
          const _SystemRow(title: 'Monitoring interval', value: '1 second'),
          _SystemRow(
            title: 'Monitoring status',
            value: controller.systemError.isEmpty
                ? 'Connected'
                : 'Connection issue',
            valueColor: controller.systemError.isEmpty
                ? PerformanceTheme.primary
                : PerformanceTheme.error,
          ),
        ],
      ),
    );
  }
}

class _SystemRow extends StatelessWidget {
  final String title;
  final String value;
  final Color valueColor;

  const _SystemRow({
    required this.title,
    required this.value,
    this.valueColor = PerformanceTheme.heading,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: PerformanceTheme.muted,
                fontSize: 12,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: valueColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
