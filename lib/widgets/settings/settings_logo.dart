import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../core/theme/settings_theme.dart';

class SettingsLogo extends StatelessWidget {
  final double size;

  const SettingsLogo({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    final safeSize = math.max(1.0, size).toDouble();

    return SizedBox(
      width: safeSize * 1.55,
      height: safeSize * 1.55,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: safeSize * 1.55,
            height: safeSize * 1.55,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  SettingsTheme.primary.withValues(alpha: 0.19),
                  SettingsTheme.primary.withValues(alpha: 0.07),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Container(
            width: safeSize * 1.29,
            height: safeSize * 1.29,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: SettingsTheme.primary.withValues(alpha: 0.18),
                width: 1.5,
              ),
            ),
          ),
          Container(
            width: safeSize * 1.12,
            height: safeSize * 1.12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: SettingsTheme.secondary.withValues(alpha: 0.09),
              ),
            ),
          ),
          Container(
            width: safeSize,
            height: safeSize,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(safeSize * 0.25),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF58F4DF),
                  Color(0xFF19B9A9),
                  Color(0xFF087078),
                  Color(0xFF06464F),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.23),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: SettingsTheme.primary.withValues(alpha: 0.25),
                  blurRadius: safeSize * 0.45,
                  spreadRadius: safeSize * 0.04,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.desktop_windows_rounded,
                size: safeSize * 0.57,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
