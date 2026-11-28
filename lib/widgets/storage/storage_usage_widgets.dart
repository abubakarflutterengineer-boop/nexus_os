part of '../../views/storage_view.dart';

extension _StorageUsageWidgets on _StorageViewState {
  Widget _buildUsagePanel(bool compact) {
    final drive = currentDrive;
    if (drive == null) return const SizedBox.shrink();

    final percentage = _toDouble(drive['percentage']).clamp(0, 100);
    final used = formatBytes(drive['usedBytes']);
    final free = formatBytes(drive['freeBytes']);
    final total = formatBytes(drive['totalBytes']);

    final usageContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: const TextStyle(
                color: textColor,
                fontSize: 27,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 9),
            const Text(
              'of storage used',
              style: TextStyle(color: muted, fontSize: 13),
            ),
            const Spacer(),
            Text(
              '$free free',
              style: const TextStyle(
                color: primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 19),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: percentage / 100,
            minHeight: 13,
            backgroundColor: const Color(0xFF27343F),
            valueColor: const AlwaysStoppedAnimation(primary),
          ),
        ),
        const SizedBox(height: 19),
        Wrap(
          spacing: 25,
          runSpacing: 13,
          children: [
            _usageLegend(primary, 'Used space', used),
            _usageLegend(const Color(0xFF34424E), 'Free space', free),
          ],
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _panelHeading(
            'Disk usage',
            'Capacity overview for ${drive['drive']}',
            Icons.donut_large_rounded,
          ),
          const SizedBox(height: 26),
          if (compact)
            usageContent
          else
            Row(
              children: [
                Expanded(flex: 6, child: usageContent),
                const SizedBox(width: 30),
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.all(19),
                    decoration: BoxDecoration(
                      color: panelDark,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TOTAL CAPACITY',
                          style: TextStyle(
                            color: muted,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          total,
                          style: const TextStyle(
                            color: textColor,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Full drive capacity',
                          style: TextStyle(color: muted, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _usageLegend(Color color, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 9),
        Text('$label  ', style: const TextStyle(color: muted, fontSize: 12)),
        Text(
          value,
          style: const TextStyle(
            color: textColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
