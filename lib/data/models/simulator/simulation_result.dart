import 'gant_slice.dart';
import 'process_metric.dart';

class SimulationResult {
  final List<GanttSlice> slices;
  final List<ProcessMetric> metrics;
  final double averageWaiting;
  final double averageTurnaround;
  final double averageResponse;
  final int totalBurst;
  final int totalTime;
  final double utilization;

  const SimulationResult({
    required this.slices,
    required this.metrics,
    required this.averageWaiting,
    required this.averageTurnaround,
    required this.averageResponse,
    required this.totalBurst,
    required this.totalTime,
    required this.utilization,
  });

  int get idleTime => totalTime - totalBurst;
}
