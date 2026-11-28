import 'package:material_ui/material_ui.dart';
import '../../core/theme/settings_theme.dart';

class SettingsFooter extends StatelessWidget {
  final bool compact;

  const SettingsFooter({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 5 : 6,
          height: compact ? 5 : 6,
          decoration: const BoxDecoration(
            color: SettingsTheme.primary,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: compact ? 7 : 10),
        Flexible(
          child: Text(
            'POWERFUL SYSTEM MONITORING',
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: SettingsTheme.textSecondary.withValues(alpha: 0.8),
              fontSize: compact ? 8 : 9,
              fontWeight: FontWeight.w700,
              letterSpacing: compact ? 1.2 : 2,
            ),
          ),
        ),
      ],
    );
  }
}
