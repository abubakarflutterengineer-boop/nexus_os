import 'package:flutter/material.dart';
import 'package:nexus_os/core/theme/dashboard_theme.dart';

import '../../data/models/dashboard/dashboard_formatters.dart';

class DashboardHeader extends StatelessWidget {
  final int selectedRange;
  final DateTime? lastUpdated;
  final bool loading;
  final ValueChanged<int> onRangeChanged;
  final VoidCallback onRefresh;

  const DashboardHeader({
    super.key,
    required this.selectedRange,
    required this.lastUpdated,
    required this.loading,
    required this.onRangeChanged,
    required this.onRefresh,
  });

  static const List<String> _ranges = ['30S', '1M', '5M', '15M'];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 650;

        return Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 14,
          runSpacing: 10,
          children: [
            SizedBox(
              width: compact ? constraints.maxWidth : 260,
              child: Wrap(
                spacing: 9,
                runSpacing: 5,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'System Dashboard',
                    style: TextStyle(
                      color: DashboardTheme.text,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Icon(
                    Icons.circle,
                    size: 7,
                    color: loading
                        ? DashboardTheme.orange
                        : DashboardTheme.green,
                  ),
                  Text(
                    loading ? 'Connecting' : 'Live',
                    style: const TextStyle(
                      color: DashboardTheme.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                  Text(
                    DashboardFormatters.clock(lastUpdated),
                    style: const TextStyle(
                      color: DashboardTheme.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (int i = 0; i < _ranges.length; i++) _rangeButton(i),
                IconButton(
                  onPressed: onRefresh,
                  tooltip: 'Refresh dashboard',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: DashboardTheme.text,
                    size: 20,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _rangeButton(int index) {
    final selected = selectedRange == index;

    return Material(
      color: selected
          ? DashboardTheme.cyan.withValues(alpha: 0.12)
          : DashboardTheme.panel,
      borderRadius: BorderRadius.circular(5),
      child: InkWell(
        onTap: () => onRangeChanged(index),
        borderRadius: BorderRadius.circular(5),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: selected
                  ? DashboardTheme.cyan.withValues(alpha: 0.55)
                  : DashboardTheme.border,
            ),
          ),
          child: Text(
            _ranges[index],
            style: TextStyle(
              color: selected
                  ? DashboardTheme.cyan
                  : DashboardTheme.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
