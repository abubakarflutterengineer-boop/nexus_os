import 'package:flutter/material.dart';

import '../../core/theme/dashboard_theme.dart';
import '../../data/models/dashboard/metric_data.dart';
import '../../data/models/dashboard/process_info.dart';
import 'dashboard_common.dart';
import 'history_panel.dart';

class SystemSection extends StatelessWidget {
  final double width;
  final double cpu;
  final double ram;
  final double usedRam;
  final ProcessInfo? highestCpu;
  final int processorCount;
  final List<double> cpuHistory;
  final double cacheHit;
  final bool cacheAvailable;
  final double readRate;
  final double writeRate;

  const SystemSection({
    super.key,
    required this.width,
    required this.cpu,
    required this.ram,
    required this.usedRam,
    required this.highestCpu,
    required this.processorCount,
    required this.cpuHistory,
    required this.cacheHit,
    required this.cacheAvailable,
    required this.readRate,
    required this.writeRate,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = [
      MetricData(
        title: 'System CPU',
        value: '${cpu.toStringAsFixed(1)}%',
        description: 'Overall Windows CPU utilization',
        color: DashboardTheme.cyan,
        progress: cpu,
      ),
      MetricData(
        title: 'Logical Processors',
        value: '$processorCount',
        description: 'Detected by Windows',
        color: DashboardTheme.purple,
        progress: processorCount == 0 ? 0 : 100,
        indicatorText: '$processorCount',
      ),
      MetricData(
        title: 'Highest CPU Process',
        value: highestCpu == null
            ? '—'
            : '${highestCpu!.cpu.toStringAsFixed(1)}%',
        description: highestCpu?.name ?? 'No process information',
        color: DashboardTheme.orange,
        progress: highestCpu?.cpu ?? 0,
      ),
      MetricData(
        title: 'System RAM',
        value: '${ram.toStringAsFixed(1)}%',
        description: 'Physical memory in use',
        color: DashboardTheme.green,
        progress: ram,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardCommon.metricGrid(metrics, width),
        const SizedBox(height: 12),
        HistoryPanel(
          title: 'Total System CPU History',
          values: cpuHistory,
          color: DashboardTheme.cyan,
          maxValue: 100,
        ),
        const SizedBox(height: 12),
        _buildCachePanel(),
        const SizedBox(height: 12),
        _buildDiskPanel(),
        const SizedBox(height: 12),
        _buildRamPanel(),
      ],
    );
  }

  Widget _buildCachePanel() {
    return DashboardCommon.panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Windows System Cache',
            style: TextStyle(
              color: DashboardTheme.text,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            cacheAvailable ? '${cacheHit.toStringAsFixed(2)}%' : 'Unavailable',
            style: const TextStyle(
              color: DashboardTheme.purple,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'System-wide copy-read cache hit counter, not an individual CPU cache measurement.',
            style: TextStyle(color: DashboardTheme.muted, fontSize: 9),
          ),
        ],
      ),
    );
  }

  Widget _buildDiskPanel() {
    return DashboardCommon.panel(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 320;

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ioValue(
                  'DISK READ',
                  readRate < 0
                      ? 'Unavailable'
                      : '${readRate.toStringAsFixed(0)} B/s',
                  DashboardTheme.cyan,
                ),
                const SizedBox(height: 14),
                _ioValue(
                  'DISK WRITE',
                  writeRate < 0
                      ? 'Unavailable'
                      : '${writeRate.toStringAsFixed(0)} B/s',
                  DashboardTheme.orange,
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(
                child: _ioValue(
                  'DISK READ',
                  readRate < 0
                      ? 'Unavailable'
                      : '${readRate.toStringAsFixed(0)} B/s',
                  DashboardTheme.cyan,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ioValue(
                  'DISK WRITE',
                  writeRate < 0
                      ? 'Unavailable'
                      : '${writeRate.toStringAsFixed(0)} B/s',
                  DashboardTheme.orange,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRamPanel() {
    return DashboardCommon.panel(
      child: Row(
        children: [
          const Icon(
            Icons.memory_rounded,
            color: DashboardTheme.purple,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Physical RAM currently in use: ${usedRam.toStringAsFixed(1)} MB',
              style: const TextStyle(color: DashboardTheme.text, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ioValue(String title, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: DashboardTheme.muted,
            fontSize: 9,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
