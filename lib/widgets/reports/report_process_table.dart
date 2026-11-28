import 'package:material_ui/material_ui.dart';
import '../../core/theme/reports_theme.dart';
import '../../core/utils/report_formatters.dart';
import '../../data/models/process_report.dart';
import 'report_status_indicator.dart';

class ReportProcessTable extends StatelessWidget {
  final List<ProcessReport> processes;
  const ReportProcessTable({super.key, required this.processes});

  @override
  Widget build(BuildContext context) {
    if (processes.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(25),
        child: Center(child: Text('No matching processes found',
            style: TextStyle(color: ReportsTheme.muted, fontSize: 10))),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowHeight: 42, dataRowMinHeight: 45, dataRowMaxHeight: 52,
        horizontalMargin: 15, columnSpacing: 30,
        headingTextStyle: const TextStyle(color: ReportsTheme.muted,
            fontSize: 10, fontWeight: FontWeight.w600),
        dataTextStyle: const TextStyle(color: ReportsTheme.text, fontSize: 10),
        columns: const [
          DataColumn(label: Text('PROCESS NAME')),
          DataColumn(label: Text('PID')),
          DataColumn(label: Text('TYPE')),
          DataColumn(label: Text('CPU'), numeric: true),
          DataColumn(label: Text('MEMORY'), numeric: true),
          DataColumn(label: Text('STATUS')),
        ],
        rows: processes.map((p) => DataRow(cells: [
          DataCell(SizedBox(width: 150, child: Text(p.name,
              maxLines: 1, overflow: TextOverflow.ellipsis))),
          DataCell(Text('${p.pid}')),
          DataCell(Text(p.type.isEmpty ? 'Process' : p.type)),
          DataCell(Text('${p.cpu.toStringAsFixed(1)}%',
              style: TextStyle(color: p.cpu >= 10 ? ReportsTheme.orange : ReportsTheme.text))),
          DataCell(Text(formatReportMemory(p.memory))),
          DataCell(ReportStatusIndicator(status: p.status)),
        ])).toList(),
      ),
    );
  }
}
