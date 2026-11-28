import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nexus_os/data/models/simulator/gant_slice.dart';

import '../data/models/simulator/algorithm_model.dart';
import '../data/models/simulator/process_metric.dart';
import '../data/models/simulator/process_model.dart';
import '../data/models/simulator/simulation_result.dart';

class SimulatorController extends ChangeNotifier {
  final List<ProcessModel> _processes = [
    const ProcessModel(id: 'P1', arrival: 0, burst: 7, priority: 2),
    const ProcessModel(id: 'P2', arrival: 2, burst: 4, priority: 1),
    const ProcessModel(id: 'P3', arrival: 4, burst: 1, priority: 3),
    const ProcessModel(id: 'P4', arrival: 5, burst: 4, priority: 2),
  ];

  final List<AlgorithmModel> algorithms = const [
    AlgorithmModel(
      name: 'FCFS',
      subtitle: 'First Come First Served',
      description: 'Processes execute in arrival order.',
      icon: Icons.format_list_numbered_rounded,
    ),
    AlgorithmModel(
      name: 'SJF',
      subtitle: 'Shortest Job First',
      description: 'Selects the shortest available job.',
      icon: Icons.bolt_rounded,
    ),
    AlgorithmModel(
      name: 'SRTF',
      subtitle: 'Shortest Remaining Time',
      description: 'Preempts longer jobs when needed.',
      icon: Icons.swap_horiz_rounded,
    ),
    AlgorithmModel(
      name: 'Priority',
      subtitle: 'Priority Scheduling',
      description: 'Executes the highest-priority job first.',
      icon: Icons.low_priority_rounded,
    ),
    AlgorithmModel(
      name: 'Round Robin',
      subtitle: 'Time Sharing',
      description: 'Shares CPU time using a fixed quantum.',
      icon: Icons.autorenew_rounded,
    ),
  ];

  String _algorithm = 'FCFS';
  int _quantum = 2;
  int _nextProcessNumber = 5;
  SimulationResult? _result;

  List<ProcessModel> get processes => List.unmodifiable(_processes);
  String get algorithm => _algorithm;
  int get quantum => _quantum;
  SimulationResult? get result => _result;
  bool get hasResult => _result != null;

  void selectAlgorithm(String name) {
    if (!algorithms.any((item) => item.name == name)) return;

    _algorithm = name;
    _result = null;
    notifyListeners();
  }

  void increaseQuantum() {
    if (_quantum >= 20) return;
    _quantum++;
    _result = null;
    notifyListeners();
  }

  void decreaseQuantum() {
    if (_quantum <= 1) return;
    _quantum--;
    _result = null;
    notifyListeners();
  }

  String? addProcess({
    required int arrival,
    required int burst,
    required int priority,
  }) {
    if (arrival < 0 || burst <= 0 || priority <= 0) {
      return 'Please enter valid process values.';
    }

    _processes.add(
      ProcessModel(
        id: 'P$_nextProcessNumber',
        arrival: arrival,
        burst: burst,
        priority: priority,
      ),
    );

    _nextProcessNumber++;
    _result = null;
    notifyListeners();
    return null;
  }

  void removeProcess(String id) {
    _processes.removeWhere((process) => process.id == id);
    _result = null;
    notifyListeners();
  }

  void loadExample() {
    _processes
      ..clear()
      ..addAll([
        const ProcessModel(id: 'P1', arrival: 0, burst: 7, priority: 2),
        const ProcessModel(id: 'P2', arrival: 2, burst: 4, priority: 1),
        const ProcessModel(id: 'P3', arrival: 4, burst: 1, priority: 3),
        const ProcessModel(id: 'P4', arrival: 5, burst: 4, priority: 2),
      ]);

    _nextProcessNumber = 5;
    _result = null;
    notifyListeners();
  }

  void clearProcesses() {
    _processes.clear();
    _result = null;
    notifyListeners();
  }

  String? runSimulation() {
    if (_processes.isEmpty) {
      return 'Add at least one process before running.';
    }

    _result = _calculateSimulation();
    notifyListeners();
    return null;
  }

  SimulationResult _calculateSimulation() {
    if (_algorithm == 'SRTF') return _runSrtf();
    if (_algorithm == 'Round Robin') return _runRoundRobin();
    return _runNonPreemptive();
  }

  SimulationResult _runNonPreemptive() {
    final pending = List<ProcessModel>.from(_processes);
    final completed = <String, int>{};
    final firstStart = <String, int>{};
    final slices = <GanttSlice>[];

    int time = 0;

    while (pending.isNotEmpty) {
      final ready = pending
          .where((process) => process.arrival <= time)
          .toList();

      if (ready.isEmpty) {
        final nextArrival = pending
            .map((process) => process.arrival)
            .reduce(math.min);

        if (nextArrival > time) {
          _addSlice(slices, GanttSlice('Idle', time, nextArrival));
          time = nextArrival;
        }
        continue;
      }

      ready.sort((a, b) {
        if (_algorithm == 'SJF') {
          final comparison = a.burst.compareTo(b.burst);
          if (comparison != 0) return comparison;
        }

        if (_algorithm == 'Priority') {
          final comparison = a.priority.compareTo(b.priority);
          if (comparison != 0) return comparison;
        }

        final arrivalComparison = a.arrival.compareTo(b.arrival);
        if (arrivalComparison != 0) return arrivalComparison;

        return a.id.compareTo(b.id);
      });

      final selected = ready.first;
      firstStart[selected.id] = time;

      final end = time + selected.burst;

      _addSlice(slices, GanttSlice(selected.id, time, end));

      time = end;
      completed[selected.id] = time;
      pending.remove(selected);
    }

    return _createResult(slices, completed, firstStart);
  }

  SimulationResult _runSrtf() {
    final remaining = <String, int>{
      for (final process in _processes) process.id: process.burst,
    };

    final completed = <String, int>{};
    final firstStart = <String, int>{};
    final slices = <GanttSlice>[];

    int time = 0;

    while (completed.length < _processes.length) {
      final ready = _processes.where((process) {
        return process.arrival <= time && (remaining[process.id] ?? 0) > 0;
      }).toList();

      if (ready.isEmpty) {
        final unfinished = _processes
            .where((process) => (remaining[process.id] ?? 0) > 0)
            .toList();

        if (unfinished.isEmpty) break;

        final nextArrival = unfinished
            .map((process) => process.arrival)
            .reduce(math.min);

        if (nextArrival > time) {
          _addSlice(slices, GanttSlice('Idle', time, nextArrival));
          time = nextArrival;
        }
        continue;
      }

      ready.sort((a, b) {
        final comparison = remaining[a.id]!.compareTo(remaining[b.id]!);
        if (comparison != 0) return comparison;

        final arrivalComparison = a.arrival.compareTo(b.arrival);
        if (arrivalComparison != 0) return arrivalComparison;

        return a.id.compareTo(b.id);
      });

      final selected = ready.first;
      firstStart.putIfAbsent(selected.id, () => time);

      _addSlice(slices, GanttSlice(selected.id, time, time + 1));

      remaining[selected.id] = remaining[selected.id]! - 1;
      time++;

      if (remaining[selected.id] == 0) {
        completed[selected.id] = time;
      }
    }

    return _createResult(slices, completed, firstStart);
  }

  SimulationResult _runRoundRobin() {
    final sorted = List<ProcessModel>.from(_processes)
      ..sort((a, b) {
        final arrivalComparison = a.arrival.compareTo(b.arrival);
        if (arrivalComparison != 0) return arrivalComparison;
        return a.id.compareTo(b.id);
      });

    final remaining = <String, int>{
      for (final process in sorted) process.id: process.burst,
    };

    final completed = <String, int>{};
    final firstStart = <String, int>{};
    final slices = <GanttSlice>[];
    final queue = <ProcessModel>[];

    int time = 0;
    int nextIndex = 0;

    while (completed.length < sorted.length) {
      while (nextIndex < sorted.length && sorted[nextIndex].arrival <= time) {
        queue.add(sorted[nextIndex]);
        nextIndex++;
      }

      if (queue.isEmpty) {
        if (nextIndex >= sorted.length) break;

        final nextArrival = sorted[nextIndex].arrival;

        if (nextArrival > time) {
          _addSlice(slices, GanttSlice('Idle', time, nextArrival));
          time = nextArrival;
        }
        continue;
      }

      final selected = queue.removeAt(0);
      firstStart.putIfAbsent(selected.id, () => time);

      final duration = math.min(_quantum, remaining[selected.id]!);

      _addSlice(slices, GanttSlice(selected.id, time, time + duration));

      time += duration;
      remaining[selected.id] = remaining[selected.id]! - duration;

      while (nextIndex < sorted.length && sorted[nextIndex].arrival <= time) {
        queue.add(sorted[nextIndex]);
        nextIndex++;
      }

      if (remaining[selected.id] == 0) {
        completed[selected.id] = time;
      } else {
        queue.add(selected);
      }
    }

    return _createResult(slices, completed, firstStart);
  }

  void _addSlice(List<GanttSlice> slices, GanttSlice slice) {
    if (slices.isNotEmpty) {
      final previous = slices.last;

      if (previous.processId == slice.processId &&
          previous.end == slice.start) {
        slices[slices.length - 1] = GanttSlice(
          previous.processId,
          previous.start,
          slice.end,
        );
        return;
      }
    }

    slices.add(slice);
  }

  SimulationResult _createResult(
    List<GanttSlice> slices,
    Map<String, int> completed,
    Map<String, int> firstStart,
  ) {
    final metrics = <ProcessMetric>[];

    for (final process in _processes) {
      final completion = completed[process.id] ?? 0;
      final start = firstStart[process.id] ?? process.arrival;
      final turnaround = completion - process.arrival;

      metrics.add(
        ProcessMetric(
          process: process,
          completion: completion,
          turnaround: turnaround,
          waiting: turnaround - process.burst,
          response: start - process.arrival,
        ),
      );
    }

    final totalBurst = _processes.fold<int>(
      0,
      (sum, process) => sum + process.burst,
    );

    final totalTime = slices.isEmpty ? 0 : slices.last.end - slices.first.start;

    final averageWaiting = _average(metrics.map((metric) => metric.waiting));

    final averageTurnaround = _average(
      metrics.map((metric) => metric.turnaround),
    );

    final averageResponse = _average(metrics.map((metric) => metric.response));

    final utilization = totalTime <= 0
        ? 0.0
        : (totalBurst / totalTime).clamp(0.0, 1.0);

    return SimulationResult(
      slices: List.unmodifiable(slices),
      metrics: List.unmodifiable(metrics),
      averageWaiting: averageWaiting,
      averageTurnaround: averageTurnaround,
      averageResponse: averageResponse,
      totalBurst: totalBurst,
      totalTime: totalTime,
      utilization: utilization,
    );
  }

  double _average(Iterable<int> values) {
    final list = values.toList();
    if (list.isEmpty) return 0;
    return list.reduce((a, b) => a + b) / list.length;
  }

  double progress(double value, int total) {
    if (total <= 0) return 0;
    return (value / total).clamp(0.0, 1.0);
  }
}
