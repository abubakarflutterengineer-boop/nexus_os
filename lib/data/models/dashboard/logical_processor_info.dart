class LogicalProcessorInfo {
  final int index;
  final String name;
  final double usage;
  final double interruptPercent;
  final double dpcPercent;
  final double interruptsPerSecond;
  final double dpcsPerSecond;

  const LogicalProcessorInfo({
    required this.index, required this.name, required this.usage,
    required this.interruptPercent, required this.dpcPercent,
    required this.interruptsPerSecond, required this.dpcsPerSecond,
  });
}
