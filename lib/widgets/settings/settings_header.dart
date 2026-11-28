import 'package:material_ui/material_ui.dart';
import '../../core/theme/settings_theme.dart';

class SettingsHeader extends StatelessWidget {
  final bool compact;

  const SettingsHeader({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'NEXUS OS',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: SettingsTheme.textPrimary,
            fontSize: compact ? 19 : 24,
            fontWeight: FontWeight.w900,
            letterSpacing: compact ? 4 : 6,
          ),
        ),
        SizedBox(height: compact ? 5 : 8),
        Text(
          'YOUR SYSTEM. YOUR CONTROL.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: SettingsTheme.secondary.withValues(alpha: 0.85),
            fontSize: compact ? 8 : 10,
            fontWeight: FontWeight.w700,
            letterSpacing: compact ? 1.8 : 2.8,
          ),
        ),
      ],
    );
  }
}
