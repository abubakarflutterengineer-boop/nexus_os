import 'package:flutter/material.dart';
import 'package:nexus_os/widgets/performance/device_card.dart';

import '../../controllers/performance_controller.dart';
import '../../core/theme/performance_theme.dart';
import '../../data/models/perfromance_models.dart';

class PerformanceDevicePanel extends StatelessWidget {
  final PerformanceController controller;

  const PerformanceDevicePanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final gpu = DeviceCard(
      title: 'GPU',
      subtitle: controller.gpuName,
      value: controller.formatPercentage(controller.gpuUsage),
      color: PerformanceTheme.gpu,
      icon: Icons.developer_board_rounded,
      history: controller.gpuHistory,
      error: controller.gpuError,
      rows: [
        PerformanceDetailData(
          'GPU utilization',
          controller.formatPercentage(controller.gpuUsage),
        ),
        PerformanceDetailData(
          'Dedicated memory used',
          controller.formatGb(controller.gpuMemoryUsedGb),
        ),
        PerformanceDetailData(
          'Dedicated memory total',
          controller.formatGb(controller.gpuMemoryTotalGb),
        ),
      ],
    );

    final storage = DeviceCard(
      title: 'Storage',
      subtitle: controller.storageName,
      value: controller.formatPercentage(controller.storageUsage),
      color: PerformanceTheme.storage,
      icon: Icons.disc_full_rounded,
      history: controller.storageHistory,
      error: controller.storageError,
      rows: [
        PerformanceDetailData(
          'Total capacity',
          controller.formatGb(controller.storageTotalGb),
        ),
        PerformanceDetailData(
          'Used space',
          controller.formatGb(controller.storageUsedGb),
        ),
        PerformanceDetailData(
          'Free space',
          controller.formatGb(controller.storageFreeGb),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 850) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: gpu),
              const SizedBox(width: 16),
              Expanded(child: storage),
            ],
          );
        }

        return Column(children: [gpu, const SizedBox(height: 16), storage]);
      },
    );
  }
}
