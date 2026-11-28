import 'package:flutter/material.dart';

import '../../core/theme/dashboard_theme.dart';
import '../../data/models/dashboard/dashboard_formatters.dart';
import '../../data/models/dashboard/drive_info.dart';
import 'dashboard_common.dart';

class DiskSection extends StatelessWidget {
  final List<DriveInfo> drives;
  final String? error;
  final double readRate;
  final double writeRate;
  final bool countersAvailable;

  const DiskSection({
    super.key,
    required this.drives,
    required this.error,
    required this.readRate,
    required this.writeRate,
    required this.countersAvailable,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (drives.isEmpty)
          DashboardCommon.panel(
            child: Text(
              error ?? 'Waiting for drive information',
              style: const TextStyle(color: DashboardTheme.muted, fontSize: 10),
            ),
          )
        else
          for (final drive in drives) ...[
            _driveCard(drive),
            const SizedBox(height: 10),
          ],
        _ioPanel(),
      ],
    );
  }

  Widget _driveCard(DriveInfo drive) {
    return DashboardCommon.panel(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 420;

          final indicator = DashboardCommon.circle(
            drive.usedPercent,
            DashboardTheme.cyan,
            '${drive.usedPercent.toStringAsFixed(0)}%',
            size: 82,
          );

          final info = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                drive.name,
                style: const TextStyle(
                  color: DashboardTheme.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 22,
                runSpacing: 12,
                children: [
                  _data(
                    'USED SPACE',
                    DashboardFormatters.bytes(drive.usedBytes),
                  ),
                  _data(
                    'FREE SPACE',
                    DashboardFormatters.bytes(drive.freeBytes),
                  ),
                  _data(
                    'TOTAL CAPACITY',
                    DashboardFormatters.bytes(drive.totalBytes),
                  ),
                ],
              ),
            ],
          );

          if (compact) {
            return Column(
              children: [
                indicator,
                const SizedBox(height: 15),
                Align(alignment: Alignment.centerLeft, child: info),
              ],
            );
          }

          return Row(
            children: [
              indicator,
              const SizedBox(width: 18),
              Expanded(child: info),
            ],
          );
        },
      ),
    );
  }

  Widget _data(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: DashboardTheme.muted, fontSize: 9),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: DashboardTheme.text,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _ioPanel() {
    return DashboardCommon.panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'System Disk I/O',
            style: TextStyle(
              color: DashboardTheme.text,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Aggregate physical disk throughput reported by Windows',
            style: TextStyle(color: DashboardTheme.muted, fontSize: 9),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _rate(
                  'READ SPEED',
                  DashboardFormatters.rate(readRate),
                  DashboardTheme.cyan,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _rate(
                  'WRITE SPEED',
                  DashboardFormatters.rate(writeRate),
                  DashboardTheme.orange,
                ),
              ),
            ],
          ),
          if (!countersAvailable) ...[
            const SizedBox(height: 12),
            const Text(
              'Disk throughput counters are unavailable from the native system channel.',
              style: TextStyle(color: DashboardTheme.muted, fontSize: 9),
            ),
          ],
        ],
      ),
    );
  }

  Widget _rate(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: DashboardTheme.muted, fontSize: 9),
        ),
        const SizedBox(height: 7),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
