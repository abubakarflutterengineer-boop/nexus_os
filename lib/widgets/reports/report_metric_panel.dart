import 'package:material_ui/material_ui.dart';
import '../../core/theme/reports_theme.dart';
import 'report_line_painter.dart';

class ReportMetricPanel extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final List<double> history;
  final double maximum;

  const ReportMetricPanel({
    super.key, required this.title, required this.value,
    required this.subtitle, required this.color,
    required this.history, required this.maximum,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ReportsTheme.panel, borderRadius: BorderRadius.circular(9),
        border: Border.all(color: ReportsTheme.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(title, style: const TextStyle(
            color: ReportsTheme.text, fontSize: 12, fontWeight: FontWeight.w600,
          ))),
          const Icon(Icons.circle, size: 7, color: ReportsTheme.primary),
          const SizedBox(width: 5),
          Text('LIVE', style: TextStyle(color: ReportsTheme.muted, fontSize: 8)),
        ]),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(color: ReportsTheme.text,
            fontSize: 20, fontWeight: FontWeight.bold)),
        Text(subtitle, style: TextStyle(color: ReportsTheme.muted, fontSize: 9)),
        const SizedBox(height: 10),
        Expanded(child: CustomPaint(
          painter: ReportLinePainter(values: history, color: color, maximum: maximum),
          child: const SizedBox.expand(),
        )),
      ]),
    );
  }
}
