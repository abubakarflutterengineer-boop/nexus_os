import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/utils/gpu_formatters.dart';

class GpuController extends ChangeNotifier {
  static const MethodChannel _channel = MethodChannel('nexus_os/gpu');

  Timer? _timer;

  Map<String, dynamic> gpu = {};

  final List<double> history = [];

  bool loading = true;
  bool refreshing = false;
  bool disposed = false;

  String? error;
  DateTime? lastUpdated;

  bool get gpuAvailable => gpu['available'] == true;

  bool get utilizationAvailable => gpu['utilizationAvailable'] == true;

  bool get memoryAvailable => gpu['memoryAvailable'] == true;

  double get utilization {
    final value = _normalizeUtilization(gpu['utilization']);

    return value ?? -1;
  }

  double? _normalizeUtilization(dynamic rawValue) {
    final value = GpuFormatters.number(rawValue);

    if (!value.isFinite || value < 0) {
      return null;
    }

    final normalized = value <= 1 ? value * 100 : value;

    if (normalized > 100) {
      return null;
    }

    return normalized.clamp(0.0, 100.0).toDouble();
  }

  String get updatedTime {
    if (lastUpdated == null) return 'Waiting for data';

    final time = lastUpdated!;

    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    final second = time.second.toString().padLeft(2, '0');

    return 'Updated $hour:$minute:$second';
  }

  void start() {
    _loadGpuInfo();

    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _loadGpuInfo());
  }

  Future<void> refresh() async {
    await _loadGpuInfo();
  }

  Future<void> _loadGpuInfo() async {
    if (refreshing || disposed) return;

    refreshing = true;
    notifyListeners();

    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'getGpuInfo',
      );

      if (disposed) return;

      if (result == null) {
        throw PlatformException(
          code: 'EMPTY_RESPONSE',
          message: 'Windows returned an empty GPU response.',
        );
      }

      final normalizedUsage = _normalizeUtilization(result['utilization']);

      gpu = {
        ...result,
        'utilization': normalizedUsage ?? -1,
        'utilizationAvailable':
            result['utilizationAvailable'] == true && normalizedUsage != null,
      };

      error = null;
      lastUpdated = DateTime.now();
      loading = false;

      if (normalizedUsage != null) {
        history.add(normalizedUsage);

        if (history.length > 30) {
          history.removeAt(0);
        }
      }
    } on PlatformException catch (e) {
      if (disposed) return;

      error = e.message ?? e.code;
      loading = false;
    } catch (e) {
      if (disposed) return;

      error = e.toString();
      loading = false;
    } finally {
      refreshing = false;

      if (!disposed) {
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
