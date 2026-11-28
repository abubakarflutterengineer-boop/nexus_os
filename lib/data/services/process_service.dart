import 'dart:io';

import 'package:flutter/services.dart';
import 'package:nexus_os/data/models/process_model.dart';

class ProcessService {
  static const MethodChannel _channel = MethodChannel('nexus_os/processes');

  Future<List<ProcessInfo>> getProcesses() async {
    if (!Platform.isWindows) {
      throw UnsupportedError(
        'The native process monitor is currently available on Windows only.',
      );
    }

    final result = await _channel.invokeMethod<List<dynamic>>('getProcesses');

    if (result == null) {
      return [];
    }

    return result.map((item) {
      return ProcessInfo.fromMap(Map<dynamic, dynamic>.from(item as Map));
    }).toList();
  }

  Future<Map<dynamic, dynamic>> endProcess({
    required int pid,
    required String name,
  }) async {
    if (!Platform.isWindows) {
      throw UnsupportedError(
        'Process termination is available on Windows only.',
      );
    }

    final result = await _channel.invokeMethod<Map<dynamic, dynamic>>(
      'endProcess',
      {'pid': pid, 'name': name},
    );

    return result ??
        {'success': false, 'message': 'No response received from Windows.'};
  }
}
