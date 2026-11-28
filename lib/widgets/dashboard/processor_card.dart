import 'package:flutter/material.dart';
import 'package:nexus_os/core/theme/dashboard_theme.dart';
import 'package:nexus_os/data/models/dashboard/dashboard_formatters.dart';
import 'package:nexus_os/data/models/dashboard/logical_processor_info.dart';

import 'dashboard_common.dart';

class ProcessorCard extends StatelessWidget {
  final LogicalProcessorInfo processor;
  final Color color;
  final double ramUsage;
  final double usedRamMb;
  final double totalRamMb;
  final double storageUsage;
  final double storageUsed;
  final bool cacheAvailable;
  final double cacheHitPercent;

  const ProcessorCard({
    super.key,
    required this.processor,
    required this.color,
    required this.ramUsage,
    required this.usedRamMb,
    required this.totalRamMb,
    required this.storageUsage,
    required this.storageUsed,
    required this.cacheAvailable,
    required this.cacheHitPercent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DashboardTheme.panel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: DashboardTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  processor.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: DashboardTheme.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '#${processor.index}',
                style: const TextStyle(
                  color: DashboardTheme.muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Processor and system resource monitoring',
            style: TextStyle(color: DashboardTheme.muted, fontSize: 9),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = (constraints.maxWidth - 10) / 2;

              return Wrap(
                spacing: 10,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: _circleMetric(
                      'CPU USAGE',
                      processor.usage,
                      '${processor.usage.toStringAsFixed(1)}%',
                      color,
                      'This processor',
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _circleMetric(
                      'RAM USAGE',
                      ramUsage,
                      totalRamMb > 0
                          ? '${ramUsage.toStringAsFixed(1)}%'
                          : 'N/A',
                      DashboardTheme.purple,
                      totalRamMb > 0
                          ? '${DashboardFormatters.memory(usedRamMb)} used'
                          : 'Unavailable',
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _circleMetric(
                      'STORAGE',
                      storageUsage,
                      storageUsage >= 0
                          ? '${storageUsage.toStringAsFixed(1)}%'
                          : 'N/A',
                      DashboardTheme.orange,
                      storageUsage >= 0
                          ? '${DashboardFormatters.bytes(storageUsed)} used'
                          : 'Unavailable',
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _circleMetric(
                      'CACHE HIT',
                      cacheHitPercent,
                      cacheAvailable
                          ? '${cacheHitPercent.toStringAsFixed(1)}%'
                          : 'N/A',
                      DashboardTheme.green,
                      cacheAvailable ? 'System-wide cache' : 'Unavailable',
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: DashboardTheme.border),
          const SizedBox(height: 13),
          const Text(
            'Processor Activity',
            style: TextStyle(
              color: DashboardTheme.muted,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _detail(
                  'Interrupt time',
                  '${processor.interruptPercent.toStringAsFixed(2)}%',
                ),
              ),
              Expanded(
                child: _detail(
                  'DPC time',
                  '${processor.dpcPercent.toStringAsFixed(2)}%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: _detail(
                  'Interrupts / sec',
                  processor.interruptsPerSecond.toStringAsFixed(0),
                ),
              ),
              Expanded(
                child: _detail(
                  'DPCs / sec',
                  processor.dpcsPerSecond.toStringAsFixed(0),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _circleMetric(
    String label,
    double value,
    String display,
    Color color,
    String detail,
  ) {
    final available = display != 'N/A';

    return Column(
      children: [
        DashboardCommon.circle(
          available ? value : 0,
          available ? color : DashboardTheme.muted,
          display,
          size: 72,
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: DashboardTheme.muted,
            fontSize: 9,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          detail,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: available ? color : DashboardTheme.muted,
            fontSize: 9,
          ),
        ),
      ],
    );
  }

  Widget _detail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: DashboardTheme.muted, fontSize: 10),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: DashboardTheme.text,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
