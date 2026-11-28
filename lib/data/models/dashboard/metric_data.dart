import 'package:flutter/material.dart';

class MetricData {
  final String title;
  final String value;
  final String description;
  final Color color;
  final double progress;
  final String indicatorText;

  const MetricData({
    required this.title,
    required this.value,
    required this.description,
    required this.color,
    required this.progress,
    this.indicatorText = '',
  });
}
