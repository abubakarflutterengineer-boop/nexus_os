
import 'package:flutter/material.dart';

import '../core/theme/info_theme.dart';
import '../widgets/info/info_feature_grid.dart';
import '../widgets/info/info_summary.dart';
import '../widgets/info/info_header.dart';

class InfoView extends StatelessWidget {
  const InfoView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: InfoTheme.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            final compact = width < 650 || height < 550;
            final veryCompact = height < 430;

            final horizontalPadding = width < 500 ? 14.0 : 24.0;
            final verticalPadding = veryCompact ? 10.0 : 18.0;

            final showSummary = width >= 720 && height >= 550;

            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InfoHeader(compact: compact),
                  SizedBox(height: veryCompact ? 12 : 22),
                  _SectionHeading(
                    compact: compact,
                    moduleCount: '9 Modules',
                  ),
                  SizedBox(height: veryCompact ? 10 : 16),
                  Expanded(
                    child: InfoFeatureGrid(
                      motion: const AlwaysStoppedAnimation(0),
                      entrance: const AlwaysStoppedAnimation(1),
                    ),
                  ),
                  if (showSummary) ...[
                    const SizedBox(height: 16),
                    const InfoSummary(),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final bool compact;
  final String moduleCount;

  const _SectionHeading({
    required this.compact,
    required this.moduleCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Explore the Application',
            style: InfoTheme.caption(
              size: compact ? 11 : 13,
              color: InfoTheme.white,
              weight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          moduleCount,
          style: InfoTheme.caption(
            size: 10,
            color: InfoTheme.primary,
            weight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
