
import 'package:flutter/material.dart';

import '../../controllers/simulator_controller.dart';
import '../../core/theme/simulator_theme.dart';
import '../../data/models/simulator/performance_data.dart';
import '../../widgets/simulator/simulator_common.dart';

class SimulatorPerformanceSection extends StatelessWidget {
  final SimulatorController controller;

  const SimulatorPerformanceSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final result = controller.result;

    final cards = <PerformanceData>[
      PerformanceData(
        title: 'CPU UTILIZATION',
        value: result == null
            ? '--'
            : '${(result.utilization * 100).toStringAsFixed(1)}%',
        subtitle: 'Processor active time',
        progress: result?.utilization ?? 0,
        color: SimulatorTheme.sage,
        icon: Icons.memory_rounded,
      ),
      PerformanceData(
        title: 'WAITING TIME',
        value: result?.averageWaiting.toStringAsFixed(2) ?? '--',
        subtitle: 'Average waiting',
        progress: result == null
            ? 0
            : controller.progress(
                result.averageWaiting,
                result.totalTime,
              ),
        color: SimulatorTheme.orange,
        icon: Icons.hourglass_bottom_rounded,
      ),
      PerformanceData(
        title: 'TURNAROUND',
        value: result?.averageTurnaround.toStringAsFixed(2) ?? '--',
        subtitle: 'Average turnaround',
        progress: result == null
            ? 0
            : controller.progress(
                result.averageTurnaround,
                result.totalTime,
              ),
        color: SimulatorTheme.blueGrey,
        icon: Icons.timelapse_rounded,
      ),
      PerformanceData(
        title: 'RESPONSE TIME',
        value: result?.averageResponse.toStringAsFixed(2) ?? '--',
        subtitle: 'First CPU response',
        progress: result == null
            ? 0
            : controller.progress(
                result.averageResponse,
                result.totalTime,
              ),
        color: SimulatorTheme.rose,
        icon: Icons.speed_rounded,
      ),
      PerformanceData(
        title: 'PROCESSES',
        value: '${controller.processes.length}',
        subtitle: 'Configured processes',
        progress: (controller.processes.length / 10).clamp(0.0, 1.0),
        color: const Color(0xFFB0A18A),
        icon: Icons.account_tree_rounded,
      ),
    ];

    return SimulatorSection(
      title: 'Process Performance',
      subtitle: 'CPU statistics and scheduling metrics',
      icon: Icons.analytics_outlined,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth < 430 ? 1 : 2;

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cards.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              mainAxisExtent: 116,
            ),
            itemBuilder: (context, index) {
              return _PerformanceCard(data: cards[index]);
            },
          );
        },
      ),
    );
  }
}

class _PerformanceCard extends StatelessWidget {
  final PerformanceData data;

  const _PerformanceCard({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final progress = data.progress.clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: SimulatorTheme.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: SimulatorTheme.border,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 66,
            height: 66,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 62,
                  height: 62,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 5,
                    strokeCap: StrokeCap.round,
                    backgroundColor: SimulatorTheme.border,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      data.color,
                    ),
                  ),
                ),
                Text(
                  '${(progress * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: data.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SimulatorTheme.muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  data.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SimulatorTheme.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SimulatorTheme.muted,
                    fontSize: 9,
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
