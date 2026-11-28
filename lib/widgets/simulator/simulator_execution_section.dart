import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/simulator_theme.dart';
import '../../data/models/simulator/gant_slice.dart';
import '../../data/models/simulator/simulation_result.dart';
import 'simulator_common.dart';

class SimulatorExecutionSection extends StatelessWidget {
  final SimulationResult? result;

  const SimulatorExecutionSection({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return SimulatorSection(
      title: 'CPU Execution Timeline',
      subtitle: 'Visual execution order and time allocation',
      icon: Icons.timeline_rounded,
      child: result == null
          ? const SimulatorEmptyState(
              icon: Icons.play_circle_outline_rounded,
              title: 'No execution timeline yet',
              description:
                  'Select a scheduling algorithm and run the simulation.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _GanttCard(result: result!),
                const SizedBox(height: 20),
                const Text(
                  'EXECUTION ORDER',
                  style: TextStyle(
                    color: SimulatorTheme.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 10),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: result!.slices.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 7),
                  itemBuilder: (context, index) {
                    return _ExecutionTile(slice: result!.slices[index]);
                  },
                ),
              ],
            ),
    );
  }
}

class _GanttCard extends StatelessWidget {
  final SimulationResult result;

  const _GanttCard({required this.result});

  double _sliceWidth(GanttSlice slice) {
    return math.max(64.0, slice.duration * 32.0);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SimulatorTheme.background,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: SimulatorTheme.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Gantt chart',
                  style: TextStyle(
                    color: SimulatorTheme.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${result.totalTime} total units',
                style: const TextStyle(
                  color: SimulatorTheme.muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (result.slices.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No execution data available',
                  style: TextStyle(color: SimulatorTheme.muted, fontSize: 11),
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: result.slices.map((slice) {
                      final idle = slice.processId == 'Idle';
                      final color = idle
                          ? SimulatorTheme.muted
                          : SimulatorTheme.processColor(slice.processId);

                      return Container(
                        width: _sliceWidth(slice),
                        height: 52,
                        margin: const EdgeInsets.only(right: 3),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: color.withValues(alpha: 0.55),
                            width: 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              slice.processId,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: color,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${slice.duration} units',
                              style: const TextStyle(
                                color: SimulatorTheme.muted,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: result.slices.map((slice) {
                      return SizedBox(
                        width: _sliceWidth(slice),
                        child: Text(
                          '${slice.start} – ${slice.end}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: SimulatorTheme.muted,
                            fontSize: 9,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ExecutionTile extends StatelessWidget {
  final GanttSlice slice;

  const _ExecutionTile({required this.slice});

  @override
  Widget build(BuildContext context) {
    final idle = slice.processId == 'Idle';
    final color = idle
        ? SimulatorTheme.muted
        : SimulatorTheme.processColor(slice.processId);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: SimulatorTheme.background,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: SimulatorTheme.border, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  idle ? 'CPU Idle' : '${slice.processId} executed',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SimulatorTheme.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${slice.duration} time units',
                  style: const TextStyle(
                    color: SimulatorTheme.muted,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${slice.start} → ${slice.end}',
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
