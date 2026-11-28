import 'package:material_ui/material_ui.dart';
import '../../core/theme/reports_theme.dart';
import '../../data/models/report_summary.dart';

class ReportSummaryCard extends StatelessWidget {
  final ReportSummary item;
  const ReportSummaryCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ReportsTheme.panel,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: ReportsTheme.border),
      ),
      child: Row(children: [
        Container(
          height: 39, width: 39,
          decoration: BoxDecoration(
            color: item.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(item.icon, color: item.color, size: 19),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(color: ReportsTheme.muted, fontSize: 10)),
            const SizedBox(height: 7),
            Text(item.value, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: ReportsTheme.text, fontSize: 19,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(item.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(color: ReportsTheme.muted, fontSize: 9)),
          ],
        )),
      ]),
    );
  }
}
