part of '../../views/storage_view.dart';

extension _StorageDetailsWidgets on _StorageViewState {
  void _showItemDetails(Map<String, dynamic> item, bool isFolder) {
    final name = item['name']?.toString() ?? 'Unknown';
    final path = item['path']?.toString() ?? '';
    final size = formatBytes(item['sizeBytes']);

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: panelRaised,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: border),
          ),
          title: Row(
            children: [
              Icon(
                isFolder ? Icons.folder_rounded : fileIcon(name),
                color: primary,
                size: 23,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailLine('Location', path),
              const SizedBox(height: 17),
              _detailLine('Scanned size', size),
              const SizedBox(height: 17),
              _detailLine(
                'Item type',
                isFolder ? 'Folder' : (item['type']?.toString() ?? 'File'),
              ),
              const SizedBox(height: 19),
              const Text(
                'Information from the current drive scan.',
                style: TextStyle(color: muted, fontSize: 11),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Close',
                style: TextStyle(
                  color: primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _detailLine(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        SelectableText(
          value,
          style: const TextStyle(
            color: textColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
