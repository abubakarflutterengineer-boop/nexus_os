import 'package:flutter/material.dart';

import '../../core/theme/dashboard_theme.dart';
import '../../data/models/dashboard/logical_processor_info.dart';
import 'dashboard_common.dart';
import 'processor_card.dart';

class ProcessorSection extends StatelessWidget {
  final List<LogicalProcessorInfo> processors;
  final String? error;
  final double ramUsage;
  final double usedRamMb;
  final double totalRamMb;
  final double storageUsage;
  final double storageUsed;
  final bool cacheAvailable;
  final double cacheHitPercent;

  const ProcessorSection({
    super.key,
    required this.processors,
    required this.error,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Logical Processors',
                style: TextStyle(
                  color: DashboardTheme.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${processors.length} detected',
              style: const TextStyle(color: DashboardTheme.muted, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Individual processor utilization and system resource activity',
          style: TextStyle(color: DashboardTheme.muted, fontSize: 11),
        ),
        const SizedBox(height: 14),
        if (processors.isEmpty)
          DashboardCommon.panel(
            child: Text(
              error ?? 'Waiting for Windows processor information',
              style: const TextStyle(color: DashboardTheme.muted, fontSize: 11),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final columns = width < 500
                  ? 1
                  : width < 850
                  ? 2
                  : width < 1200
                  ? 3
                  : 4;
              final cardWidth = (width - (columns - 1) * 12) / columns;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final processor in processors)
                    SizedBox(
                      width: cardWidth,
                      child: ProcessorCard(
                        processor: processor,
                        color:
                            DashboardTheme.processorColors[processor.index
                                    .abs() %
                                DashboardTheme.processorColors.length],
                        ramUsage: ramUsage,
                        usedRamMb: usedRamMb,
                        totalRamMb: totalRamMb,
                        storageUsage: storageUsage,
                        storageUsed: storageUsed,
                        cacheAvailable: cacheAvailable,
                        cacheHitPercent: cacheHitPercent,
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}
