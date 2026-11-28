import 'package:flutter/material.dart';
import 'package:nexus_os/core/theme/dashboard_theme.dart';
import 'package:nexus_os/data/models/dashboard/metric_data.dart';

import '../../painters/dashboard_painters.dart';

class DashboardCommon {
  static Widget panel({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(15),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: DashboardTheme.panel,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: DashboardTheme.border),
      ),
      child: child,
    );
  }

  static Widget circle(
    double value,
    Color color,
    String centerText, {
    double size = 66,
  }) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: DashboardCirclePainter(
              progress: value.clamp(0, 100).toDouble(),
              color: color,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(5),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                centerText,
                style: TextStyle(
                  color: DashboardTheme.text,
                  fontSize: size * 0.19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget empty(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: DashboardTheme.muted, size: 23),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: DashboardTheme.muted, fontSize: 10),
          ),
        ],
      ),
    );
  }

  static Widget sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: DashboardTheme.text,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(color: DashboardTheme.muted, fontSize: 10),
        ),
      ],
    );
  }

  static Widget metricGrid(List<MetricData> metrics, double width) {
    final columns = width < 520 ? 1 : 2;
    final cardWidth = (width - (columns - 1) * 12) / columns;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final item in metrics)
          SizedBox(
            width: cardWidth,
            height: 116,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: DashboardTheme.panel,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: DashboardTheme.border),
              ),
              child: Row(
                children: [
                  circle(
                    item.progress,
                    item.color,
                    item.indicatorText ??
                        '${item.progress.toStringAsFixed(0)}%',
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: DashboardTheme.muted,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: item.color,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: DashboardTheme.muted,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
