import 'package:material_ui/material_ui.dart';
import '../../core/theme/reports_theme.dart';

class ReportStatusIndicator extends StatelessWidget {
  final String status;
  const ReportStatusIndicator({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final running = status.toLowerCase() == 'running';
    final color = running ? ReportsTheme.primary : ReportsTheme.muted;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(height: 6, width: 6,
        decoration: BoxDecoration(
          color: running ? ReportsTheme.primary : ReportsTheme.orange,
          shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text(status.isEmpty ? 'Unknown' : status,
          style: TextStyle(color: color, fontSize: 9)),
    ]);
  }
}
