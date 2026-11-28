import 'package:material_ui/material_ui.dart';
import '../../core/theme/settings_theme.dart';
import '../../data/models/os_feature.dart';
import 'settings_feature_icon.dart';

class SettingsFeatureColumn extends StatelessWidget {
  final List<OSFeature> features;
  final bool alignRight;

  const SettingsFeatureColumn({
    super.key,
    required this.features,
    required this.alignRight,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: features.map(_buildFeature).toList(),
    );
  }

  Widget _buildFeature(OSFeature feature) {
    return Row(
      mainAxisAlignment:
          alignRight ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        if (!alignRight) ...[
          SettingsFeatureIcon(icon: feature.icon, size: 48),
          const SizedBox(width: 13),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: alignRight
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Text(
                feature.title,
                textAlign: alignRight ? TextAlign.right : TextAlign.left,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: SettingsTheme.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                feature.description,
                textAlign: alignRight ? TextAlign.right : TextAlign.left,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: SettingsTheme.textSecondary,
                  fontSize: 10,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        if (alignRight) ...[
          const SizedBox(width: 13),
          SettingsFeatureIcon(icon: feature.icon, size: 48),
        ],
      ],
    );
  }
}
