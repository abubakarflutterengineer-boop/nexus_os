import 'process_model.dart';

class ProcessMetric {
  final ProcessModel process;
  final int completion;
  final int turnaround;
  final int waiting;
  final int response;

  const ProcessMetric({
    required this.process,
    required this.completion,
    required this.turnaround,
    required this.waiting,
    required this.response,
  });
}
