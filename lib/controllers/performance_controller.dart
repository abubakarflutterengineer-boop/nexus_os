import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class PerformanceController extends ChangeNotifier {
  static const MethodChannel _systemChannel = MethodChannel('nexus_os/system');

  static const MethodChannel _gpuChannel = MethodChannel('nexus_os/gpu');

  static const MethodChannel _storageChannel = MethodChannel(
    'nexus_os/storage',
  );

  static const MethodChannel _processChannel = MethodChannel(
    'nexus_os/processes',
  );

  static const int _maximumHistory = 300;

  Timer? _timer;

  bool _loading = true;
  bool _refreshing = false;
  bool _disposed = false;

  String _selectedRange = '30 seconds';

  String _systemError = '';
  String _gpuError = '';
  String _storageError = '';

  double _cpuUsage = 0;
  double _ramUsage = 0;
  double _totalRam = 0;
  double _usedRam = 0;
  double _availableRam = 0;

  double? _gpuUsage;
  double? _gpuMemoryUsedGb;
  double? _gpuMemoryTotalGb;

  double? _storageUsedGb;
  double? _storageTotalGb;
  double? _storageFreeGb;
  double? _storageUsage;

  String _gpuName = 'GPU information unavailable';
  String _storageName = 'Drive information unavailable';

  int _processorCount = 0;
  int _processCount = 0;

  DateTime? _lastUpdated;

  List<double> _cpuHistory = [];
  List<double> _memoryHistory = [];
  List<double> _gpuHistory = [];
  List<double> _storageHistory = [];

  bool get loading => _loading;
  bool get refreshing => _refreshing;

  String get selectedRange => _selectedRange;

  String get systemError => _systemError;
  String get gpuError => _gpuError;
  String get storageError => _storageError;

  double get cpuUsage => _cpuUsage;
  double get ramUsage => _ramUsage;
  double get totalRam => _totalRam;
  double get usedRam => _usedRam;
  double get availableRam => _availableRam;

  double? get gpuUsage => _gpuUsage;
  double? get gpuMemoryUsedGb => _gpuMemoryUsedGb;
  double? get gpuMemoryTotalGb => _gpuMemoryTotalGb;

  double? get storageUsedGb => _storageUsedGb;
  double? get storageTotalGb => _storageTotalGb;
  double? get storageFreeGb => _storageFreeGb;
  double? get storageUsage => _storageUsage;

  String get gpuName => _gpuName;
  String get storageName => _storageName;

  int get processorCount => _processorCount;
  int get processCount => _processCount;

  DateTime? get lastUpdated => _lastUpdated;

  List<double> get cpuHistory => _visibleHistory(_cpuHistory);
  List<double> get memoryHistory => _visibleHistory(_memoryHistory);
  List<double> get gpuHistory => _visibleHistory(_gpuHistory);
  List<double> get storageHistory => _visibleHistory(_storageHistory);

  String get lastUpdatedText {
    if (_lastUpdated == null) return 'Waiting for data';

    final time = _lastUpdated!;

    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}:'
        '${time.second.toString().padLeft(2, '0')}';
  }

  int get _historyLimit {
    switch (_selectedRange) {
      case '1 minute':
        return 60;
      case '5 minutes':
        return 300;
      default:
        return 30;
    }
  }

  void start() {
    if (_timer != null) return;

    refreshData();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) => refreshData());
  }

  void setSelectedRange(String value) {
    if (_selectedRange == value) return;

    _selectedRange = value;
    notifyListeners();
  }

  Future<void> refreshData({bool manual = false}) async {
    if (_refreshing || _disposed) return;

    _refreshing = true;

    if (manual) notifyListeners();

    try {
      final results = await Future.wait<dynamic>([
        _systemChannel
            .invokeMethod<dynamic>('getSystemInfo')
            .catchError((_) => null),
        _gpuChannel.invokeMethod<dynamic>('getGpuInfo').catchError((_) => null),
        _storageChannel
            .invokeMethod<dynamic>('getDrives')
            .catchError((_) => null),
        _processChannel
            .invokeMethod<dynamic>('getProcesses')
            .catchError((_) => null),
      ]);

      if (_disposed) return;

      _updateFromResults(results);
    } catch (error) {
      if (!_disposed) {
        _systemError = error.toString();
        _loading = false;
      }
    } finally {
      _refreshing = false;

      if (!_disposed) notifyListeners();
    }
  }

  void _updateFromResults(List<dynamic> results) {
    final system = _toStringMap(results[0]);
    final gpu = results[1];
    final storage = results[2];
    final processes = results[3];

    _cpuUsage = _number(system['cpuUsage']).clamp(0, 100).toDouble();
    _ramUsage = _number(system['ramUsage']).clamp(0, 100).toDouble();

    _totalRam = _number(system['totalRamMb']);
    _usedRam = _number(system['usedRamMb']);
    _availableRam = _number(system['availableRamMb']);

    _processorCount = _number(system['processorCount']).round();

    final processList = _extractProcessList(processes);
    _processCount = processList.length;

    _cpuHistory = _appendHistory(_cpuHistory, _cpuUsage);
    _memoryHistory = _appendHistory(_memoryHistory, _ramUsage);

    _systemError = system.isEmpty
        ? 'Windows system information could not be retrieved.'
        : '';

    _updateGpu(gpu);
    _updateStorage(storage);

    _lastUpdated = DateTime.now();
    _loading = false;
  }

  void _updateGpu(dynamic gpu) {
    final usage = _extractPercentage(gpu);

    final name = _findValue(gpu, [
      'name',
      'gpuName',
      'adapterName',
      'description',
      'deviceName',
    ]);

    final usedMb = _memoryValueInMb(
      _findValue(gpu, [
        'dedicatedMemoryUsedMb',
        'dedicatedMemoryUsed',
        'memoryUsedMb',
        'memoryUsed',
        'usedMemoryMb',
      ]),
    );

    final totalMb = _memoryValueInMb(
      _findValue(gpu, [
        'dedicatedMemoryTotalMb',
        'dedicatedMemoryTotal',
        'memoryTotalMb',
        'memoryTotal',
        'totalMemoryMb',
      ]),
    );

    if (usage != null) {
      _gpuUsage = usage;
      _gpuHistory = _appendHistory(_gpuHistory, usage);
    }

    if (name != null) {
      _gpuName = name.toString();
    }

    _gpuMemoryUsedGb = usedMb == null ? null : usedMb / 1024;
    _gpuMemoryTotalGb = totalMb == null ? null : totalMb / 1024;

    _gpuError = gpu == null
        ? 'GPU native service is unavailable.'
        : usage == null && name == null
        ? 'GPU data format was not recognized.'
        : '';
  }

  void _updateStorage(dynamic storage) {
    final drives = storage is List
        ? storage
        : storage is Map
        ? (_findValue(storage, ['drives', 'driveList']) ?? [])
        : [];

    final driveList = drives is List ? drives : <dynamic>[];

    final firstDrive = driveList.isNotEmpty
        ? driveList.first
        : storage is Map && storage.isNotEmpty
        ? storage
        : null;

    final name = _findValue(firstDrive, [
      'name',
      'driveName',
      'device',
      'mountPoint',
      'letter',
      'path',
    ]);

    final total = _storageValueInGb(firstDrive, [
      'totalBytes',
      'totalSizeBytes',
      'capacityBytes',
      'totalSize',
      'totalSpace',
      'total',
      'capacity',
      'size',
    ]);

    final used = _storageValueInGb(firstDrive, [
      'usedBytes',
      'usedSpaceBytes',
      'usedSpace',
      'used',
      'spaceUsed',
    ]);

    final free = _storageValueInGb(firstDrive, [
      'freeBytes',
      'availableBytes',
      'freeSpaceBytes',
      'freeSpace',
      'available',
      'free',
    ]);

    double? resolvedUsed = used;

    if (resolvedUsed == null && total != null && free != null) {
      resolvedUsed = math.max(0, total - free);
    }

    double? resolvedFree = free;

    if (resolvedFree == null && total != null && resolvedUsed != null) {
      resolvedFree = math.max(0, total - resolvedUsed);
    }

    final usage = total != null && total > 0 && resolvedUsed != null
        ? (resolvedUsed / total * 100).clamp(0, 100).toDouble()
        : null;

    if (name != null) {
      _storageName = name.toString();
    }

    _storageTotalGb = total;
    _storageUsedGb = resolvedUsed;
    _storageFreeGb = resolvedFree;
    _storageUsage = usage;

    if (usage != null) {
      _storageHistory = _appendHistory(_storageHistory, usage);
      _storageError = '';
    } else {
      _storageError = firstDrive == null
          ? 'No drive information was returned by getDrives.'
          : 'Drive capacity fields were not recognized. Check the getDrives field names.';
    }
  }

  List<dynamic> _extractProcessList(dynamic source) {
    if (source is List) return source;

    if (source is Map) {
      final value = _findValue(source, ['processes', 'items']);
      if (value is List) return value;
    }

    return [];
  }

  double _number(dynamic value) {
    if (value is num) return value.toDouble();

    if (value is String) {
      return double.tryParse(
            value.replaceAll(',', '').replaceAll('%', '').trim(),
          ) ??
          0;
    }

    return 0;
  }

  double? _optionalNumber(dynamic value) {
    if (value is num) return value.toDouble();

    if (value is String) {
      final cleaned = value.replaceAll(',', '').trim();
      final match = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(cleaned);

      if (match == null) return null;

      return double.tryParse(match.group(0)!);
    }

    return null;
  }

  Map<String, dynamic> _toStringMap(dynamic value) {
    if (value is! Map) return {};

    return value.map((key, value) => MapEntry(key.toString(), value));
  }

  String _normalizeKey(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  dynamic _findValue(dynamic source, List<String> possibleKeys) {
    final wanted = possibleKeys.map(_normalizeKey).toSet();

    if (source is Map) {
      for (final entry in source.entries) {
        if (wanted.contains(_normalizeKey(entry.key.toString()))) {
          return entry.value;
        }
      }

      for (final entry in source.entries) {
        final result = _findValue(entry.value, possibleKeys);
        if (result != null) return result;
      }
    } else if (source is List) {
      for (final item in source) {
        final result = _findValue(item, possibleKeys);
        if (result != null) return result;
      }
    }

    return null;
  }

  dynamic _findValueContaining(dynamic source, List<String> fragments) {
    if (source is Map) {
      for (final entry in source.entries) {
        final key = _normalizeKey(entry.key.toString());

        if (fragments.any((fragment) => key.contains(fragment))) {
          return entry.value;
        }
      }

      for (final entry in source.entries) {
        final result = _findValueContaining(entry.value, fragments);
        if (result != null) return result;
      }
    } else if (source is List) {
      for (final item in source) {
        final result = _findValueContaining(item, fragments);
        if (result != null) return result;
      }
    }

    return null;
  }

  double _normalizePercentage(double value) {
    if (value > 0 && value <= 1) return value * 100;

    return value.clamp(0, 100).toDouble();
  }

  double? _extractPercentage(dynamic source) {
    final value = _findValueContaining(source, [
      'utilization',
      'usage',
      'load',
      'percent',
    ]);

    final result = _optionalNumber(value);

    if (result == null) return null;

    return _normalizePercentage(result);
  }

  double? _memoryValueInMb(dynamic value) {
    if (value == null) return null;

    final number = _optionalNumber(value);
    if (number == null) return null;

    if (value is String) {
      final lower = value.toLowerCase();

      if (lower.contains('gb')) return number * 1024;
      if (lower.contains('kb')) return number / 1024;

      if (lower.contains('byte') || lower.contains(' b')) {
        return number / (1024 * 1024);
      }
    }

    return number;
  }

  double? _storageValueInGb(dynamic source, List<String> keys) {
    final value = _findValue(source, keys);
    if (value == null) return null;

    final number = _optionalNumber(value);
    if (number == null) return null;

    if (value is String) {
      final lower = value.toLowerCase();

      if (lower.contains('tb')) return number * 1024;
      if (lower.contains('gb')) return number;
      if (lower.contains('mb')) return number / 1024;
      if (lower.contains('kb')) return number / (1024 * 1024);

      if (lower.contains('byte') || lower.contains(' b')) {
        return number / (1024 * 1024 * 1024);
      }
    }

    final normalizedKeys = keys.map(_normalizeKey).toList();

    if (normalizedKeys.any(
      (key) => key.contains('bytes') || key.endsWith('byte'),
    )) {
      return number / (1024 * 1024 * 1024);
    }

    if (number > 1024 * 1024) {
      return number / (1024 * 1024 * 1024);
    }

    return number;
  }

  List<double> _appendHistory(List<double> history, double value) {
    final result = [...history, value];

    if (result.length > _maximumHistory) {
      result.removeRange(0, result.length - _maximumHistory);
    }

    return result;
  }

  List<double> _visibleHistory(List<double> history) {
    if (history.length <= _historyLimit) return history;

    return history.sublist(history.length - _historyLimit);
  }

  String formatPercentage(double? value) {
    if (value == null || !value.isFinite) return 'N/A';

    return '${value.toStringAsFixed(1)}%';
  }

  String formatMemoryMb(double value) {
    if (!value.isFinite || value <= 0) {
      return value == 0 ? '0.00 GB' : 'N/A';
    }

    return '${(value / 1024).toStringAsFixed(2)} GB';
  }

  String formatGb(double? value) {
    if (value == null || !value.isFinite) return 'N/A';

    return '${value.toStringAsFixed(2)} GB';
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
