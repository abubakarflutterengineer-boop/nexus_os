part of '../../views/storage_view.dart';

extension _StorageSummaryWidgets on _StorageViewState {
  Widget _buildSummaryCards() {
    final drive = currentDrive;
    if (drive == null) return const SizedBox.shrink();

    final total = _toInt(drive['totalBytes']);
    final used = _toInt(drive['usedBytes']);
    final free = _toInt(drive['freeBytes']);
    final percentage = _toDouble(drive['percentage']).clamp(0, 100);

    final cards = [
      _SummaryData(
        title: 'Total capacity',
        value: formatBytes(total),
        icon: Icons.storage_rounded,
        color: primary,
        description: 'Drive capacity',
      ),
      _SummaryData(
        title: 'Used space',
        value: formatBytes(used),
        icon: Icons.pie_chart_outline_rounded,
        color: blue,
        description: 'Space currently used',
      ),
      _SummaryData(
        title: 'Free space',
        value: formatBytes(free),
        icon: Icons.cloud_done_outlined,
        color: secondary,
        description: 'Available space',
      ),
      _SummaryData(
        title: 'Space used',
        value: '${percentage.toStringAsFixed(1)}%',
        icon: Icons.analytics_outlined,
        color: warning,
        description: 'Usage percentage',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 500
            ? 1
            : constraints.maxWidth < 900
            ? 2
            : 4;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 100,
          ),
          itemBuilder: (context, index) {
            return _buildSummaryCard(cards[index]);
          },
        );
      },
    );
  }

  Widget _buildSummaryCard(_SummaryData data) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: panelDark,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        children: [
          Icon(data.icon, color: data.color, size: 21),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  data.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  data.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: muted, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
