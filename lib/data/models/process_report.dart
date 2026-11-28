class ProcessReport {
  final String name;
  final int pid;
  final String type;
  final double cpu;
  final double memory;
  final String status;

  const ProcessReport({
    required this.name,
    required this.pid,
    required this.type,
    required this.cpu,
    required this.memory,
    required this.status,
  });

  factory ProcessReport.fromMap(Map<dynamic, dynamic> map) {
    return ProcessReport(
      name: map['name']?.toString() ?? 'Unknown',
      pid: _toInt(map['pid']),
      type: map['type']?.toString() ?? 'Process',
      cpu: _toDouble(map['cpu']),
      memory: _toDouble(map['memory']),
      status: map['status']?.toString() ?? 'Unknown',
    );
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
