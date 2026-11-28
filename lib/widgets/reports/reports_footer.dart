import 'package:material_ui/material_ui.dart';
import '../../core/theme/reports_theme.dart';
import '../../core/utils/report_formatters.dart';

class ReportsFooter extends StatelessWidget {
  final DateTime? lastUpdated;
  const ReportsFooter({super.key, required this.lastUpdated});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      const Icon(Icons.circle, size: 7, color: ReportsTheme.primary),
      const SizedBox(width: 7),
      Text('Monitoring active',
          style: TextStyle(color: ReportsTheme.muted, fontSize: 9)),
      const Spacer(),
      Text('Last updated: ${formatReportTime(lastUpdated)}',
          style: TextStyle(color: ReportsTheme.muted, fontSize: 9)),
    ]);
  }
}
