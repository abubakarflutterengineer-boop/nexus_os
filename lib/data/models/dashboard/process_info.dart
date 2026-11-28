class ProcessInfo {
  final String name;
  final int pid;
  final double cpu;
  final double memoryMb;

  const ProcessInfo({
    required this.name, required this.pid,
    required this.cpu, required this.memoryMb,
  });
}
