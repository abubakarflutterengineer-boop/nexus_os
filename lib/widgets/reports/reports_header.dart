import 'package:material_ui/material_ui.dart';
import '../../core/theme/reports_theme.dart';
import 'report_action_button.dart';

class ReportsHeader extends StatelessWidget {
  final bool refreshing;
  final VoidCallback onRefresh;
  final VoidCallback? onExport;

  const ReportsHeader({
    super.key,
    required this.refreshing,
    required this.onRefresh,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 14,
      spacing: 15,
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('System Reports', style: TextStyle(
            color: ReportsTheme.text, fontSize: 21, fontWeight: FontWeight.w700,
          )),
          const SizedBox(height: 5),
          Text('Monitor resource consumption and process activity',
              style: TextStyle(color: ReportsTheme.muted, fontSize: 11)),
        ]),
        Wrap(spacing: 8, runSpacing: 8, children: [
          ReportActionButton(label: 'Refresh', icon: Icons.refresh,
              loading: refreshing, onPressed: onRefresh),
          ReportActionButton(label: 'Export CSV', icon: Icons.file_download_outlined,
              onPressed: onExport, filled: true),
        ]),
      ],
    );
  }
}
