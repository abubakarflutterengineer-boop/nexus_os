import 'package:flutter/material.dart';
import 'package:nexus_os/core/theme/dashboard_theme.dart';
import 'package:nexus_os/widgets/dashboard/process_value.dart';

import '../../data/models/dashboard/dashboard_formatters.dart';
import '../../data/models/dashboard/process_info.dart';

class ProcessCard extends StatelessWidget {
  final ProcessInfo process;
  final int rank;

  const ProcessCard({super.key, required this.process, required this.rank});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: DashboardTheme.panelLight,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: DashboardTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$rank. ${process.name}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: DashboardTheme.text,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'PID: ${process.pid == 0 ? '—' : process.pid}',
            style: const TextStyle(color: DashboardTheme.muted, fontSize: 9),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ProcessValue(
                  label: 'CPU',
                  value: '${process.cpu.toStringAsFixed(1)}%',
                  color: DashboardTheme.cyan,
                  progress: process.cpu,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ProcessValue(
                  label: 'MEMORY',
                  value: DashboardFormatters.memory(process.memoryMb),
                  color: DashboardTheme.purple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
