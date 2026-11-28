import 'package:flutter/material.dart';

import '../../core/theme/gpu_theme.dart';

class GpuHeader extends StatelessWidget {
  final String updatedTime;
  final bool refreshing;
  final VoidCallback onRefresh;

  const GpuHeader({
    super.key,
    required this.updatedTime,
    required this.refreshing,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                                    Text(
                    'Graphics Performance',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: GpuTheme.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Refresh GPU information',
              onPressed: refreshing ? null : onRefresh,
              style: IconButton.styleFrom(
                backgroundColor: GpuTheme.panel,
                foregroundColor: GpuTheme.primary,
                side: const BorderSide(color: GpuTheme.border),
                fixedSize: const Size(45, 45),
              ),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          updatedTime,
          style: const TextStyle(color: GpuTheme.muted, fontSize: 11),
        ),
      ],
    );
  }
}
