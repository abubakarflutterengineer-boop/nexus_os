import 'package:material_ui/material_ui.dart';
import '../../core/theme/reports_theme.dart';

class ReportErrorPanel extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ReportErrorPanel({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: ReportsTheme.red.withValues(alpha: 0.08),
        border: Border.all(color: ReportsTheme.red.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(children: [
        const Icon(Icons.warning_amber_rounded, color: ReportsTheme.red, size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text(message,
            style: const TextStyle(color: ReportsTheme.text, fontSize: 11))),
        IconButton(onPressed: onRetry,
            icon: const Icon(Icons.refresh, color: ReportsTheme.red, size: 17),
            tooltip: 'Retry'),
      ]),
    );
  }
}
