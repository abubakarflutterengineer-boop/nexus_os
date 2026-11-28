import 'package:flutter/material.dart';

import '../../core/theme/info_theme.dart';
import 'info_logo.dart';

class InfoHeader extends StatelessWidget {
  final bool compact;

  const InfoHeader({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final logoSize = compact ? 48.0 : 62.0;

    return Row(
      children: [
        InfoLogo(size: logoSize),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'NEXUS OS',
                style: TextStyle(
                  color: InfoTheme.white,
                  fontSize: compact ? 22 : 27,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'SYSTEM MONITORING & SIMULATION',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: InfoTheme.caption(
                  size: compact ? 8 : 10,
                  color: InfoTheme.primary,
                  weight: FontWeight.w600,
                ),
              ),
              if (!compact) ...[
                const SizedBox(height: 7),
                Text(
                  'Understand your system. Explore how it works.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: InfoTheme.heading(
                    size: 12,
                    color: InfoTheme.muted,
                    weight: FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
