String formatReportMemory(double value) {
  if (value >= 1024) return '${(value / 1024).toStringAsFixed(2)} GB';
  return '${value.toStringAsFixed(1)} MB';
}

String formatReportTime(DateTime? value) {
  if (value == null) return 'Not available';
  final h = value.hour.toString().padLeft(2, '0');
  final m = value.minute.toString().padLeft(2, '0');
  final s = value.second.toString().padLeft(2, '0');
  return '$h:$m:$s';
}

String reportCsvValue(String value) => '"${value.replaceAll('"', '""')}"';

double reportMax(double a, double b) => a > b ? a : b;
