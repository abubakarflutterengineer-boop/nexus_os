import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/theme/process_theme.dart';
import '../modules/processes/controllers/process_controller.dart';
import '../widgets/processes/process_detail_panel.dart';
import '../widgets/processes/process_list_panel.dart';
import '../widgets/processes/processes_headher.dart';
import '../widgets/processes/processes_summary.dart';

class ProcessesView extends StatefulWidget {
  const ProcessesView({super.key});

  @override
  State<ProcessesView> createState() => _ProcessesViewState();
}

class _ProcessesViewState extends State<ProcessesView> {
  late final ProcessController controller;

  final TextEditingController searchController = TextEditingController();
  final ScrollController processScrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    controller = Get.isRegistered<ProcessController>()
        ? Get.find<ProcessController>()
        : Get.put(ProcessController());
  }

  @override
  void dispose() {
    searchController.dispose();
    processScrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProcessesTheme.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 650;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 14 : 24,
                compact ? 14 : 20,
                compact ? 14 : 24,
                compact ? 14 : 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProcessesHeader(controller: controller, compact: compact),
                  SizedBox(height: compact ? 15 : 20),
                  ProcessesSummary(controller: controller),
                  const SizedBox(height: 17),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, panelConstraints) {
                        if (panelConstraints.maxWidth >= 1050) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 7, child: _buildProcessPanel()),
                              const SizedBox(width: 16),
                              Expanded(flex: 3, child: _buildDetailsPanel()),
                            ],
                          );
                        }

                        return Column(
                          children: [
                            Expanded(child: _buildProcessPanel()),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: panelConstraints.maxHeight < 570
                                  ? 175
                                  : 205,
                              child: _buildDetailsPanel(),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProcessPanel() {
    return ProcessListPanel(
      controller: controller,
      searchController: searchController,
      scrollController: processScrollController,
      onSearchChanged: _onSearchChanged,
    );
  }

  Widget _buildDetailsPanel() {
    return ProcessDetailsPanel(controller: controller);
  }
}
