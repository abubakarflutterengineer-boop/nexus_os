class GpuFormatters {
  static double number(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return -1;
  }

  static double clampPercent(double value) {
    if (value < 0) return 0;
    if (value > 100) return 100;

    return value;
  }

  static String percentage(dynamic value) {
    final number = GpuFormatters.number(value);

    if (number < 0) return 'N/A';

    return '${number.toStringAsFixed(1)}%';
  }

  static String memory(dynamic value) {
    final bytes = number(value);

    if (bytes < 0) return 'N/A';

    final gb = bytes / (1024 * 1024 * 1024);

    if (gb >= 1) {
      return '${gb.toStringAsFixed(2)} GB';
    }

    final mb = bytes / (1024 * 1024);

    return '${mb.toStringAsFixed(0)} MB';
  }

  static double memoryPercent(dynamic usedValue, dynamic totalValue) {
    final used = number(usedValue);
    final total = number(totalValue);

    if (used < 0 || total <= 0) return -1;

    return clampPercent((used / total) * 100);
  }
}
