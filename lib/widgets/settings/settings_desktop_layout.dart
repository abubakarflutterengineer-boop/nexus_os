import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../data/models/os_feature.dart';
import 'settings_feature_column.dart';
import 'settings_footer.dart';
import 'settings_header.dart';
import 'settings_logo.dart';

class SettingsDesktopLayout extends StatelessWidget {
  final double width;
  final double height;

  const SettingsDesktopLayout({
    super.key,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final logoSize = math.min(275.0, math.min(width * 0.25, height * 0.43));

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: math.min(width * 0.045, 65),
        vertical: 20,
      ),
      child: Column(
        children: [
          const SettingsHeader(),
          const SizedBox(height: 24),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: SettingsFeatureColumn(
                    features: OSFeature.defaults.sublist(0, 3),
                    alignRight: true,
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Center(child: SettingsLogo(size: logoSize)),
                ),
                Expanded(
                  flex: 3,
                  child: SettingsFeatureColumn(
                    features: OSFeature.defaults.sublist(3, 6),
                    alignRight: false,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const SettingsFooter(),
        ],
      ),
    );
  }
}
