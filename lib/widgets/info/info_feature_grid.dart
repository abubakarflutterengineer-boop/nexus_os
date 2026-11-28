import 'package:flutter/material.dart';

import '../../data/models/info_feature.dart';
import 'info_feature_card.dart';

class InfoFeatureGrid extends StatelessWidget {
  final Animation<double> motion;
  final Animation<double> entrance;

  const InfoFeatureGrid({
    super.key,
    required this.motion,
    required this.entrance,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        final columns = width < 520 ? 2 : 3;
        final rows = (infoFeatures.length / columns).ceil();

        const horizontalGap = 12.0;
        const verticalGap = 12.0;

        final cardWidth = (width - horizontalGap * (columns - 1)) / columns;

        final cardHeight = (height - verticalGap * (rows - 1)) / rows;

        final aspectRatio = cardWidth / cardHeight;

        return GridView.builder(
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: infoFeatures.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: horizontalGap,
            mainAxisSpacing: verticalGap,
            childAspectRatio: aspectRatio,
          ),
          itemBuilder: (context, index) {
            return InfoFeatureCard(
              feature: infoFeatures[index],
              motion: motion,
              entrance: entrance,
            );
          },
        );
      },
    );
  }
}
