import 'package:flutter/material.dart';

import '../../core/theme/dashboard_theme.dart';
import '../../data/models/dashboard/overview_data.dart';
import '../../painters/dashboard_painters.dart';

class OverviewSection extends StatelessWidget {
  final List<OverviewData> items;
  final int selectedRange;
  final double width;
  final List<List<double>> histories;
  final List<double> maxValues;

  const OverviewSection({
    super.key,
    required this.items,
    required this.selectedRange,
    required this.width,
    this.histories = const [],
    this.maxValues = const [],
  });

  static const List<String> _ranges = ['30S', '1M', '5M', '15M'];

  @override
  Widget build(BuildContext context) {
    final availableWidth = width.isFinite && width > 0
        ? width
        : MediaQuery.sizeOf(context).width;

    final columns = availableWidth < 520 ? 1 : 2;
    final spacing = 10.0;
    final cardWidth = columns == 1
        ? availableWidth
        : (availableWidth - spacing) / columns;

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: [
        for (int i = 0; i < items.length; i++)
          SizedBox(
            width: cardWidth,
            height: 128,
            child: _OverviewCard(
              item: items[i],
              history: i < histories.length ? histories[i] : const [],
              maxValue: i < maxValues.length ? maxValues[i] : 100,
              range: _ranges[selectedRange.clamp(0, _ranges.length - 1)],
            ),
          ),
      ],
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final OverviewData item;
  final List<double> history;
  final double maxValue;
  final String range;

  const _OverviewCard({
    required this.item,
    required this.history,
    required this.maxValue,
    required this.range,
  });

  @override
  Widget build(BuildContext context) {
    final safeMaxValue = maxValue.isFinite && maxValue > 0 ? maxValue : 100.0;

    final validHistory = history
        .where((value) => value.isFinite && value >= 0)
        .toList(growable: false);

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: DashboardTheme.panel,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: DashboardTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(item.icon, color: item.color, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: DashboardTheme.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                range,
                style: const TextStyle(
                  color: DashboardTheme.textSecondary,
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: item.color,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.subtitle,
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
              const SizedBox(width: 10),
              Expanded(
                flex: 4,
                child: SizedBox(
                  height: 48,
                  child: CustomPaint(
                    painter: validHistory.length < 2
                        ? DashboardPlaceholderPainter(item.color)
                        : DashboardLinePainter(
                            values: validHistory,
                            color: item.color,
                            maxValue: safeMaxValue,
                            showGrid: false,
                            strokeWidth: 1.7,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
