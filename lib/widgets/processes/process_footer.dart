import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/process_theme.dart';
import '../../modules/processes/controllers/process_controller.dart';

class ProcessFooter extends StatelessWidget {
  final ProcessController controller;

  const ProcessFooter({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: ProcessesTheme.border, width: 0.7),
        ),
      ),
      child: Row(
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              color: ProcessesTheme.memoryColor,
              shape: BoxShape.circle,
            ),
            child: SizedBox(width: 6, height: 6),
          ),
          const SizedBox(width: 7),
          const Expanded(
            child: Text(
              'Process monitoring active',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: ProcessesTheme.subtle, fontSize: 9),
            ),
          ),
          const SizedBox(width: 8),
          Obx(
            () => Text(
              '${controller.backgroundCount} background',
              style: const TextStyle(color: ProcessesTheme.muted, fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }
}
