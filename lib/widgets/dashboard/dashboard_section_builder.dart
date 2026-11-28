import 'package:flutter/material.dart';

import '../../controllers/dashboard_controller.dart';
import 'processor_section.dart';
import 'memory_section.dart';
import 'disk_section.dart';
import 'system_section.dart';
import 'process_section.dart';

class DashboardSectionBuilder {
  static Widget buildProcessors(DashboardController controller) {
    final c = controller;

    return ProcessorSection(
      processors: c.logicalProcessors,
      error: c.systemError,
      ramUsage: c.ramUsage,
      usedRamMb: c.usedRamMb,
      totalRamMb: c.totalRamMb,
      storageUsage: c.totalStorageUsage,
      storageUsed: c.usedStorageBytes,
      cacheAvailable: c.cacheCounterAvailable,
      cacheHitPercent: c.cacheHitPercent,
    );
  }

  static Widget buildSelectedSection({
    required DashboardController controller,
    required double width,
  }) {
    final c = controller;

    switch (c.selectedTab) {
      case 0:
        return MemorySection(
          width: width,
          usedRam: c.usedRamMb,
          totalRam: c.totalRamMb,
          availableRam: c.availableRamMb,
          ramUsage: c.ramUsage,
          processMemory: c.totalProcessMemory,
          largestProcess: c.largestProcess,
          history: c.visible(c.memoryHistory),
        );

      case 1:
        return DiskSection(
          drives: c.drives,
          error: c.storageError,
          readRate: c.diskReadBytesPerSecond,
          writeRate: c.diskWriteBytesPerSecond,
          countersAvailable: c.diskCountersAvailable,
        );

      case 2:
        return SystemSection(
          width: width,
          cpu: c.systemCpuUsage,
          ram: c.ramUsage,
          usedRam: c.usedRamMb,
          highestCpu: c.highestCpuProcess,
          processorCount: c.logicalProcessors.length,
          cpuHistory: c.visible(c.cpuHistory),
          cacheHit: c.cacheHitPercent,
          cacheAvailable: c.cacheCounterAvailable,
          readRate: c.diskReadBytesPerSecond,
          writeRate: c.diskWriteBytesPerSecond,
        );

      default:
        return const SizedBox.shrink();
    }
  }

  static Widget buildProcesses(DashboardController controller) {
    return ProcessSection(
      processes: controller.processes,
      error: controller.processError,
    );
  }
}
