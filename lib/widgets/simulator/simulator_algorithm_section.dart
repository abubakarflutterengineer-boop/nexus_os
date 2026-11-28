import 'package:flutter/material.dart';

import '../../controllers/simulator_controller.dart';
import '../../core/theme/simulator_theme.dart';
import '../../data/models/simulator/algorithm_model.dart';
import 'simulator_common.dart';

class SimulatorAlgorithmSection extends StatelessWidget {
  final SimulatorController controller;
  final VoidCallback onRun;

  const SimulatorAlgorithmSection({
    super.key,
    required this.controller,
    required this.onRun,
  });

  @override
  Widget build(BuildContext context) {
    return SimulatorSection(
      title: 'Scheduling Algorithms',
      subtitle: 'Choose how the CPU schedules processes',
      icon: Icons.account_tree_outlined,
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth < 430 ? 1 : 2;

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.algorithms.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 94,
                ),
                itemBuilder: (context, index) {
                  final algorithm = controller.algorithms[index];

                  return _AlgorithmCard(
                    algorithm: algorithm,
                    selected: controller.algorithm == algorithm.name,
                    onTap: () {
                      controller.selectAlgorithm(algorithm.name);
                    },
                  );
                },
              );
            },
          ),
          if (controller.algorithm == 'Round Robin') ...[
            const SizedBox(height: 13),
            _QuantumControl(controller: controller),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton.icon(
              onPressed: onRun,
              style: FilledButton.styleFrom(
                backgroundColor: SimulatorTheme.sage,
                foregroundColor: SimulatorTheme.background,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 19),
              label: const Text(
                'Run simulation',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlgorithmCard extends StatelessWidget {
  final AlgorithmModel algorithm;
  final bool selected;
  final VoidCallback onTap;

  const _AlgorithmCard({
    required this.algorithm,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? SimulatorTheme.sage : SimulatorTheme.muted;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? SimulatorTheme.sage.withValues(alpha: 0.07)
                : SimulatorTheme.panelLight,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? SimulatorTheme.sage.withValues(alpha: 0.65)
                  : SimulatorTheme.border,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(algorithm.icon, color: foreground, size: 21),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      algorithm.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected
                            ? SimulatorTheme.sage
                            : SimulatorTheme.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      algorithm.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: SimulatorTheme.muted,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (selected)
                const Icon(
                  Icons.check_rounded,
                  color: SimulatorTheme.sage,
                  size: 17,
                )
              else
                const SizedBox(width: 17),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuantumControl extends StatelessWidget {
  final SimulatorController controller;

  const _QuantumControl({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: SimulatorTheme.panelLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: SimulatorTheme.border, width: 1),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Time quantum',
                  style: TextStyle(
                    color: SimulatorTheme.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'CPU time per turn',
                  style: TextStyle(color: SimulatorTheme.muted, fontSize: 9),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: controller.quantum > 1
                ? controller.decreaseQuantum
                : null,
            icon: const Icon(Icons.remove_rounded),
            color: SimulatorTheme.sage,
            disabledColor: SimulatorTheme.muted,
            iconSize: 19,
            visualDensity: VisualDensity.compact,
            tooltip: 'Decrease quantum',
          ),
          SizedBox(
            width: 25,
            child: Text(
              '${controller.quantum}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: SimulatorTheme.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: controller.quantum < 20
                ? controller.increaseQuantum
                : null,
            icon: const Icon(Icons.add_rounded),
            color: SimulatorTheme.sage,
            disabledColor: SimulatorTheme.muted,
            iconSize: 19,
            visualDensity: VisualDensity.compact,
            tooltip: 'Increase quantum',
          ),
        ],
      ),
    );
  }
}
