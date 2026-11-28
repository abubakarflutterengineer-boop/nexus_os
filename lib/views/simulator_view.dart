import 'package:flutter/material.dart';

import '../controllers/simulator_controller.dart';
import '../core/theme/simulator_theme.dart';
import '../widgets/simulator/simulator_algorithm_section.dart';
import '../widgets/simulator/simulator_execution_section.dart';
import '../widgets/simulator/simulator_header.dart';
import '../widgets/simulator/simulator_performance_section.dart';
import '../widgets/simulator/simulator_process_section.dart';
import '../widgets/simulator/simulator_process_section.dart'
    show SimulatorAddProcessDialog;
import '../widgets/simulator/simulator_results_section.dart';

class SimulatorView extends StatefulWidget {
  const SimulatorView({super.key});

  @override
  State<SimulatorView> createState() => _SimulatorViewState();
}

class _SimulatorViewState extends State<SimulatorView> {
  late final SimulatorController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SimulatorController();
    _controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: SimulatorTheme.panelLight,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _runSimulation() {
    final error = _controller.runSimulation();

    if (error != null) {
      _showMessage(error);
      return;
    }

    _showMessage('Simulation completed successfully.');
  }

  Future<void> _addProcess() async {
    await SimulatorAddProcessDialog.show(
      context,
      controller: _controller,
      onMessage: _showMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SimulatorTheme.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            final horizontalPadding = constraints.maxWidth < 600 ? 14.0 : 22.0;

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                20,
                horizontalPadding,
                30,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1500),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SimulatorHeader(completed: _controller.hasResult),
                      const SizedBox(height: 24),
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 11,
                              child: SimulatorPerformanceSection(
                                controller: _controller,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 10,
                              child: SimulatorAlgorithmSection(
                                controller: _controller,
                                onRun: _runSimulation,
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            SimulatorPerformanceSection(
                              controller: _controller,
                            ),
                            const SizedBox(height: 20),
                            SimulatorAlgorithmSection(
                              controller: _controller,
                              onRun: _runSimulation,
                            ),
                          ],
                        ),
                      const SizedBox(height: 24),
                      SimulatorProcessSection(
                        controller: _controller,
                        onAddProcess: _addProcess,
                        onMessage: _showMessage,
                      ),
                      const SizedBox(height: 22),
                      SimulatorExecutionSection(result: _controller.result),
                      const SizedBox(height: 22),
                      SimulatorResultsSection(
                        result: _controller.result,
                        algorithm: _controller.algorithm,
                        processCount: _controller.processes.length,
                        quantum: _controller.quantum,
                      ),
                      const SizedBox(height: 20),
                      const Center(
                        child: Text(
                          'NEXUS OS  •  PROCESS SCHEDULING SIMULATOR',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: SimulatorTheme.muted,
                            fontSize: 9,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
