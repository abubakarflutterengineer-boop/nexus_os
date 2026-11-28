import 'package:material_ui/material_ui.dart';
import '../../core/theme/settings_theme.dart';
import '../../data/models/os_feature.dart';
import 'settings_feature_icon.dart';

class SettingsFeatureCard extends StatelessWidget {
  final OSFeature feature;
  final bool compact;

  const SettingsFeatureCard({
    super.key,
    required this.feature,
    this.compact = false,
  });

  String get _shortTitle {
    switch (feature.title) {
      case 'CPU Monitoring':
        return 'CPU';
      case 'Memory Monitoring':
        return 'Memory';
      case 'Process Manager':
        return 'Processes';
      case 'Storage Manager':
        return 'Storage';
      case 'System Analytics':
        return 'Analytics';
      case 'System Dashboard':
        return 'Dashboard';
      default:
        return feature.title;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 4 : 10,
        vertical: compact ? 7 : 12,
      ),
      decoration: BoxDecoration(
        color: SettingsTheme.panel,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: SettingsTheme.border.withValues(alpha: 0.8),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SettingsFeatureIcon(
            icon: feature.icon,
            size: compact ? 33 : 39,
          ),
          SizedBox(height: compact ? 6 : 9),
          Text(
            compact ? _shortTitle : feature.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: SettingsTheme.textPrimary,
              fontSize: compact ? 9 : 11,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: 5),
            Text(
              feature.description,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: SettingsTheme.textSecondary,
                fontSize: 9,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
