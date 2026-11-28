import 'package:flutter/material.dart';

import '../../core/theme/dashboard_theme.dart';
import '../../data/models/dashboard/dashboard_formatters.dart';
import '../../data/models/dashboard/metric_data.dart';
import '../../data/models/dashboard/process_info.dart';
import 'dashboard_common.dart';
import 'history_panel.dart';

class MemorySection extends StatelessWidget {
  final double width;
  final double usedRam;
  final double totalRam;
  final double availableRam;
  final double ramUsage;
  final double processMemory;
  final ProcessInfo? largestProcess;
  final List<double> history;

  const MemorySection({
    super.key,
    required this.width,
    required this.usedRam,
    required this.totalRam,
    required this.availableRam,
    required this.ramUsage,
    required this.processMemory,
    required this.largestProcess,
    required this.history,
  });

  double _safePercentage(double value) {
    if (!value.isFinite) return 0;
    return value.clamp(0.0, 100.0).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final largest = largestProcess;

    final safeTotal = totalRam.isFinite && totalRam > 0 ? totalRam : 0.0;

    final safeUsage = _safePercentage(ramUsage);
    final availablePercentage = _safePercentage(100 - safeUsage);

    final processPercentage = safeTotal > 0
        ? _safePercentage(processMemory / safeTotal * 100)
        : 0.0;

    final largestPercentage = largest != null && safeTotal > 0
        ? _safePercentage(largest.memoryMb / safeTotal * 100)
        : 0.0;

    final metrics = <MetricData>[
      MetricData(
        title: 'System RAM',
        value: DashboardFormatters.memory(usedRam),
        description: '${safeUsage.toStringAsFixed(1)}% of physical memory used',
        color: DashboardTheme.purple,
        progress: safeUsage,
        indicatorText: '${safeUsage.toStringAsFixed(1)}%',
      ),
      MetricData(
        title: 'Available RAM',
        value: DashboardFormatters.memory(availableRam),
        description: 'Available physical memory',
        color: DashboardTheme.green,
        progress: availablePercentage,
        indicatorText: '${availablePercentage.toStringAsFixed(1)}%',
      ),
      MetricData(
        title: 'Total RAM',
        value: DashboardFormatters.memory(totalRam),
        description: 'Installed physical memory',
        color: DashboardTheme.cyan,
        progress: 100,
        indicatorText: '100%',
      ),
      MetricData(
        title: 'Process Working Set',
        value: DashboardFormatters.memory(processMemory),
        description: 'Combined listed process memory',
        color: DashboardTheme.orange,
        progress: processPercentage,
        indicatorText: '${processPercentage.toStringAsFixed(1)}%',
      ),
      MetricData(
        title: 'Largest Process',
        value: largest == null
            ? '—'
            : DashboardFormatters.memory(largest.memoryMb),
        description: largest?.name ?? 'No process information',
        color: DashboardTheme.orange,
        progress: largestPercentage,
        indicatorText: largest == null
            ? 'N/A'
            : '${largestPercentage.toStringAsFixed(1)}%',
      ),
    ];

    final safeHistory = history
        .where((value) => value.isFinite)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardCommon.metricGrid(metrics, width),
        const SizedBox(height: 12),
        HistoryPanel(
          title: 'System RAM Usage History',
          values: safeHistory,
          color: DashboardTheme.purple,
          maxValue: 100,
        ),
      ],
    );
  }
}
