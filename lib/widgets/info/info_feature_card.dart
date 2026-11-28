import 'package:flutter/material.dart';

import '../../core/theme/info_theme.dart';
import '../../data/models/info_feature.dart';

class InfoFeatureCard extends StatelessWidget {
  final InfoFeature feature;
  final Animation<double> motion;
  final Animation<double> entrance;

  const InfoFeatureCard({
    super.key,
    required this.feature,
    required this.motion,
    required this.entrance,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: InfoTheme.panel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: InfoTheme.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(feature.icon, size: 25, color: feature.accent),
              const Spacer(),
              Text(
                feature.number,
                style: InfoTheme.caption(
                  size: 11,
                  color: feature.accent,
                  weight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            feature.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: InfoTheme.heading(
              size: 14,
              color: InfoTheme.white,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            feature.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: InfoTheme.heading(
              size: 11,
              color: InfoTheme.muted,
              weight: FontWeight.w400,
            ).copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }
}
