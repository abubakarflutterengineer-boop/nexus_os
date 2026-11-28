import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/process_theme.dart';
import '../../modules/processes/controllers/process_controller.dart';

class ProcessesHeader extends StatelessWidget {
  final ProcessController controller;
  final bool compact;

  const ProcessesHeader({
    super.key,
    required this.controller,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Processes',
                style: TextStyle(
                  color: ProcessesTheme.textColor,
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                compact
                    ? 'Monitor running processes.'
                    : 'Monitor and manage processes running on your computer.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ProcessesTheme.muted,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Windows Process Monitoring',
                style: TextStyle(
                  color: ProcessesTheme.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.7,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Obx(() {
          final refreshing = controller.isRefreshing.value;

          return IconButton(
            tooltip: 'Refresh processes',
            onPressed: refreshing ? null : controller.refreshProcesses,
            visualDensity: VisualDensity.compact,
            icon: refreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ProcessesTheme.accent,
                    ),
                  )
                : const Icon(Icons.refresh_rounded, size: 21),
            color: ProcessesTheme.textColor,
            disabledColor: ProcessesTheme.subtle,
          );
        }),
      ],
    );
  }
}
