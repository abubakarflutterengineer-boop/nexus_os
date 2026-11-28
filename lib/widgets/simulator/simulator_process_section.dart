import 'package:flutter/material.dart';

import '../../controllers/simulator_controller.dart';
import '../../core/theme/simulator_theme.dart';
import '../../data/models/simulator/process_model.dart';
import 'simulator_common.dart';

class SimulatorProcessSection extends StatelessWidget {
  final SimulatorController controller;
  final VoidCallback onAddProcess;
  final ValueChanged<String> onMessage;

  const SimulatorProcessSection({
    super.key,
    required this.controller,
    required this.onAddProcess,
    required this.onMessage,
  });

  @override
  Widget build(BuildContext context) {
    final processes = controller.processes;

    return SimulatorSection(
      title: 'Process Configuration',
      subtitle: 'Manage arrival, burst and priority values',
      icon: Icons.view_list_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 390;

              return Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 10,
                children: [
                  Text(
                    '${processes.length} processes configured',
                    style: const TextStyle(
                      color: SimulatorTheme.muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SimulatorActionButton(
                        label: compact ? 'Add' : 'Add process',
                        icon: Icons.add_rounded,
                        onTap: onAddProcess,
                        primary: true,
                      ),
                      const SizedBox(width: 5),
                      PopupMenuButton<String>(
                        color: SimulatorTheme.panelLight,
                        tooltip: 'Process options',
                        icon: const Icon(
                          Icons.more_horiz_rounded,
                          color: SimulatorTheme.muted,
                          size: 21,
                        ),
                        onSelected: (value) {
                          if (value == 'example') {
                            controller.loadExample();
                            onMessage('Example processes loaded.');
                          } else if (value == 'clear') {
                            controller.clearProcesses();
                            onMessage('All processes cleared.');
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'example',
                            child: Text(
                              'Load example',
                              style: TextStyle(
                                color: SimulatorTheme.white,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          PopupMenuItem(
                            value: 'clear',
                            child: Text(
                              'Clear all',
                              style: TextStyle(
                                color: SimulatorTheme.white,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          if (processes.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 25),
              decoration: BoxDecoration(
                color: SimulatorTheme.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: SimulatorTheme.border),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    color: SimulatorTheme.muted,
                    size: 25,
                  ),
                  SizedBox(height: 9),
                  Text(
                    'No processes configured',
                    style: TextStyle(
                      color: SimulatorTheme.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Add a process to begin your simulation.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: SimulatorTheme.muted, fontSize: 10),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: processes.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                return _ProcessTile(
                  process: processes[index],
                  onRemove: () {
                    controller.removeProcess(processes[index].id);
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}

class _ProcessTile extends StatelessWidget {
  final ProcessModel process;
  final VoidCallback onRemove;

  const _ProcessTile({required this.process, required this.onRemove});

  Widget _value(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: SimulatorTheme.muted,
            fontSize: 8,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: SimulatorTheme.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = SimulatorTheme.processColor(process.id);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: SimulatorTheme.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: SimulatorTheme.border, width: 1),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 350;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 38,
                child: Text(
                  process.id,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Wrap(
                  spacing: compact ? 16 : 28,
                  runSpacing: 10,
                  children: [
                    _value('ARRIVAL', '${process.arrival}'),
                    _value('BURST', '${process.burst}'),
                    _value('PRIORITY', '${process.priority}'),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: onRemove,
                tooltip: 'Remove process',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                icon: const Icon(
                  Icons.close_rounded,
                  color: SimulatorTheme.muted,
                  size: 17,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class SimulatorAddProcessDialog {
  static Future<void> show(
    BuildContext context, {
    required SimulatorController controller,
    required ValueChanged<String> onMessage,
  }) async {
    final arrivalController = TextEditingController(text: '0');
    final burstController = TextEditingController(text: '5');
    final priorityController = TextEditingController(text: '1');

    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: SimulatorTheme.panelLight,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: SimulatorTheme.border),
            ),
            title: const Text(
              'Create process',
              style: TextStyle(
                color: SimulatorTheme.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: SizedBox(
              width: 350,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _dialogField(arrivalController, 'Arrival time'),
                  const SizedBox(height: 12),
                  _dialogField(burstController, 'Burst time'),
                  const SizedBox(height: 12),
                  _dialogField(priorityController, 'Priority'),
                ],
              ),
            ),
            actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: SimulatorTheme.muted, fontSize: 12),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: SimulatorTheme.sage,
                  foregroundColor: SimulatorTheme.background,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                onPressed: () {
                  final arrival = int.tryParse(arrivalController.text);
                  final burst = int.tryParse(burstController.text);
                  final priority = int.tryParse(priorityController.text);

                  if (arrival == null || burst == null || priority == null) {
                    onMessage('Please enter valid process values.');
                    return;
                  }

                  final error = controller.addProcess(
                    arrival: arrival,
                    burst: burst,
                    priority: priority,
                  );

                  if (error != null) {
                    onMessage(error);
                    return;
                  }

                  Navigator.pop(dialogContext);
                  onMessage('Process created successfully.');
                },
                child: const Text(
                  'Create',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          );
        },
      );
    } finally {
      arrivalController.dispose();
      burstController.dispose();
      priorityController.dispose();
    }
  }

  static Widget _dialogField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: const TextStyle(color: SimulatorTheme.white, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: SimulatorTheme.muted, fontSize: 12),
        filled: true,
        fillColor: SimulatorTheme.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: SimulatorTheme.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: SimulatorTheme.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: SimulatorTheme.sage),
        ),
      ),
    );
  }
}
