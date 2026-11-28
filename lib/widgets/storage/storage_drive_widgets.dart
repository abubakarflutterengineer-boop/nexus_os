part of '../../views/storage_view.dart';

extension _StorageDriveWidgets on _StorageViewState {
  Widget _buildDriveSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: _panelDecoration(),
      child: Row(
        children: [
          const Icon(Icons.disc_full_rounded, color: primary, size: 25),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SELECTED STORAGE DRIVE',
                  style: TextStyle(
                    color: muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 5),
                if (isLoadingDrives)
                  const Text(
                    'Loading drives...',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                else if (drives.isEmpty)
                  const Text(
                    'No drives available',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                else
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value:
                          drives.any(
                            (drive) =>
                                drive['drive']?.toString() == selectedDrive,
                          )
                          ? selectedDrive
                          : drives.first['drive'].toString(),
                      isDense: true,
                      dropdownColor: panelRaised,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: primary,
                        size: 20,
                      ),
                      style: const TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      items: drives.map((drive) {
                        return DropdownMenuItem<String>(
                          value: drive['drive'].toString(),
                          child: Text(
                            drive['name']?.toString() ??
                                drive['drive'].toString(),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: isScanning ? null : selectDrive,
                    ),
                  ),
              ],
            ),
          ),
          if (!isLoadingDrives && drives.isNotEmpty) ...[
            const SizedBox(width: 10),
            const Icon(
              Icons.check_circle_outline_rounded,
              color: primary,
              size: 17,
            ),
          ],
        ],
      ),
    );
  }
}
