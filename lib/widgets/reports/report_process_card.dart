import 'package:flutter/material.dart';
import 'package:nexus_os/widgets/reports/reports_view_style.dart';

class ReportProcessCard extends StatelessWidget {
  final dynamic process;

  const ReportProcessCard({super.key, required this.process});

  @override
  Widget build(BuildContext context) {
    final cpu = _toDouble(process.cpu);
    final memory = _toDouble(process.memory);

    final status = process.status.toString();
    final type = process.type.toString();
    final name = process.name.toString();
    final pid = process.pid;

    final isRunning = status.toLowerCase().contains('running');
    final statusColor = isRunning
        ? ReportViewStyles.green
        : ReportViewStyles.orange;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: ReportViewStyles.processDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_processIcon(type), color: ReportViewStyles.green, size: 21),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ReportViewStyles.text,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'PID $pid  •  $type',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ReportViewStyles.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 400;

              if (compact) {
                return Column(
                  children: [
                    _buildCpuMetric(cpu),
                    const SizedBox(height: 16),
                    _buildMemoryMetric(memory),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: _buildCpuMetric(cpu)),
                  const SizedBox(width: 24),
                  Expanded(child: _buildMemoryMetric(memory)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCpuMetric(double cpu) {
    final progress = (cpu / 100).clamp(0.0, 1.0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'CPU USAGE',
                style: TextStyle(
                  color: ReportViewStyles.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            Text(
              '${cpu.toStringAsFixed(1)}%',
              style: const TextStyle(
                color: ReportViewStyles.orange,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            backgroundColor: ReportViewStyles.border,
            valueColor: const AlwaysStoppedAnimation<Color>(
              ReportViewStyles.orange,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMemoryMetric(double memory) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'MEMORY',
            style: TextStyle(
              color: ReportViewStyles.muted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Text(
          '${memory.toStringAsFixed(1)} MB',
          style: const TextStyle(
            color: ReportViewStyles.purple,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  IconData _processIcon(String type) {
    final value = type.toLowerCase();

    if (value.contains('system') || value.contains('service')) {
      return Icons.settings_rounded;
    }

    if (value.contains('browser') || value.contains('web')) {
      return Icons.language_rounded;
    }

    if (value.contains('app') || value.contains('application')) {
      return Icons.apps_rounded;
    }

    if (value.contains('background')) {
      return Icons.layers_outlined;
    }

    return Icons.memory_rounded;
  }
}
