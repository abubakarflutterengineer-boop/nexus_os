import 'package:flutter/material.dart';

import '../../controllers/gpu_controller.dart';
import '../../core/theme/gpu_theme.dart';
import 'gpu_common.dart';

class GpuOverviewSection extends StatelessWidget {
  final GpuController controller;

  const GpuOverviewSection({super.key, required this.controller});

  double _number(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return -1;
  }

  double _clampPercent(double value) {
    if (value < 0) return 0;
    if (value > 100) return 100;
    return value;
  }

  String _percentage(dynamic value) {
    final number = _number(value);

    if (number < 0) return 'N/A';

    return '${number.toStringAsFixed(1)}%';
  }

  String _memory(dynamic value) {
    final bytes = _number(value);

    if (bytes < 0) return 'N/A';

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

    return _clampPercent((used / total) * 100);
  }

  Widget _metric({
    required String title,
    required String value,
    required String subtitle,
    required double percent,
    required IconData icon,
    required Color accent,
  }) {
    final available = percent >= 0;

    return GpuPanel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 17),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: GpuTheme.muted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 17),
          SizedBox(
            width: 112,
            height: 112,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: available ? percent / 100 : 0,
                    strokeWidth: 9,
                    strokeCap: StrokeCap.round,
                    backgroundColor: GpuTheme.progressBackground,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      available ? accent : GpuTheme.muted,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: accent, size: 18),
                    const SizedBox(height: 5),
                    Text(
                      available ? '${percent.toStringAsFixed(1)}%' : 'N/A',
                      maxLines: 1,
                      style: const TextStyle(
                        color: GpuTheme.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: GpuTheme.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(color: GpuTheme.muted, fontSize: 10),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gpu = controller.gpu;

    final dedicatedPercent = _memoryPercent(
      gpu['dedicatedMemoryUsed'],
      gpu['dedicatedMemoryTotal'],
    );

    final sharedPercent = _memoryPercent(
      gpu['sharedMemoryUsed'],
      gpu['sharedMemoryBudget'],
    );

    final utilization = controller.utilizationAvailable
        ? _clampPercent(_number(gpu['utilization']))
        : -1.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final columns = width >= 850
            ? 3
            : width >= 430
            ? 2
            : 1;

        const spacing = 13.0;

        final itemWidth = (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            SizedBox(
              width: itemWidth,
              child: _metric(
                title: 'GPU Utilization',
                value: controller.utilizationAvailable
                    ? _percentage(gpu['utilization'])
                    : 'N/A',
                subtitle: 'Overall GPU activity',
                percent: utilization,
                icon: Icons.speed_rounded,
                accent: GpuTheme.primary,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _metric(
                title: 'Dedicated VRAM',
                value: _memory(gpu['dedicatedMemoryUsed']),
                subtitle: 'Of ${_memory(gpu['dedicatedMemoryTotal'])}',
                percent: controller.memoryAvailable ? dedicatedPercent : -1,
                icon: Icons.memory_rounded,
                accent: GpuTheme.bronze,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _metric(
                title: 'Shared Memory',
                value: _memory(gpu['sharedMemoryUsed']),
                subtitle: 'Of ${_memory(gpu['sharedMemoryBudget'])}',
                percent: controller.memoryAvailable ? sharedPercent : -1,
                icon: Icons.storage_rounded,
                accent: GpuTheme.violet,
              ),
            ),
          ],
        );
      },
    );
  }
}
