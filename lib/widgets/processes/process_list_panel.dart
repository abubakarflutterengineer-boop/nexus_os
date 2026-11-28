import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/process_theme.dart';
import '../../modules/processes/controllers/process_controller.dart';
import 'process_empty_state.dart';
import 'process_footer.dart';
import 'process_row.dart';
import 'processes_table_header.dart';
import 'processes_toolbar.dart';

class ProcessListPanel extends StatelessWidget {
  final ProcessController controller;
  final TextEditingController searchController;
  final ScrollController scrollController;
  final VoidCallback onSearchChanged;

  const ProcessListPanel({
    super.key,
    required this.controller,
    required this.searchController,
    required this.scrollController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: ProcessesTheme.panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProcessToolbar(
            controller: controller,
            searchController: searchController,
            onSearchChanged: onSearchChanged,
          ),
          const Divider(height: 1, color: ProcessesTheme.border),
          const ProcessTableHeader(),
          const Divider(height: 1, color: ProcessesTheme.border),
          Expanded(
            child: Obx(() {
              final entries = controller.filteredProcesses;

              if (controller.isLoading.value && entries.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: ProcessesTheme.accent,
                    strokeWidth: 2,
                  ),
                );
              }

              if (entries.isEmpty) {
                return const ProcessEmptyState();
              }

              return Scrollbar(
                controller: scrollController,
                thumbVisibility: true,
                trackVisibility: true,
                interactive: true,
                thickness: 5,
                radius: const Radius.circular(8),
                child: ListView.builder(
                  controller: scrollController,
                  primary: false,
                  padding: EdgeInsets.zero,
                  itemCount: entries.length,
                  itemExtent: 58,
                  physics: const ClampingScrollPhysics(),
                  itemBuilder: (context, index) {
                    return ProcessRow(
                      process: entries[index],
                      controller: controller,
                    );
                  },
                ),
              );
            }),
          ),
          ProcessFooter(controller: controller),
        ],
      ),
    );
  }
}
