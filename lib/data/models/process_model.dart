class ProcessInfo {
  final String name;
  final int pid;
  final String type;
  final double cpu;
  final double memory;
  final String status;
  final String description;

  const ProcessInfo({
    required this.name,
    required this.pid,
    required this.type,
    required this.cpu,
    required this.memory,
    required this.status,
    required this.description,
  });

  factory ProcessInfo.fromMap(Map<dynamic, dynamic> map) {
    return ProcessInfo(
      name: map['name']?.toString() ?? 'Unknown',
      pid: (map['pid'] as num?)?.toInt() ?? 0,
      type: map['type']?.toString() ?? 'Background',
      cpu: (map['cpu'] as num?)?.toDouble() ?? 0.0,
      memory: (map['memory'] as num?)?.toDouble() ?? 0.0,
      status: map['status']?.toString() ?? 'Unknown',
      description: map['description']?.toString() ?? '',
    );
  }
}
