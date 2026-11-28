import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/process_theme.dart';
import '../../modules/processes/controllers/process_controller.dart';

class ProcessToolbar extends StatelessWidget {
  final ProcessController controller;
  final TextEditingController searchController;
  final VoidCallback onSearchChanged;

  const ProcessToolbar({
    super.key,
    required this.controller,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Running Processes',
                  style: TextStyle(
                    color: ProcessesTheme.textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Obx(
                () => Text(
                  '${controller.filteredProcesses.length} listed',
                  style: const TextStyle(
                    color: ProcessesTheme.muted,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 16,
            runSpacing: 9,
            children: [
              _FilterButton(controller: controller, label: 'All'),
              _FilterButton(controller: controller, label: 'App'),
              _FilterButton(controller: controller, label: 'Background'),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 390) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSearchField(),
                    const SizedBox(height: 9),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _buildSortDropdown(),
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: _buildSearchField()),
                  const SizedBox(width: 12),
                  _buildSortDropdown(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return SizedBox(
      height: 38,
      child: TextField(
        controller: searchController,
        onChanged: (value) {
          controller.updateSearch(value);
          onSearchChanged();
        },
        style: const TextStyle(color: ProcessesTheme.textColor, fontSize: 12),
        decoration: InputDecoration(
          hintText: 'Search process or PID',
          hintStyle: const TextStyle(
            color: ProcessesTheme.subtle,
            fontSize: 11,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: ProcessesTheme.muted,
            size: 18,
          ),
          suffixIcon: searchController.text.isNotEmpty
              ? IconButton(
                  tooltip: 'Clear search',
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    searchController.clear();
                    controller.updateSearch('');
                    onSearchChanged();
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    color: ProcessesTheme.muted,
                    size: 16,
                  ),
                )
              : null,
          filled: true,
          fillColor: ProcessesTheme.background,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 9,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: ProcessesTheme.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: ProcessesTheme.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: ProcessesTheme.accentDim),
          ),
        ),
      ),
    );
  }

  Widget _buildSortDropdown() {
    return Obx(() {
      final currentSort =
          ProcessesTheme.sortOptions.contains(controller.sortBy.value)
          ? controller.sortBy.value
          : 'Memory';

      return DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentSort,
          dropdownColor: ProcessesTheme.elevated,
          borderRadius: BorderRadius.circular(6),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: ProcessesTheme.muted,
            size: 18,
          ),
          style: const TextStyle(color: ProcessesTheme.textColor, fontSize: 11),
          items: ProcessesTheme.sortOptions.map((option) {
            return DropdownMenuItem<String>(
              value: option,
              child: Text('Sort: $option'),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              controller.updateSort(value);
            }
          },
        ),
      );
    });
  }
}

class _FilterButton extends StatelessWidget {
  final ProcessController controller;
  final String label;

  const _FilterButton({required this.controller, required this.label});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selected = controller.selectedFilter.value == label;

      return InkWell(
        onTap: () => controller.updateFilter(label),
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? ProcessesTheme.accent
                      : ProcessesTheme.muted,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                height: 2,
                width: selected ? 20 : 0,
                color: ProcessesTheme.accent,
              ),
            ],
          ),
        ),
      );
    });
  }
}
