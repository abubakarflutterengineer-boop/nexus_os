import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'settings_feature_grid.dart';
import 'settings_footer.dart';
import 'settings_header.dart';
import 'settings_logo.dart';

class SettingsCompactLayout extends StatelessWidget {
  final double width;
  final double height;

  const SettingsCompactLayout({
    super.key,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final rawSize = math.min(155.0, math.min(width * 0.37, height * 0.24));
    final logoSize = rawSize.clamp(95.0, 155.0).toDouble();

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: width < 360 ? 10 : 17,
        vertical: 10,
      ),
      child: Column(
        children: [
          const SettingsHeader(compact: true),
          Expanded(
            flex: 5,
            child: Center(child: SettingsLogo(size: logoSize)),
          ),
          const Expanded(
            flex: 5,
            child: SettingsFeatureGrid(
              crossAxisCount: 3,
              spacing: 8,
              compact: true,
            ),
          ),
          const SizedBox(height: 5),
          const SettingsFooter(compact: true),
        ],
      ),
    );
  }
}
