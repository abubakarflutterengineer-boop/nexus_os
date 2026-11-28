import 'package:material_ui/material_ui.dart';
import '../../core/theme/settings_theme.dart';

class SettingsFeatureIcon extends StatelessWidget {
  final IconData icon;
  final double size;

  const SettingsFeatureIcon({
    super.key,
    required this.icon,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: SettingsTheme.panelLight,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: SettingsTheme.primary.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: SettingsTheme.primary.withValues(alpha: 0.07),
            blurRadius: 13,
          ),
        ],
      ),
      child: Icon(
        icon,
        color: SettingsTheme.primary,
        size: size * 0.48,
      ),
    );
  }
}
