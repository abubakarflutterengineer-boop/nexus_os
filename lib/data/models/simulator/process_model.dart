class ProcessModel {
  final String id;
  final int arrival;
  final int burst;
  final int priority;

  const ProcessModel({
    required this.id,
    required this.arrival,
    required this.burst,
    required this.priority,
  });
}