import 'package:flutter/material.dart';

import '../../core/theme/info_theme.dart';

class InfoSummary extends StatelessWidget {
  const InfoSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: _SummaryTile(
            icon: Icons.monitor_rounded,
            title: 'MONITOR',
            subtitle: 'Hardware & resources',
            accent: InfoTheme.primary,
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _SummaryTile(
            icon: Icons.analytics_rounded,
            title: 'ANALYZE',
            subtitle: 'Performance & reports',
            accent: InfoTheme.bronze,
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _SummaryTile(
            icon: Icons.account_tree_rounded,
            title: 'SIMULATE',
            subtitle: 'CPU scheduling',
            accent: InfoTheme.violet,
          ),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;

  const _SummaryTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: InfoTheme.panel,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: InfoTheme.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: InfoTheme.caption(
                    size: 9,
                    color: accent,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: InfoTheme.heading(
                    size: 9,
                    color: InfoTheme.muted,
                    weight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
