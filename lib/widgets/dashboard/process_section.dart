import 'package:flutter/material.dart';
import 'package:nexus_os/widgets/dashboard/process_card.dart';

import '../../core/theme/dashboard_theme.dart';
import '../../data/models/dashboard/process_info.dart';
import 'dashboard_common.dart';

class ProcessSection extends StatelessWidget {
  final List<ProcessInfo> processes;
  final String? error;

  const ProcessSection({
    super.key,
    required this.processes,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    final visible = processes.take(10).toList();

    return DashboardCommon.panel(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Live Running Processes',
                  style: TextStyle(
                    color: DashboardTheme.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: DashboardTheme.green.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  '${processes.length} RUNNING',
                  style: const TextStyle(
                    color: DashboardTheme.green,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          const Text(
            'Processes currently detected by Windows, ordered by CPU usage',
            style: TextStyle(color: DashboardTheme.muted, fontSize: 10),
          ),
          const SizedBox(height: 16),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: DashboardCommon.empty(
                error ?? 'Waiting for process information',
                Icons.memory_rounded,
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 560 ? 2 : 1;
                final tileWidth =
                    (constraints.maxWidth - (columns - 1) * 10) / columns;

                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (int index = 0; index < visible.length; index++)
                      SizedBox(
                        width: tileWidth,
                        child: ProcessCard(
                          process: visible[index],
                          rank: index + 1,
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

