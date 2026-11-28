import 'package:material_ui/material_ui.dart';
import '../../core/theme/reports_theme.dart';
import '../../core/utils/report_formatters.dart';
import '../../data/models/process_report.dart';
import 'report_process_bar.dart';

class ReportTopProcessPanel extends StatelessWidget {
  final String title;
  final List<ProcessReport> processes;
  final bool isCpu;

  const ReportTopProcessPanel({
    super.key, required this.title, required this.processes, required this.isCpu,
  });

  @override
  Widget build(BuildContext context) {
    final color = isCpu ? ReportsTheme.orange : ReportsTheme.primary;
    final maximum = processes.isEmpty ? 1.0 : processes
        .map((p) => isCpu ? p.cpu : p.memory)
        .reduce(reportMax).clamp(1.0, double.infinity).toDouble();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: ReportsTheme.panel,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: ReportsTheme.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: ReportsTheme.text,
            fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        if (processes.isEmpty)
          const Text('No process data available',
              style: TextStyle(color: ReportsTheme.muted, fontSize: 10))
        else
          for (final process in processes)
            Padding(padding: const EdgeInsets.only(bottom: 13),
              child: ReportProcessBar(process: process, color: color,
                  maximum: maximum, isCpu: isCpu)),
      ]),
    );
  }
}
