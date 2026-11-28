import 'package:flutter/material.dart';

import '../../core/theme/dashboard_theme.dart';

class DashboardTabs extends StatelessWidget {
  final int selectedTab;
  final ValueChanged<int> onChanged;

  const DashboardTabs({
    super.key,
    required this.selectedTab,
    required this.onChanged,
  });

  static const tabs = ['Memory Usage', 'Disk Usage', 'System Performance'];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 22,
      runSpacing: 8,
      children: [
        for (int index = 0; index < tabs.length; index++)
          GestureDetector(
            onTap: () => onChanged(index),
            child: Container(
              padding: const EdgeInsets.only(top: 7, bottom: 10),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: selectedTab == index
                        ? DashboardTheme.purple
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                tabs[index],
                style: TextStyle(
                  color: selectedTab == index
                      ? DashboardTheme.text
                      : DashboardTheme.muted,
                  fontSize: 11,
                  fontWeight: selectedTab == index
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
