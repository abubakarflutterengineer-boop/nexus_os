import 'package:flutter/material.dart';

import '../../core/theme/simulator_theme.dart';

class SimulatorHeader extends StatelessWidget {
  final bool completed;

  const SimulatorHeader({super.key, required this.completed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        color: SimulatorTheme.panelLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: SimulatorTheme.border, width: 1),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.memory_rounded,
            color: SimulatorTheme.sage,
            size: 27,
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Process Simulator',
                  style: TextStyle(
                    color: SimulatorTheme.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'CPU scheduling and performance analysis',
                  style: TextStyle(color: SimulatorTheme.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          if (completed) ...[
            const SizedBox(width: 8),
            const Icon(
              Icons.check_rounded,
              color: SimulatorTheme.sage,
              size: 17,
            ),
            const SizedBox(width: 5),
            const Text(
              'Completed',
              style: TextStyle(
                color: SimulatorTheme.sage,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
