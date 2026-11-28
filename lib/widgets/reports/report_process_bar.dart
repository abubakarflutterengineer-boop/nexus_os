import 'package:material_ui/material_ui.dart';
import '../../core/theme/reports_theme.dart';
import '../../core/utils/report_formatters.dart';
import '../../data/models/process_report.dart';

class ReportProcessBar extends StatelessWidget {
  final ProcessReport process;
  final Color color;
  final double maximum;
  final bool isCpu;

  const ReportProcessBar({
    super.key, required this.process, required this.color,
    required this.maximum, required this.isCpu,
  });

  @override
  Widget build(BuildContext context) {
    final value = isCpu ? process.cpu : process.memory;
    final percentage = (value / maximum).clamp(0.0, 1.0);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(process.name, maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: ReportsTheme.text, fontSize: 10))),
        const SizedBox(width: 8),
        Text(isCpu ? '${value.toStringAsFixed(1)}%' : formatReportMemory(value),
            style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(borderRadius: BorderRadius.circular(5),
        child: LinearProgressIndicator(value: percentage, minHeight: 5,
          backgroundColor: ReportsTheme.border,
          valueColor: AlwaysStoppedAnimation<Color>(color))),
    ]);
  }
}
