import 'dart:async';

import 'package:get/get.dart';
import 'package:nexus_os/data/models/process_model.dart';
import 'package:nexus_os/data/services/process_service.dart';

class ProcessController extends GetxController {
  final ProcessService _service = ProcessService();

  final RxList<ProcessInfo> processes = <ProcessInfo>[].obs;

  final RxBool isLoading = true.obs;
  final RxBool isRefreshing = false.obs;

  final RxString searchQuery = ''.obs;
  final RxString selectedFilter = 'All'.obs;
  final RxString sortBy = 'Memory'.obs;

  final RxnInt selectedProcessId = RxnInt();

  Timer? _refreshTimer;

  @override
  void onInit() {
    super.onInit();

    refreshProcesses();

    _refreshTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => refreshProcesses(),
    );
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    super.onClose();
  }

  ProcessInfo? get selectedProcess {
    final id = selectedProcessId.value;

    if (id == null) {
      return null;
    }

    for (final process in processes) {
      if (process.pid == id) {
        return process;
      }
    }

    return null;
  }

  List<ProcessInfo> get filteredProcesses {
    final query = searchQuery.value.trim().toLowerCase();

    final result = processes.where((process) {
      final matchesSearch =
          process.name.toLowerCase().contains(query) ||
          process.pid.toString().contains(query);

      final matchesFilter =
          selectedFilter.value == 'All' || process.type == selectedFilter.value;

      return matchesSearch && matchesFilter;
    }).toList();

    if (sortBy.value == 'Memory') {
      result.sort((a, b) => b.memory.compareTo(a.memory));
    } else if (sortBy.value == 'CPU') {
      result.sort((a, b) => b.cpu.compareTo(a.cpu));
    } else {
      result.sort((a, b) => a.name.compareTo(b.name));
    }

    return result;
  }

  double get totalCpu {
    return processes
        .fold(0.0, (total, process) => total + process.cpu)
        .clamp(0.0, 100.0);
  }

  double get totalMemory {
    return processes.fold(0.0, (total, process) => total + process.memory);
  }

  int get applicationCount {
    return processes.where((p) => p.type == 'App').length;
  }

  int get backgroundCount {
    return processes.where((p) => p.type == 'Background').length;
  }

  Future<void> refreshProcesses() async {
    if (isRefreshing.value) {
      return;
    }

    isRefreshing.value = true;

    try {
      final result = await _service.getProcesses();

      processes.assignAll(result);

      if (selectedProcessId.value != null &&
          !processes.any((p) => p.pid == selectedProcessId.value)) {
        selectedProcessId.value = null;
      }
    } catch (error) {
      Get.snackbar(
        'Process Monitor',
        'Unable to retrieve Windows processes: $error',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isRefreshing.value = false;
      isLoading.value = false;
    }
  }

  void selectProcess(ProcessInfo process) {
    selectedProcessId.value = process.pid;
  }

  void updateSearch(String value) {
    searchQuery.value = value;
  }

  void updateFilter(String value) {
    selectedFilter.value = value;
  }

  void updateSort(String value) {
    sortBy.value = value;
  }

  Future<void> terminateProcess(ProcessInfo process) async {
    if (process.pid <= 4) {
      Get.snackbar(
        'Protected Process',
        'This Windows system process cannot be terminated here.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      final result = await _service.endProcess(
        pid: process.pid,
        name: process.name,
      );

      final success = result['success'] == true;
      final message = result['message']?.toString() ?? 'Unknown response';

      Get.snackbar(
        success ? 'Process Ended' : 'Unable to End Process',
        message,
        snackPosition: SnackPosition.BOTTOM,
      );

      if (success) {
        if (selectedProcessId.value == process.pid) {
          selectedProcessId.value = null;
        }

        await Future.delayed(const Duration(milliseconds: 500));

        await refreshProcesses();
      }
    } catch (error) {
      Get.snackbar(
        'Process Error',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
