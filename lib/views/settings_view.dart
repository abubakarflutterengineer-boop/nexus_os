import 'package:material_ui/material_ui.dart';

import '../core/theme/settings_theme.dart';
import '../widgets/settings/settings_compact_layout.dart';
import '../widgets/settings/settings_desktop_layout.dart';
import '../widgets/settings/settings_medium_layout.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SettingsTheme.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            if (width >= 1000 && height >= 480) {
              return SettingsDesktopLayout(width: width, height: height);
            }
            if (width >= 620 && height >= 430) {
              return SettingsMediumLayout(width: width, height: height);
            }
            return SettingsCompactLayout(width: width, height: height);
          },
        ),
      ),
    );
  }
}
