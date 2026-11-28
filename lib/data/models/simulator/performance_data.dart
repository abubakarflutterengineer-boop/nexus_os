import 'package:flutter/material.dart';

class PerformanceData {
  final String title;
  final String value;
  final String subtitle;
  final double progress;
  final Color color;
  final IconData icon;

  const PerformanceData({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.progress,
    required this.color,
    required this.icon,
  });
}
