part of '../../views/storage_view.dart';

extension _StorageContentsWidgets on _StorageViewState {
  Widget _buildFolderPanel() {
    final entries = filteredItems;

    return Container(
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _panelHeading(
                  'Storage contents',
                  'Folders and largest files found during the scan',
                  Icons.folder_open_rounded,
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _tabButton('Folders'),
                    const SizedBox(width: 18),
                    _tabButton('Largest Files'),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        '${entries.length} items',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: muted, fontSize: 11),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 42,
                  child: TextField(
                    controller: searchController,
                    onChanged: (value) {
                      setState(() => searchQuery = value);
                    },
                    style: const TextStyle(color: textColor, fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'Search by name or path...',
                      hintStyle: const TextStyle(color: muted, fontSize: 11),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: muted,
                        size: 18,
                      ),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                searchController.clear();
                                setState(() => searchQuery = '');
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                color: muted,
                                size: 17,
                              ),
                            )
                          : null,
                      filled: true,
                      fillColor: panelDark,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: primary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: border),

          if (isScanning)
            _buildLoadingPanel('Scanning $selectedDrive...')
          else if (entries.isEmpty)
            _buildNoItems()
          else ...[
            _buildTableHeader(),
            ...List.generate(
              entries.length,
              (index) => _buildStorageRow(entries[index]),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                '${entries.length} ${selectedTab == 'Folders' ? 'folders' : 'files'} displayed',
                style: const TextStyle(color: muted, fontSize: 10),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNoItems() {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.folder_off_outlined, size: 30, color: muted),
            const SizedBox(height: 12),
            Text(
              searchQuery.isNotEmpty
                  ? 'No matching items found.'
                  : 'No scan results available.',
              style: const TextStyle(color: muted, fontSize: 12),
            ),
            if (searchQuery.isEmpty) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: isScanning ? null : scanSelectedDrive,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Scan this drive'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String label) {
    final selected = selectedTab == label;

    return InkWell(
      onTap: () {
        setState(() {
          selectedTab = label;
          searchController.clear();
          searchQuery = '';
        });
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected ? primary : secondary,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: label == 'Folders' ? 48 : 78,
              height: 2,
              color: selected ? primary : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          const Expanded(
            flex: 5,
            child: Text(
              'NAME',
              style: TextStyle(
                color: muted,
                fontSize: 9,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const Expanded(
            flex: 2,
            child: Text(
              'SIZE',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: muted,
                fontSize: 9,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
              ),
            ),
          ),
          if (selectedTab == 'Folders')
            const Expanded(
              flex: 2,
              child: Text(
                'SHARE',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStorageRow(Map<String, dynamic> item) {
    final isFolder = selectedTab == 'Folders';
    final name = item['name']?.toString() ?? 'Unknown';
    final path = item['path']?.toString() ?? '';
    final sizeBytes = _toInt(item['sizeBytes']);
    final percentage = _toDouble(item['percentage'])
        .clamp(0.0, 100.0)
        .toDouble();

    return InkWell(
      onTap: () => _showItemDetails(item, isFolder),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: border, width: 0.5)),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Row(
                children: [
                  Icon(
                    isFolder ? folderIcon(name) : fileIcon(name),
                    color: isFolder ? primary : secondary,
                    size: 19,
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: textColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          path,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: muted, fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                formatBytes(sizeBytes),
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: textColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (isFolder)
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          color: secondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: percentage / 100,
                          minHeight: 4,
                          backgroundColor: panelDark,
                          valueColor: const AlwaysStoppedAnimation(primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
