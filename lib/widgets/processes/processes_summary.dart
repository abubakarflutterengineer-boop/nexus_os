import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/process_theme.dart';
import '../../modules/processes/controllers/process_controller.dart';

class ProcessesSummary extends StatelessWidget {
  final ProcessController controller;

  const ProcessesSummary({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final cards = [
        _SummaryInfo(
          title: 'Total Processes',
          value: '${controller.processes.length}',
          subtitle: 'Windows processes',
          icon: Icons.memory_rounded,
          color: ProcessesTheme.accent,
        ),
        _SummaryInfo(
          title: 'CPU Usage',
          value: '${controller.totalCpu.toStringAsFixed(1)}%',
          subtitle: 'Observed process CPU',
          icon: Icons.speed_rounded,
          color: ProcessesTheme.cpuColor,
        ),
        _SummaryInfo(
          title: 'Memory Used',
          value: '${(controller.totalMemory / 1024).toStringAsFixed(2)} GB',
          subtitle: 'Combined working sets',
          icon: Icons.storage_rounded,
          color: ProcessesTheme.memoryColor,
        ),
        _SummaryInfo(
          title: 'Applications',
          value: '${controller.applicationCount}',
          subtitle: '${controller.backgroundCount} background processes',
          icon: Icons.apps_rounded,
          color: const Color(0xFFAAA49A),
        ),
      ];

      return LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth < 500 ? 2 : 4;

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cards.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              mainAxisExtent: 82,
            ),
            itemBuilder: (context, index) {
              return _SummaryCard(info: cards[index]);
            },
          );
        },
      );
    });
  }
}

class _SummaryCard extends StatelessWidget {
  final _SummaryInfo info;

  const _SummaryCard({required this.info});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: ProcessesTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ProcessesTheme.border, width: 0.7),
      ),
      child: Row(
        children: [
          Icon(info.icon, color: info.color, size: 19),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ProcessesTheme.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  info.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ProcessesTheme.textColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  info.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ProcessesTheme.subtle,
                    fontSize: 8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryInfo {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _SummaryInfo({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}
