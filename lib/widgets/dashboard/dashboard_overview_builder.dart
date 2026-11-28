import 'package:flutter/material.dart';

import '../../controllers/dashboard_controller.dart';
import '../../core/theme/dashboard_theme.dart';
import '../../data/models/dashboard/dashboard_formatters.dart';
import '../../data/models/dashboard/overview_data.dart';
import 'overview_section.dart';

class DashboardOverviewBuilder {
  static Widget build({
    required DashboardController controller,
    required double width,
  }) {
    final c = controller;

    final items = <OverviewData>[
      OverviewData(
        'SYSTEM CPU',
        '${c.systemCpuUsage.toStringAsFixed(1)}%',
        'Overall processor utilization',
        DashboardTheme.cyan,
        Icons.memory_rounded,
      ),
      OverviewData(
        'SYSTEM RAM',
        '${c.ramUsage.toStringAsFixed(1)}%',
        '${DashboardFormatters.memory(c.usedRamMb)} / '
            '${DashboardFormatters.memory(c.totalRamMb)}',
        DashboardTheme.purple,
        Icons.storage_rounded,
      ),
      OverviewData(
        'LOGICAL PROCESSORS',
        '${c.logicalProcessors.length}',
        'Windows-reported processors',
        DashboardTheme.green,
        Icons.developer_board_rounded,
      ),
      OverviewData(
        'RUNNING PROCESSES',
        '${c.processes.length}',
        'Processes returned by Windows',
        DashboardTheme.orange,
        Icons.apps_rounded,
      ),
    ];

    final histories = <List<double>>[
      c.visible(c.cpuHistory),
      c.visible(c.memoryHistory),
      c.visible(c.processorCountHistory),
      c.visible(c.processCountHistory),
    ];

    final maxValues = <double>[
      100,
      100,
      c.historyMax(c.processorCountHistory),
      c.historyMax(c.processCountHistory),
    ];

    return OverviewSection(
      items: items,
      selectedRange: c.selectedRange,
      width: width,
      histories: histories,
      maxValues: maxValues,
    );
  }
}
