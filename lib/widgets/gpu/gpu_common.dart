import 'package:flutter/material.dart';

import '../../core/theme/gpu_theme.dart';

class GpuPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const GpuPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: GpuTheme.panelDecoration(),
      child: child,
    );
  }
}

class GpuSectionHeading extends StatelessWidget {
  final String title;
  final String? subtitle;

  const GpuSectionHeading({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GpuTheme.headingStyle),
          if (subtitle != null) ...[
            const SizedBox(height: 5),
            Text(subtitle!, style: GpuTheme.subtitleStyle),
          ],
        ],
      ),
    );
  }
}

class GpuProgressBar extends StatelessWidget {
  final double value;
  final Color color;

  const GpuProgressBar({super.key, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final available = value >= 0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: LinearProgressIndicator(
        value: available ? value.clamp(0.0, 100.0) / 100 : 0,
        minHeight: 7,
        backgroundColor: GpuTheme.progressBackground,
        valueColor: AlwaysStoppedAnimation<Color>(
          available ? color : GpuTheme.muted,
        ),
      ),
    );
  }
}
