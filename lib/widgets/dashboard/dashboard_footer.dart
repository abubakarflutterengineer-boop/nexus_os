import 'package:flutter/material.dart';

import '../../core/theme/dashboard_theme.dart';

class DashboardFooter extends StatelessWidget {
  final String lastUpdated;

  const DashboardFooter({super.key, required this.lastUpdated});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.sync_rounded, color: DashboardTheme.muted, size: 13),
        const SizedBox(width: 6),
        const Expanded(
          child: Text(
            'Automatic refresh every 2 seconds',
            style: TextStyle(color: DashboardTheme.muted, fontSize: 9),
          ),
        ),
        Text(
          'Updated $lastUpdated',
          style: const TextStyle(color: DashboardTheme.muted, fontSize: 9),
        ),
      ],
    );
  }
}
