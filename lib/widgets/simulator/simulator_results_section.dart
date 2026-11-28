import 'package:flutter/material.dart';

import '../../core/theme/simulator_theme.dart';
import '../../data/models/simulator/process_metric.dart';
import '../../data/models/simulator/simulation_result.dart';
import 'simulator_common.dart';

class SimulatorResultsSection extends StatelessWidget {
  final SimulationResult? result;
  final String algorithm;
  final int processCount;
  final int quantum;

  const SimulatorResultsSection({
    super.key,
    required this.result,
    required this.algorithm,
    required this.processCount,
    required this.quantum,
  });

  @override
  Widget build(BuildContext context) {
    return SimulatorSection(
      title: 'Detailed Process Results',
      subtitle: 'Completion, turnaround, waiting and response statistics',
      icon: Icons.analytics_outlined,
      child: result == null
          ? const SimulatorEmptyState(
              icon: Icons.analytics_outlined,
              title: 'No process results available',
              description:
                  'Run the simulation to calculate individual process metrics.',
            )
          : Column(
              children: [
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: result!.metrics.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    return _ProcessResultCard(metric: result!.metrics[index]);
                  },
                ),
                const SizedBox(height: 16),
                _SummaryCard(
                  result: result!,
                  algorithm: algorithm,
                  processCount: processCount,
                  quantum: quantum,
                ),
              ],
            ),
    );
  }
}

class _ProcessResultCard extends StatelessWidget {
  final ProcessMetric metric;

  const _ProcessResultCard({required this.metric});

  Widget _resultValue(String title, int value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: SimulatorTheme.muted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = SimulatorTheme.processColor(metric.process.id);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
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
              Text(
                metric.process.id,
                style: TextStyle(
                  color: color,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Arrival ${metric.process.arrival}  ·  Burst ${metric.process.burst}  ·  Priority ${metric.process.priority}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SimulatorTheme.muted,
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'CT ${metric.completion}',
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Container(height: 1, color: SimulatorTheme.border),
          const SizedBox(height: 13),
          Row(
            children: [
              _resultValue(
                'TURNAROUND',
                metric.turnaround,
                SimulatorTheme.sage,
              ),
              _resultValue('WAITING', metric.waiting, SimulatorTheme.orange),
              _resultValue(
                'RESPONSE',
                metric.response,
                SimulatorTheme.blueGrey,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final SimulationResult result;
  final String algorithm;
  final int processCount;
  final int quantum;

  const _SummaryCard({
    required this.result,
    required this.algorithm,
    required this.processCount,
    required this.quantum,
  });

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: SimulatorTheme.muted, fontSize: 12),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: SimulatorTheme.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SimulatorTheme.background,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: SimulatorTheme.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.summarize_outlined,
                color: SimulatorTheme.sage,
                size: 20,
              ),
              SizedBox(width: 9),
              Text(
                'Simulation Summary',
                style: TextStyle(
                  color: SimulatorTheme.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Container(height: 1, color: SimulatorTheme.border),
          const SizedBox(height: 7),
          _line('Algorithm', algorithm),
          _line('Processes', '$processCount'),
          if (algorithm == 'Round Robin')
            _line('Time quantum', '$quantum units'),
          _line('Total CPU burst', '${result.totalBurst} units'),
          _line('Total elapsed time', '${result.totalTime} units'),
          _line('CPU idle time', '${result.idleTime} units'),
          _line(
            'CPU utilization',
            '${(result.utilization * 100).toStringAsFixed(1)}%',
          ),
        ],
      ),
    );
  }
}
