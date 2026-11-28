part of '../../views/storage_view.dart';

extension _StorageBreakdownWidgets on _StorageViewState {
  Widget _buildBreakdownPanel() {
    final sortedFolders = [
      ...folders,
    ]..sort((a, b) => _toInt(b['sizeBytes']).compareTo(_toInt(a['sizeBytes'])));

    final topFolders = sortedFolders.take(5).toList();

    final totalScanned = folders.fold<int>(
      0,
      (sum, folder) => sum + _toInt(folder['sizeBytes']),
    );

    final shownTotal = topFolders.fold<int>(
      0,
      (sum, folder) => sum + _toInt(folder['sizeBytes']),
    );

    final otherBytes = math.max(0, totalScanned - shownTotal).toInt();

    const palette = [primary, blue, warning, purple, secondary];

    final categories = <_BreakdownData>[];

    for (var i = 0; i < topFolders.length; i++) {
      final folder = topFolders[i];

      categories.add(
        _BreakdownData(
          name: folder['name']?.toString() ?? 'Folder',
          bytes: _toInt(folder['sizeBytes']),
          color: palette[i % palette.length],
        ),
      );
    }

    if (otherBytes > 0) {
      categories.add(
        _BreakdownData(
          name: 'Other scanned folders',
          bytes: otherBytes,
          color: muted,
        ),
      );
    }

    final values = categories.map((item) => item.bytes.toDouble()).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _panelHeading(
            'Storage breakdown',
            'Largest folders in this scan',
            Icons.donut_small_rounded,
          ),
          const SizedBox(height: 20),

          if (isScanning)
            const SizedBox(
              height: 180,
              child: Center(
                child: CircularProgressIndicator(
                  color: primary,
                  strokeWidth: 2,
                ),
              ),
            )
          else if (categories.isEmpty)
            const SizedBox(
              height: 180,
              child: Center(
                child: Text(
                  'Scan a drive to see its breakdown.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ),
            )
          else ...[
            SizedBox(
              height: 180,
              child: Center(
                child: SizedBox(
                  width: 150,
                  height: 150,
                  child: CustomPaint(
                    painter: _StorageDonutPainter(
                      values: values,
                      colors: categories.map((item) => item.color).toList(),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            formatBytes(totalScanned),
                            style: const TextStyle(
                              color: textColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Scanned size',
                            style: TextStyle(color: muted, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),

            ...categories.map((category) {
              final share = totalScanned == 0
                  ? 0.0
                  : category.bytes / totalScanned * 100;

              return Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: category.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: secondary, fontSize: 11),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${share.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        color: textColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],

          const Divider(height: 22, color: border),

          _smallInfoRow('Scanned entries', scannedEntries.toString()),
          const SizedBox(height: 11),
          _smallInfoRow('Skipped entries', skippedEntries.toString()),

          if (scanLimitReached) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: warning,
                  size: 15,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Scan entry limit reached. Some files and folders may be missing.',
                    style: TextStyle(
                      color: secondary,
                      fontSize: 10,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],

          if (folders.isNotEmpty) ...[
            const SizedBox(height: 13),
            const Text(
              'Based on scanned folders, not the entire drive.',
              style: TextStyle(color: muted, fontSize: 10, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }

  Widget _smallInfoRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: muted, fontSize: 11),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: textColor,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
