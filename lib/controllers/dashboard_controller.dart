import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nexus_os/data/models/dashboard/drive_info.dart';
import 'package:nexus_os/data/models/dashboard/logical_processor_info.dart';

import '../data/models/dashboard/process_info.dart';

class DashboardController extends ChangeNotifier {
  static const processChannel = MethodChannel('nexus_os/processes');
  static const storageChannel = MethodChannel('nexus_os/storage');
  static const systemChannel = MethodChannel('nexus_os/system');

  static const List<String> ranges = ['30S', '1M', '5M', '15M'];

  final List<double> cpuHistory = [];
  final List<double> memoryHistory = [];
  final List<double> processorCountHistory = [];
  final List<double> processCountHistory = [];
  final Map<int, List<double>> processorHistory = {};

  List<ProcessInfo> processes = [];
  List<DriveInfo> drives = [];
  List<LogicalProcessorInfo> logicalProcessors = [];

  Timer? _timer;
  bool _disposed = false;

  bool loading = true;
  bool refreshing = false;

  String? processError;
  String? storageError;
  String? systemError;

  DateTime? lastUpdated;

  double systemCpuUsage = 0;
  double ramUsage = 0;
  double totalRamMb = 0;
  double usedRamMb = 0;
  double availableRamMb = 0;

  double cacheHitPercent = -1;
  double diskReadBytesPerSecond = -1;
  double diskWriteBytesPerSecond = -1;

  bool cacheCounterAvailable = false;
  bool diskCountersAvailable = false;

  int selectedTab = 0;
  int selectedRange = 1;

  void start() {
    if (_disposed) return;

    _timer?.cancel();
    refresh();

    _timer = Timer.periodic(const Duration(seconds: 2), (_) => refresh());
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  void setSelectedTab(int index) {
    if (_disposed || index < 0 || index > 2) return;
    if (selectedTab == index) return;

    selectedTab = index;
    _notify();
  }

  void setSelectedRange(int index) {
    if (_disposed || index < 0 || index >= ranges.length) return;
    if (selectedRange == index) return;

    selectedRange = index;
    _notify();
  }

  Future<void> refresh() async {
    if (_disposed || refreshing) return;

    refreshing = true;

    try {
      await Future.wait<void>([_loadSystem(), _loadProcesses(), _loadDrives()]);

      if (_disposed) return;

      _sample(cpuHistory, systemCpuUsage);
      _sample(memoryHistory, ramUsage);
      _sample(processorCountHistory, logicalProcessors.length.toDouble());
      _sample(processCountHistory, processes.length.toDouble());

      loading = false;
      lastUpdated = DateTime.now();
    } catch (error) {
      systemError ??= error.toString();
      loading = false;
    } finally {
      refreshing = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed && hasListeners) {
      notifyListeners();
    }
  }

  void _sample(List<double> values, double value) {
    values.add(value);

    if (values.length > 900) {
      values.removeAt(0);
    }
  }

  double _number(Map data, List<String> keys, [double fallback = 0]) {
    for (final key in keys) {
      for (final entry in data.entries) {
        if (entry.key.toString().toLowerCase() != key.toLowerCase()) {
          continue;
        }

        final value = entry.value;
        double? parsed;

        if (value is num) {
          parsed = value.toDouble();
        } else if (value is String) {
          parsed = double.tryParse(value.trim());
        }

        if (parsed != null && parsed.isFinite) {
          return parsed;
        }
      }
    }

    return fallback;
  }

  String _string(Map data, List<String> keys) {
    for (final key in keys) {
      for (final entry in data.entries) {
        if (entry.key.toString().toLowerCase() == key.toLowerCase() &&
            entry.value != null) {
          return entry.value.toString();
        }
      }
    }

    return '';
  }

  bool _hasKey(Map data, String key) {
    return data.keys.any(
      (item) => item.toString().toLowerCase() == key.toLowerCase(),
    );
  }

  List<dynamic> _list(dynamic value, List<String> keys) {
    if (value is List) return value;

    if (value is Map) {
      for (final key in keys) {
        for (final entry in value.entries) {
          if (entry.key.toString().toLowerCase() == key.toLowerCase() &&
              entry.value is List) {
            return entry.value as List;
          }
        }
      }

      for (final item in value.values) {
        if (item is List) return item;
      }
    }

    return [];
  }

  Future<void> _loadSystem() async {
    try {
      final result = await systemChannel.invokeMethod('getSystemInfo');

      if (result is! Map) {
        throw Exception('Invalid system information received.');
      }

      systemCpuUsage = _number(result, [
        'totalCpuUsage',
        'cpuUsage',
        'cpuPercent',
      ]).clamp(0, 100).toDouble();

      ramUsage = _number(result, [
        'ramUsage',
        'memoryUsage',
        'ramPercent',
      ]).clamp(0, 100).toDouble();

      totalRamMb = math
          .max(0, _number(result, ['totalRamMb', 'totalMemoryMb']))
          .toDouble();

      usedRamMb = math
          .max(0, _number(result, ['usedRamMb', 'usedMemoryMb']))
          .toDouble();

      availableRamMb = math
          .max(0, _number(result, ['availableRamMb', 'freeRamMb']))
          .toDouble();

      final parsed = <LogicalProcessorInfo>[];

      final items = _list(result, ['processors', 'logicalProcessors', 'cores']);

      for (final item in items) {
        if (item is! Map) continue;

        final index = _number(item, ['index', 'processorIndex']).toInt();

        final name = _string(item, ['name', 'processorName']);

        parsed.add(
          LogicalProcessorInfo(
            index: index,
            name: name.isEmpty ? 'CPU $index' : name,
            usage: _number(item, [
              'usage',
              'cpuUsage',
              'usagePercent',
            ]).clamp(0, 100).toDouble(),
            interruptPercent: _number(item, [
              'interruptTime',
              'interruptPercent',
            ]),
            dpcPercent: _number(item, ['dpcTime', 'dpcPercent']),
            interruptsPerSecond: _number(item, ['interruptsPerSecond']),
            dpcsPerSecond: _number(item, ['dpcsPerSecond']),
          ),
        );
      }

      parsed.sort((a, b) => a.index.compareTo(b.index));
      logicalProcessors = parsed;

      processorHistory.removeWhere(
        (key, value) => !parsed.any((processor) => processor.index == key),
      );

      for (final processor in parsed) {
        final history = processorHistory.putIfAbsent(
          processor.index,
          () => <double>[],
        );

        _sample(history, processor.usage);
      }

      cacheCounterAvailable = _hasKey(result, 'cacheCopyReadHitPercent');

      cacheHitPercent = cacheCounterAvailable
          ? _number(result, [
              'cacheCopyReadHitPercent',
            ]).clamp(0, 100).toDouble()
          : -1;

      final hasRead =
          _hasKey(result, 'diskReadBytesPerSec') ||
          _hasKey(result, 'diskReadBytesPerSecond');

      final hasWrite =
          _hasKey(result, 'diskWriteBytesPerSec') ||
          _hasKey(result, 'diskWriteBytesPerSecond');

      diskCountersAvailable = hasRead && hasWrite;

      diskReadBytesPerSecond = hasRead
          ? _number(result, ['diskReadBytesPerSec', 'diskReadBytesPerSecond'])
          : -1;

      diskWriteBytesPerSecond = hasWrite
          ? _number(result, ['diskWriteBytesPerSec', 'diskWriteBytesPerSecond'])
          : -1;

      systemError = null;
    } catch (error) {
      systemError = error.toString();
      logicalProcessors = [];
      cacheCounterAvailable = false;
      cacheHitPercent = -1;
      diskCountersAvailable = false;
      diskReadBytesPerSecond = -1;
      diskWriteBytesPerSecond = -1;
    }
  }

  Future<void> _loadProcesses() async {
    try {
      final result = await processChannel.invokeMethod('getProcesses');

      final items = _list(result, ['processes', 'items', 'data', 'results']);

      final parsed = <ProcessInfo>[];

      for (final item in items) {
        if (item is! Map) continue;

        final name = _string(item, ['name', 'processName', 'imageName']);

        final memory = _number(item, [
          'memory',
          'memoryMb',
          'workingSet',
          'workingSetMb',
        ]);

        parsed.add(
          ProcessInfo(
            name: name.isEmpty ? 'Unknown Process' : name,
            pid: _number(item, ['pid', 'processId', 'id']).toInt(),
            cpu: _number(item, [
              'cpu',
              'cpuUsage',
              'cpuPercent',
              'usage',
            ]).clamp(0, 100).toDouble(),
            memoryMb: math.max(0, memory).toDouble(),
          ),
        );
      }

      parsed.sort((a, b) => b.cpu.compareTo(a.cpu));

      processes = parsed;
      processError = null;
    } catch (error) {
      processError = error.toString();
      processes = [];
    }
  }

  Future<void> _loadDrives() async {
    try {
      final result = await storageChannel.invokeMethod('getDrives');

      final items = _list(result, [
        'drives',
        'volumes',
        'disks',
        'items',
        'data',
      ]);

      final parsed = <DriveInfo>[];

      for (final item in items) {
        if (item is! Map) continue;

        final name = _string(item, [
          'name',
          'drive',
          'driveName',
          'letter',
          'path',
          'mountPoint',
        ]);

        final total = _number(item, [
          'totalBytes',
          'totalSize',
          'capacityBytes',
          'total',
        ]);

        final used = _number(item, [
          'usedBytes',
          'usedSpace',
          'usedSize',
          'used',
        ]);

        final free = _number(item, [
          'freeBytes',
          'freeSpace',
          'availableBytes',
          'free',
        ]);

        final percent = _number(item, [
          'usedPercent',
          'usagePercent',
          'usedPercent',
          'percent',
          'percentage',
        ]);

        var finalTotal = math.max(0, total).toDouble();
        var finalUsed = math.max(0, used).toDouble();

        if (finalTotal <= 0 && free > 0 && finalUsed > 0) {
          finalTotal = finalUsed + free;
        }

        if (finalUsed <= 0 && finalTotal > 0 && free > 0) {
          finalUsed = finalTotal - free;
        }

        if (finalTotal <= 0 && percent > 0 && finalUsed > 0) {
          finalTotal = finalUsed / (percent / 100);
        }

        if (finalUsed <= 0 && finalTotal > 0 && percent > 0) {
          finalUsed = finalTotal * (percent / 100);
        }

        final safeUsed = finalUsed.clamp(0, finalTotal).toDouble();

        final usedPercent = finalTotal > 0
            ? (safeUsed / finalTotal * 100).clamp(0, 100).toDouble()
            : percent.clamp(0, 100).toDouble();

        parsed.add(
          DriveInfo(
            name: name.isEmpty ? 'Drive ${parsed.length + 1}' : name,
            totalBytes: finalTotal,
            usedBytes: safeUsed,
            freeBytes: finalTotal > 0
                ? math.max(0, finalTotal - safeUsed).toDouble()
                : math.max(0, free).toDouble(),
            usedPercent: usedPercent,
          ),
        );
      }

      drives = parsed;
      storageError = null;
    } catch (error) {
      storageError = error.toString();
      drives = [];
    }
  }

  int get historyCount {
    return const [15, 30, 150, 450][selectedRange];
  }

  List<double> visible(List<double> values) {
    final count = math.min(historyCount, values.length);

    if (count <= 0) return [];

    return values.sublist(values.length - count);
  }

  double historyMax(List<double> values) {
    if (values.isEmpty) return 1;

    final maximum = values.reduce((a, b) => a > b ? a : b);

    return math.max(1, maximum * 1.15).toDouble();
  }

  double get totalProcessMemory {
    return processes.fold<double>(0, (sum, process) => sum + process.memoryMb);
  }

  double get totalStorageBytes {
    return drives.fold<double>(0, (sum, drive) => sum + drive.totalBytes);
  }

  double get usedStorageBytes {
    return drives.fold<double>(0, (sum, drive) => sum + drive.usedBytes);
  }

  double get totalStorageUsage {
    if (totalStorageBytes <= 0) return -1;

    return (usedStorageBytes / totalStorageBytes * 100)
        .clamp(0, 100)
        .toDouble();
  }

  ProcessInfo? get largestProcess {
    if (processes.isEmpty) return null;

    return processes.reduce((a, b) => a.memoryMb >= b.memoryMb ? a : b);
  }

  ProcessInfo? get highestCpuProcess {
    if (processes.isEmpty) return null;

    return processes.reduce((a, b) => a.cpu >= b.cpu ? a : b);
  }
}
