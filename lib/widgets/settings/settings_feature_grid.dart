import 'package:material_ui/material_ui.dart';
import '../../data/models/os_feature.dart';
import 'settings_feature_card.dart';

class SettingsFeatureGrid extends StatelessWidget {
  final int crossAxisCount;
  final double spacing;
  final bool compact;

  const SettingsFeatureGrid({
    super.key,
    this.crossAxisCount = 3,
    this.spacing = 12,
    this.compact = false,
  }) : assert(crossAxisCount > 0);

  @override
  Widget build(BuildContext context) {
    final count = crossAxisCount.clamp(1, OSFeature.defaults.length).toInt();

    return LayoutBuilder(
      builder: (context, constraints) {
        final rowCount = (OSFeature.defaults.length / count).ceil();
        final rowSpacing = spacing * (rowCount - 1);
        final rowHeight = (constraints.maxHeight - rowSpacing) / rowCount;

        if (!rowHeight.isFinite || rowHeight <= 0) {
          return const SizedBox.shrink();
        }

        return Column(
          children: List.generate(rowCount, (rowIndex) {
            final start = rowIndex * count;
            final end = (start + count).clamp(0, OSFeature.defaults.length).toInt();
            final rowFeatures = OSFeature.defaults.sublist(start, end);

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: rowIndex == rowCount - 1 ? 0 : spacing,
                ),
                child: Row(
                  children: [
                    for (int i = 0; i < count; i++) ...[
                      if (i > 0) SizedBox(width: spacing),
                      Expanded(
                        child: i < rowFeatures.length
                            ? SettingsFeatureCard(
                                feature: rowFeatures[i],
                                compact: compact,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
