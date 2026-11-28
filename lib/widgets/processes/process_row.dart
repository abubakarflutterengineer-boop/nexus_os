import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/process_theme.dart';
import '../../data/models/process_model.dart';
import '../../modules/processes/controllers/process_controller.dart';

class ProcessRow extends StatelessWidget {
  final ProcessInfo process;
  final ProcessController controller;

  const ProcessRow({
    super.key,
    required this.process,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selected = controller.selectedProcessId.value == process.pid;

      final isApp = process.type == 'App';

      return Material(
        color: selected
            ? ProcessesTheme.accent.withValues(alpha: 0.08)
            : Colors.transparent,
        child: InkWell(
          onTap: () => controller.selectProcess(process),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: ProcessesTheme.border, width: 0.5),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Row(
                    children: [
                      Icon(
                        isApp ? Icons.apps_rounded : Icons.memory_rounded,
                        color: isApp
                            ? ProcessesTheme.accent
                            : ProcessesTheme.muted,
                        size: 19,
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              process.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: ProcessesTheme.textColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              process.type,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: ProcessesTheme.subtle,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '${process.pid}',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: ProcessesTheme.muted,
                      fontSize: 10,
                      fontFamily: 'Consolas',
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '${process.cpu.toStringAsFixed(1)}%',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: ProcessesTheme.cpuColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    '${process.memory.toStringAsFixed(1)} MB',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: ProcessesTheme.memoryColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
