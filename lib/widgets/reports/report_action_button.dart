import 'package:material_ui/material_ui.dart';
import '../../core/theme/reports_theme.dart';

class ReportActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool loading;
  final bool filled;

  const ReportActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.loading = false,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? ReportsTheme.primary.withValues(alpha: 0.14) : ReportsTheme.panel,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        onTap: loading ? null : onPressed,
        borderRadius: BorderRadius.circular(7),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: filled ? ReportsTheme.primary.withValues(alpha: 0.4) : ReportsTheme.border,
            ),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (loading)
              const SizedBox(
                height: 13, width: 13,
                child: CircularProgressIndicator(strokeWidth: 1.5, color: ReportsTheme.primary),
              )
            else
              Icon(icon, size: 14, color: filled ? ReportsTheme.primary : ReportsTheme.muted),
            const SizedBox(width: 7),
            Text(label, style: TextStyle(
              color: filled ? ReportsTheme.primary : ReportsTheme.text,
              fontSize: 10, fontWeight: FontWeight.w600,
            )),
          ]),
        ),
      ),
    );
  }
}
