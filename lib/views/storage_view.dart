import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

part '../core/theme/storage_theme.dart';
part '../widgets/storage/storage_drive_widgets.dart';
part '../widgets/storage/storage_summary_widgets.dart';
part '../widgets/storage/storage_usage_widgets.dart';
part '../widgets/storage/storage_contents_widgets.dart';
part '../widgets/storage/storage_details_widgets.dart';
part '../widgets/storage/storage_breakdown_widgets.dart';
part '../widgets/storage/storage_state_widgets.dart';
part '../data/models/storage_models.dart';

class StorageView extends StatefulWidget {
  final VoidCallback? onMenuPressed;

  const StorageView({super.key, this.onMenuPressed});

  @override
  State<StorageView> createState() => _StorageViewState();
}

class _StorageViewState extends State<StorageView> {
  static const MethodChannel _channel = MethodChannel('nexus_os/storage');

  final TextEditingController searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> drives = [];
  List<Map<String, dynamic>> folders = [];
  List<Map<String, dynamic>> largestFiles = [];

  String selectedDrive = '';
  String selectedTab = 'Folders';
  String searchQuery = '';
  String? errorMessage;

  bool isLoadingDrives = true;
  bool isScanning = false;
  bool scanLimitReached = false;

  int scannedEntries = 0;
  int skippedEntries = 0;

  @override
  void initState() {
    super.initState();
    loadDrives();
  }

  @override
  void dispose() {
    searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Map<String, dynamic>? get currentDrive {
    for (final drive in drives) {
      if (drive['drive']?.toString() == selectedDrive) {
        return drive;
      }
    }

    return drives.isEmpty ? null : drives.first;
  }

  List<Map<String, dynamic>> get filteredItems {
    final source = selectedTab == 'Folders' ? folders : largestFiles;

    if (searchQuery.trim().isEmpty) {
      return source;
    }

    final query = searchQuery.trim().toLowerCase();

    return source.where((item) {
      final name = (item['name'] ?? '').toString().toLowerCase();
      final path = (item['path'] ?? '').toString().toLowerCase();

      return name.contains(query) || path.contains(query);
    }).toList();
  }

  Future<void> loadDrives() async {
    if (!mounted) return;

    setState(() {
      isLoadingDrives = true;
      errorMessage = null;
    });

    try {
      final result = await _channel.invokeListMethod<dynamic>('getDrives');

      final loaded = (result ?? [])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      if (!mounted) return;

      setState(() {
        drives = loaded;
        isLoadingDrives = false;

        final selectedExists = drives.any(
          (drive) => drive['drive']?.toString() == selectedDrive,
        );

        if (drives.isNotEmpty && !selectedExists) {
          selectedDrive = drives.first['drive']?.toString() ?? '';
        }

        if (drives.isEmpty) {
          selectedDrive = '';
          folders = [];
          largestFiles = [];
        }
      });

      if (drives.isNotEmpty) {
        await scanSelectedDrive();
      }
    } on PlatformException catch (error) {
      if (!mounted) return;

      setState(() {
        isLoadingDrives = false;
        errorMessage = error.message ?? 'Unable to retrieve Windows drives.';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoadingDrives = false;
        errorMessage = 'Unable to retrieve drives: $error';
      });
    }
  }

  Future<void> scanSelectedDrive() async {
    if (selectedDrive.isEmpty || isScanning) return;

    setState(() {
      isScanning = true;
      errorMessage = null;
      folders = [];
      largestFiles = [];
      scannedEntries = 0;
      skippedEntries = 0;
      scanLimitReached = false;
    });

    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'scanDrive',
        {'drive': selectedDrive},
      );

      if (!mounted) return;

      if (result == null || result['success'] != true) {
        setState(() {
          isScanning = false;
          errorMessage = result?['error']?.toString() ?? 'Drive scan failed.';
        });
        return;
      }

      final loadedFolders = (result['folders'] as List? ?? [])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      final loadedFiles = (result['largestFiles'] as List? ?? [])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      setState(() {
        folders = loadedFolders;
        largestFiles = loadedFiles;
        scannedEntries = _toInt(result['scannedEntries']);
        skippedEntries = _toInt(result['skippedEntries']);
        scanLimitReached = result['scanLimitReached'] == true;
        isScanning = false;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;

      setState(() {
        isScanning = false;
        errorMessage = error.message ?? 'Unable to scan this drive.';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isScanning = false;
        errorMessage = 'Storage scan failed: $error';
      });
    }
  }

  Future<void> selectDrive(String? drive) async {
    if (drive == null || drive == selectedDrive || isScanning) return;

    setState(() {
      selectedDrive = drive;
      searchQuery = '';
      searchController.clear();
    });

    await scanSelectedDrive();
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  String formatBytes(dynamic value) {
    final bytes = _toDouble(value);

    if (bytes <= 0) return '0 B';

    const units = ['B', 'KB', 'MB', 'GB', 'TB'];

    final index = (math.log(bytes) / math.ln2 / 10)
        .floor()
        .clamp(0, units.length - 1)
        .toInt();

    final amount = bytes / math.pow(1024, index);

    return '${amount.toStringAsFixed(index == 0 ? 0 : 2)} ${units[index]}';
  }

  IconData folderIcon(String name) {
    switch (name.toLowerCase()) {
      case 'windows':
        return Icons.settings_suggest_rounded;
      case 'users':
        return Icons.people_alt_rounded;
      case 'program files':
      case 'program files (x86)':
        return Icons.apps_rounded;
      case 'programdata':
        return Icons.storage_rounded;
      case 'recovery':
        return Icons.settings_backup_restore_rounded;
      case 'other files':
        return Icons.insert_drive_file_rounded;
      default:
        return Icons.folder_rounded;
    }
  }

  IconData fileIcon(String name) {
    final extension = name.contains('.')
        ? name.split('.').last.toLowerCase()
        : '';

    if (['sys', 'dll', 'exe'].contains(extension)) {
      return Icons.memory_rounded;
    }

    if (['db', 'edb', 'sqlite'].contains(extension)) {
      return Icons.dataset_rounded;
    }

    if (['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension)) {
      return Icons.image_rounded;
    }

    if (['mp4', 'mkv', 'avi', 'mov'].contains(extension)) {
      return Icons.video_file_rounded;
    }

    if (['zip', 'rar', '7z'].contains(extension)) {
      return Icons.folder_zip_rounded;
    }

    if (['pdf', 'doc', 'docx', 'txt'].contains(extension)) {
      return Icons.description_rounded;
    }

    return Icons.insert_drive_file_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: appBarColor,
        foregroundColor: textColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 68,
        titleSpacing: 0,
        leadingWidth: 52,
        leading: IconButton(
          tooltip: 'Open navigation drawer',
          icon: const Icon(Icons.menu_rounded, size: 25),
          onPressed: widget.onMenuPressed,
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Storage',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'Disk usage and storage management',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: muted, fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh drives',
            onPressed: isLoadingDrives || isScanning ? null : loadDrives,
            icon: const Icon(Icons.refresh_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Center(
              child: FilledButton.icon(
                onPressed: isScanning || isLoadingDrives || drives.isEmpty
                    ? null
                    : scanSelectedDrive,
                icon: isScanning
                    ? const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF10221F),
                        ),
                      )
                    : const Icon(Icons.radar_rounded, size: 17),
                label: Text(isScanning ? 'Scanning' : 'Scan drive'),
                style: FilledButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: const Color(0xFF10221F),
                  disabledBackgroundColor: panelRaised,
                  disabledForegroundColor: muted,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: border),
        ),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final compact = width < 900;
            final narrow = width < 520;

            return ScrollConfiguration(
              behavior: const MaterialScrollBehavior().copyWith(
                dragDevices: {
                  PointerDeviceKind.touch,
                  PointerDeviceKind.mouse,
                  PointerDeviceKind.trackpad,
                  PointerDeviceKind.stylus,
                },
              ),
              child: Scrollbar(
                controller: _scrollController,
                thumbVisibility: width >= 700,
                trackVisibility: width >= 700,
                interactive: true,
                thickness: 8,
                radius: const Radius.circular(10),
                child: ListView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: ClampingScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    narrow
                        ? 12
                        : compact
                        ? 18
                        : 30,
                    narrow ? 16 : 24,
                    narrow
                        ? 12
                        : compact
                        ? 18
                        : 30,
                    30,
                  ),
                  children: [
                    if (errorMessage != null) ...[
                      _buildErrorPanel(),
                      const SizedBox(height: 18),
                    ],
                    _buildDriveSelector(),
                    SizedBox(height: narrow ? 16 : 22),
                    if (isLoadingDrives)
                      _buildLoadingPanel('Detecting storage drives...')
                    else if (drives.isEmpty)
                      _buildEmptyPanel('No storage drives were detected.')
                    else ...[
                      _buildSummaryCards(),
                      SizedBox(height: narrow ? 16 : 22),
                      _buildUsagePanel(compact),
                      SizedBox(height: narrow ? 16 : 22),
                      if (compact) ...[
                        _buildFolderPanel(),
                        SizedBox(height: narrow ? 16 : 22),
                        _buildBreakdownPanel(),
                      ] else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: _buildFolderPanel()),
                            const SizedBox(width: 18),
                            Expanded(flex: 3, child: _buildBreakdownPanel()),
                          ],
                        ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
