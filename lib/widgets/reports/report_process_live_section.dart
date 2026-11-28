import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nexus_os/widgets/reports/reports_view_style.dart';

import 'report_process_card.dart';

class ReportLiveProcessSection extends StatelessWidget {
  final List processes;
  final int totalProcesses;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;

  const ReportLiveProcessSection({
    super.key,
    required this.processes,
    required this.totalProcesses,
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: ReportViewStyles.panelDecoration(radius: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: 18),
          _buildSearchField(),
          const SizedBox(height: 16),
          if (processes.isEmpty)
            _buildEmptyProcesses()
          else
            ListView.separated(
              itemCount: processes.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              separatorBuilder: (_, __) => const SizedBox(height: 9),
              itemBuilder: (context, index) {
                return ReportProcessCard(process: processes[index]);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 440;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Live Running Processes',
                        style: TextStyle(
                          color: ReportViewStyles.text,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '$totalProcesses processes detected',
                        style: const TextStyle(
                          color: ReportViewStyles.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'LIVE',
                  style: TextStyle(
                    color: ReportViewStyles.green,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: compact ? double.infinity : null,
              child: OutlinedButton.icon(
                onPressed: processes.isEmpty ? null : () => _exportCsv(context),
                icon: const Icon(Icons.download_rounded, size: 17),
                label: const Text('Export CSV'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: ReportViewStyles.green,
                  disabledForegroundColor: ReportViewStyles.muted,
                  side: BorderSide(
                    color: processes.isEmpty
                        ? ReportViewStyles.border
                        : ReportViewStyles.green.withValues(alpha: 0.5),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _exportCsv(BuildContext context) async {
    if (processes.isEmpty) return;

    try {
      final rows = <List<String>>[
        [
          'Process Name',
          'Process ID',
          'Type',
          'CPU Usage (%)',
          'Memory (MB)',
          'Status',
        ],
      ];

      for (final process in processes) {
        rows.add([
          process.name.toString(),
          process.pid.toString(),
          process.type.toString(),
          process.cpu.toString(),
          process.memory.toString(),
          process.status.toString(),
        ]);
      }

      final csv = rows.map((row) => row.map(_csvValue).join(',')).join('\r\n');

      await Clipboard.setData(ClipboardData(text: csv));

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${processes.length} process records copied as CSV.',
            style: const TextStyle(fontSize: 13),
          ),
          backgroundColor: ReportViewStyles.processBackground,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to export process data.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _csvValue(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  Widget _buildSearchField() {
    return TextField(
      controller: searchController,
      onChanged: onSearchChanged,
      style: const TextStyle(color: ReportViewStyles.text, fontSize: 13),
      decoration: InputDecoration(
        hintText: 'Search process name or PID...',
        hintStyle: const TextStyle(color: ReportViewStyles.muted, fontSize: 12),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: ReportViewStyles.muted,
          size: 20,
        ),
        suffixIcon: searchController.text.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                onPressed: onClearSearch,
                icon: const Icon(
                  Icons.close_rounded,
                  color: ReportViewStyles.muted,
                  size: 18,
                ),
              )
            : null,
        filled: true,
        fillColor: ReportViewStyles.processBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: ReportViewStyles.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: ReportViewStyles.green, width: 1),
        ),
      ),
    );
  }

  Widget _buildEmptyProcesses() {
    final isSearching = searchController.text.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 16),
      decoration: ReportViewStyles.processDecoration(),
      child: Column(
        children: [
          Icon(
            isSearching ? Icons.search_off_rounded : Icons.memory_outlined,
            color: ReportViewStyles.muted,
            size: 30,
          ),
          const SizedBox(height: 12),
          Text(
            isSearching ? 'No matching processes' : 'No processes available',
            style: const TextStyle(
              color: ReportViewStyles.text,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isSearching
                ? 'Try another process name or PID.'
                : 'Process information will appear here.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: ReportViewStyles.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
