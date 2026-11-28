class DriveInfo {
  final String name;
  final double totalBytes;
  final double usedBytes;
  final double freeBytes;
  final double usedPercent;

  const DriveInfo({
    required this.name, required this.totalBytes,
    required this.usedBytes, required this.freeBytes,
    required this.usedPercent,
  });
}
