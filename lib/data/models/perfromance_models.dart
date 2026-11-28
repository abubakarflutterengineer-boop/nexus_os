import 'package:flutter/material.dart';

class PerformanceSummaryData {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final double progress;

  const PerformanceSummaryData({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.progress,
  });
}

class PerformanceDetailData {
  final String label;
  final String value;

  const PerformanceDetailData(this.label, this.value);
}
