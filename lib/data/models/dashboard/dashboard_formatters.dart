class DashboardFormatters {
  static String memory(double mb) {
    if (mb >= 1024) {
      return '${(mb / 1024).toStringAsFixed(2)} GB';
    }
    return '${mb.toStringAsFixed(1)} MB';
  }

  static String bytes(double value) {
    if (value >= 1099511627776) {
      return '${(value / 1099511627776).toStringAsFixed(2)} TB';
    }
    if (value >= 1073741824) {
      return '${(value / 1073741824).toStringAsFixed(2)} GB';
    }
    if (value >= 1048576) {
      return '${(value / 1048576).toStringAsFixed(2)} MB';
    }
    if (value >= 1024) {
      return '${(value / 1024).toStringAsFixed(2)} KB';
    }
    return '${value.toStringAsFixed(0)} B';
  }

  static String rate(double value) {
    return value < 0 ? 'Unavailable' : '${bytes(value)}/s';
  }

  static String clock(DateTime? date) {
    if (date == null) return 'Waiting for data';

    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}:'
        '${date.second.toString().padLeft(2, '0')}';
  }
}
