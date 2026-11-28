import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'settings_feature_grid.dart';
import 'settings_footer.dart';
import 'settings_header.dart';
import 'settings_logo.dart';

class SettingsMediumLayout extends StatelessWidget {
  final double width;
  final double height;

  const SettingsMediumLayout({
    super.key,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final logoSize = math.min(180.0, math.min(width * 0.25, height * 0.29));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      child: Column(
        children: [
          const SettingsHeader(),
          const SizedBox(height: 8),
          Expanded(
            flex: 5,
            child: Center(child: SettingsLogo(size: logoSize)),
          ),
          const Expanded(
            flex: 4,
            child: SettingsFeatureGrid(crossAxisCount: 3, spacing: 12),
          ),
          const SizedBox(height: 8),
          const SettingsFooter(),
        ],
      ),
    );
  }
}
