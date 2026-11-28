import 'package:material_ui/material_ui.dart';
import '../../core/theme/reports_theme.dart';
import '../../data/models/process_report.dart';
import 'report_process_filters.dart';
import 'report_process_table.dart';

class ReportProcessSection extends StatelessWidget {
  final List<ProcessReport> processes;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final String filter;
  final String sort;
  final ValueChanged<String> onFilter;
  final ValueChanged<String> onSort;

  const ReportProcessSection({
    super.key, required this.processes, required this.searchController,
    required this.onSearch, required this.filter, required this.sort,
    required this.onFilter, required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: ReportsTheme.panel,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: ReportsTheme.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.all(15), child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 12, spacing: 12,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Process Report', style: TextStyle(
                color: ReportsTheme.text, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text('${processes.length} processes displayed',
                  style: TextStyle(color: ReportsTheme.muted, fontSize: 9)),
            ]),
            ReportProcessFilters(searchController: searchController,
              onSearch: onSearch, filter: filter, sort: sort,
              onFilter: onFilter, onSort: onSort),
          ],
        )),
        const Divider(height: 1, color: ReportsTheme.border),
        ReportProcessTable(processes: processes),
        const Divider(height: 1, color: ReportsTheme.border),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          child: Row(children: [
            Expanded(child: Text('Automatically updated every 3 seconds',
                style: TextStyle(color: ReportsTheme.muted, fontSize: 9))),
            Text('Showing ${processes.length} results',
                style: TextStyle(color: ReportsTheme.muted, fontSize: 9)),
          ])),
      ]),
    );
  }
}
