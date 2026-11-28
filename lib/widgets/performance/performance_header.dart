import 'package:flutter/material.dart';

import '../../controllers/performance_controller.dart';
import '../../core/theme/app_colors.dart';

class PerformanceHeader extends StatelessWidget {
  final PerformanceController controller;

  const PerformanceHeader({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 520;

            final heading = const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Performance',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Monitor system resource utilization',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            );

            final actions = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.circle, color: AppColors.primary, size: 8),
                const SizedBox(width: 7),
                const Text(
                  'LIVE',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  tooltip: 'Refresh now',
                  visualDensity: VisualDensity.compact,
                  onPressed: controller.refreshing
                      ? null
                      : () => controller.refreshData(manual: true),
                  icon: Icon(
                    Icons.refresh_rounded,
                    size: 20,
                    color: controller.refreshing
                        ? AppColors.muted
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            );

            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  heading,
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.centerRight, child: actions),
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: heading),
                actions,
              ],
            );
          },
        ),

        const SizedBox(height: 25),

        LayoutBuilder(
          builder: (context, constraints) {
            final overview = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Performance overview',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Last updated: ${controller.lastUpdatedText}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 11),
                ),
              ],
            );

            final selector = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'History',
                  style: TextStyle(color: AppColors.muted, fontSize: 11),
                ),
                const SizedBox(width: 8),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: controller.selectedRange,
                    dropdownColor: AppColors.panel,
                    borderRadius: BorderRadius.circular(10),
                    style: const TextStyle(color: AppColors.text, fontSize: 12),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.muted,
                      size: 19,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: '30 seconds',
                        child: Text('30 seconds'),
                      ),
                      DropdownMenuItem(
                        value: '1 minute',
                        child: Text('1 minute'),
                      ),
                      DropdownMenuItem(
                        value: '5 minutes',
                        child: Text('5 minutes'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        controller.setSelectedRange(value);
                      }
                    },
                  ),
                ),
              ],
            );

            if (constraints.maxWidth < 450) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  overview,
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.centerRight, child: selector),
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: overview),
                selector,
              ],
            );
          },
        ),
      ],
    );
  }
}
