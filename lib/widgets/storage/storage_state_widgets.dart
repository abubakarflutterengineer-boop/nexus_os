part of '../../views/storage_view.dart';

extension _StorageStateWidgets on _StorageViewState {
  Widget _buildLoadingPanel(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: _panelDecoration(),
      child: Column(
        children: [
          const SizedBox(
            width: 27,
            height: 27,
            child: CircularProgressIndicator(strokeWidth: 2, color: primary),
          ),
          const SizedBox(height: 17),
          Text(
            message,
            style: const TextStyle(
              color: secondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPanel(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: _panelDecoration(),
      child: Column(
        children: [
          const Icon(Icons.storage_rounded, color: muted, size: 35),
          const SizedBox(height: 14),
          Text(message, style: const TextStyle(color: secondary, fontSize: 13)),
          const SizedBox(height: 15),
          OutlinedButton.icon(
            onPressed: loadDrives,
            icon: const Icon(Icons.refresh_rounded, size: 17),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF211719),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFF563638)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFE18A83),
            size: 21,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              errorMessage ?? '',
              style: const TextStyle(
                color: textColor,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => errorMessage = null),
            icon: const Icon(Icons.close_rounded, color: muted, size: 19),
          ),
        ],
      ),
    );
  }
  Widget _panelHeading(String title, String subtitle, IconData icon) {
    return Row(
      children: [
        Container(
          width: 39,
          height: 39,
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: primary.withValues(alpha: 0.16)),
          ),
          child: Icon(icon, color: primary, size: 19),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(color: muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  BoxDecoration _panelDecoration() {
    return BoxDecoration(
      color: panel,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: border, width: 0.8),
    );
  }
}
