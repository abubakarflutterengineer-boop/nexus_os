import 'package:flutter/material.dart';

import '../../controllers/gpu_controller.dart';
import '../../core/theme/gpu_theme.dart';
import 'gpu_common.dart';

class GpuMemorySection extends StatelessWidget {
  final GpuController controller;

  const GpuMemorySection({super.key, required this.controller});

  double _number(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return -1;
  }

  String _formatMemory(dynamic value) {
    final bytes = _number(value);

    if (bytes < 0) {
      return 'N/A';
    }

    final gb = bytes / (1024 * 1024 * 1024);

    if (gb >= 1) {
      return '${gb.toStringAsFixed(2)} GB';
    }

    final mb = bytes / (1024 * 1024);

    return '${mb.toStringAsFixed(0)} MB';
  }

  double _memoryPercent(dynamic usedValue, dynamic totalValue) {
    final used = _number(usedValue);
    final total = _number(totalValue);

    if (used < 0 || total <= 0) {
      return -1;
    }

    final percentage = (used / total) * 100;

    return percentage.clamp(0.0, 100.0).toDouble();
  }

  Widget _memoryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: GpuTheme.muted, fontSize: 12),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: GpuTheme.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _memoryBlock({
    required String title,
    required dynamic used,
    required dynamic total,
    required dynamic budget,
    required Color accent,
  }) {
    final percentage = _memoryPercent(used, total);
    final hasPercentage = percentage >= 0;

    return GpuPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: GpuTheme.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                hasPercentage ? '${percentage.toStringAsFixed(1)}%' : 'N/A',
                style: TextStyle(
                  color: accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: hasPercentage ? percentage / 100 : 0,
              minHeight: 6,
              backgroundColor: GpuTheme.progressBackground,
              valueColor: AlwaysStoppedAnimation<Color>(
                hasPercentage ? accent : GpuTheme.muted,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _memoryRow('Current usage', _formatMemory(used)),
          _memoryRow('Adapter capacity', _formatMemory(total)),
          _memoryRow('Budget', _formatMemory(budget)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gpu = controller.gpu;

    final dedicatedUsed = gpu['dedicatedMemoryUsed'];
    final dedicatedTotal = gpu['dedicatedMemoryTotal'];
    final dedicatedBudget = gpu['dedicatedMemoryBudget'];

    final sharedUsed = gpu['sharedMemoryUsed'];
    final sharedBudget = gpu['sharedMemoryBudget'];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 700;

        final dedicatedPanel = _memoryBlock(
          title: 'Dedicated GPU Memory',
          used: dedicatedUsed,
          total: dedicatedTotal,
          budget: dedicatedBudget,
          accent: GpuTheme.bronze,
        );

        final sharedPanel = _memoryBlock(
          title: 'Shared GPU Memory',
          used: sharedUsed,
          total: sharedBudget,
          budget: sharedBudget,
          accent: GpuTheme.violet,
        );

        if (wide) {
          const spacing = 14.0;
          final itemWidth = (constraints.maxWidth - spacing) / 2;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: itemWidth, child: dedicatedPanel),
              const SizedBox(width: spacing),
              SizedBox(width: itemWidth, child: sharedPanel),
            ],
          );
        }

        return Column(
          children: [dedicatedPanel, const SizedBox(height: 14), sharedPanel],
        );
      },
    );
  }
}
