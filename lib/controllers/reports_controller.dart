import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../data/models/process_report.dart';

class ReportsController extends ChangeNotifier {
  static const MethodChannel _channel = MethodChannel('nexus_os/processes');

  final List<double> cpuHistory = [];
  final List<double> memoryHistory = [];
  List<ProcessReport> processes = [];
  Timer? _timer;

  bool isLoading = true;
  bool isRefreshing = false;
  String? error;
  String searchQuery = '';
  String sortBy = 'CPU Usage';
  String filter = 'All Processes';
  DateTime? lastUpdated;

  ReportsController() {
    refresh();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => refresh(silent: true));
  }

  Future<void> refresh({bool silent = false}) async {
    if (isRefreshing) return;
    isRefreshing = true;
    if (!silent) isLoading = true;
    error = null;
    notifyListeners();

    try {
      final result = await _channel.invokeMethod<List<dynamic>>('getProcesses');
      final loaded = (result ?? [])
          .whereType<Map>()
          .map((item) => ProcessReport.fromMap(item))
          .toList();
      final cpu = loaded.fold<double>(0, (sum, item) => sum + item.cpu);
      final memory = loaded.fold<double>(0, (sum, item) => sum + item.memory);

      processes = loaded;
      cpuHistory.add(cpu.clamp(0, 100).toDouble());
      memoryHistory.add(memory);
      if (cpuHistory.length > 30) cpuHistory.removeAt(0);
      if (memoryHistory.length > 30) memoryHistory.removeAt(0);
      lastUpdated = DateTime.now();
      isLoading = false;
      isRefreshing = false;
      error = null;
    } on PlatformException catch (e) {
      _fail(e.message ?? 'Unable to retrieve process information.');
    } on MissingPluginException {
      _fail('The Windows process monitoring channel is not available.');
    } catch (e) {
      _fail('Unable to load system reports: $e');
    }
    notifyListeners();
  }

  void _fail(String message) {
    error = message;
    isLoading = false;
    isRefreshing = false;
  }

  void updateSearch(String value) {
    searchQuery = value.trim().toLowerCase();
    notifyListeners();
  }

  void updateFilter(String value) {
    filter = value;
    notifyListeners();
  }

  void updateSort(String value) {
    sortBy = value;
    notifyListeners();
  }

  List<ProcessReport> get filteredProcesses {
    var result = processes.where((p) {
      final matches = p.name.toLowerCase().contains(searchQuery) ||
          p.pid.toString().contains(searchQuery) ||
          p.type.toLowerCase().contains(searchQuery);
      final cpuMatch = filter != 'High CPU' || p.cpu >= 5;
      final memoryMatch = filter != 'High Memory' || p.memory >= 100;
      return matches && cpuMatch && memoryMatch;
    }).toList();

    if (sortBy == 'CPU Usage') {
      result.sort((a, b) => b.cpu.compareTo(a.cpu));
    } else if (sortBy == 'Memory Usage') {
      result.sort((a, b) => b.memory.compareTo(a.memory));
    } else {
      result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }
    return result;
  }

  double get totalCpu => processes
      .fold<double>(0, (sum, p) => sum + p.cpu)
      .clamp(0, 100).toDouble();

  double get totalMemory =>
      processes.fold<double>(0, (sum, p) => sum + p.memory);

  ProcessReport? get highestCpu => _highest((a, b) => a.cpu >= b.cpu);
  ProcessReport? get highestMemory => _highest((a, b) => a.memory >= b.memory);

  ProcessReport? _highest(bool Function(ProcessReport, ProcessReport) compare) {
    if (processes.isEmpty) return null;
    return processes.reduce((a, b) => compare(a, b) ? a : b);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
