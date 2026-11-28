import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/process_theme.dart';
import '../../data/models/process_model.dart';
import '../../modules/processes/controllers/process_controller.dart';

class ProcessDetailsPanel extends StatelessWidget {
  final ProcessController controller;

  const ProcessDetailsPanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: ProcessesTheme.panelDecoration(),
      child: Obx(() {
        final process = controller.selectedProcess;

        if (process == null) {
          return _buildEmptyDetails();
        }

        return _buildSelectedDetails(context, process);
      }),
    );
  }

  Widget _buildEmptyDetails() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.touch_app_outlined,
            color: ProcessesTheme.subtle,
            size: 26,
          ),
          SizedBox(height: 12),
          Text(
            'Select a process',
            style: TextStyle(
              color: ProcessesTheme.textColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Process information will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: ProcessesTheme.muted, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedDetails(BuildContext context, ProcessInfo process) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Process Details',
          style: TextStyle(
            color: ProcessesTheme.textColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 18),
        Expanded(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Icon(
                    process.type == 'App'
                        ? Icons.apps_rounded
                        : Icons.memory_rounded,
                    color: ProcessesTheme.accent,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    process.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ProcessesTheme.textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Center(
                  child: Text(
                    process.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: ProcessesTheme.muted,
                      fontSize: 10,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Divider(color: ProcessesTheme.border, height: 1),
                const SizedBox(height: 15),
                _detailRow('Process ID', '${process.pid}'),
                _detailRow('Type', process.type),
                _detailRow('Status', process.status),
                _detailRow('CPU Usage', '${process.cpu.toStringAsFixed(2)}%'),
                _detailRow('Memory', '${process.memory.toStringAsFixed(2)} MB'),
                const SizedBox(height: 12),
                const Text(
                  'Resource Usage',
                  style: TextStyle(
                    color: ProcessesTheme.textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 15),
                _resourceBar(
                  'CPU',
                  process.cpu / 100,
                  '${process.cpu.toStringAsFixed(1)}%',
                  ProcessesTheme.cpuColor,
                ),
                const SizedBox(height: 17),
                _resourceBar(
                  'Memory',
                  process.memory / 1024,
                  '${process.memory.toStringAsFixed(1)} MB',
                  ProcessesTheme.memoryColor,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 37,
                  child: OutlinedButton.icon(
                    onPressed: process.pid <= 4
                        ? null
                        : () => _confirmEndTask(context, process),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ProcessesTheme.danger,
                      disabledForegroundColor: ProcessesTheme.subtle,
                      side: const BorderSide(color: ProcessesTheme.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    icon: const Icon(Icons.stop_circle_outlined, size: 16),
                    label: const Text(
                      'End Task',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Critical Windows processes should not be terminated.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ProcessesTheme.subtle, fontSize: 9),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: ProcessesTheme.muted, fontSize: 11),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: ProcessesTheme.textColor,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resourceBar(
    String label,
    double value,
    String displayValue,
    Color color,
  ) {
    final safeValue = value.isFinite ? value.clamp(0.0, 1.0).toDouble() : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: ProcessesTheme.muted,
                  fontSize: 10,
                ),
              ),
            ),
            Text(
              displayValue,
              style: const TextStyle(
                color: ProcessesTheme.textColor,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: safeValue,
            minHeight: 5,
            backgroundColor: ProcessesTheme.background,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmEndTask(
    BuildContext context,
    ProcessInfo process,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: ProcessesTheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
            side: const BorderSide(color: ProcessesTheme.border),
          ),
          title: const Text(
            'End Task?',
            style: TextStyle(
              color: ProcessesTheme.textColor,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Are you sure you want to terminate '
            '${process.name} (PID ${process.pid})?\n\n'
            'The application may close and unsaved work could be lost.',
            style: const TextStyle(
              color: ProcessesTheme.muted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: ProcessesTheme.muted),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: ProcessesTheme.danger,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('End Process'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await controller.terminateProcess(process);
  }
}
