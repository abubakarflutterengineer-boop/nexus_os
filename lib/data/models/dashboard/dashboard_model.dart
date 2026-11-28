import 'package:flutter/material.dart';

class LogicalProcessorInfo {
  final int index;
  final String name;
  final double usage;
  final double interruptPercent;
  final double dpcPercent;
  final double interruptsPerSecond;
  final double dpcsPerSecond;

  const LogicalProcessorInfo({
    required this.index,
    required this.name,
    required this.usage,
    required this.interruptPercent,
    required this.dpcPercent,
    required this.interruptsPerSecond,
    required this.dpcsPerSecond,
  });
}

class ProcessInfo {
  final String name;
  final int pid;
  final double cpu;
  final double memoryMb;

  const ProcessInfo({
    required this.name,
    required this.pid,
    required this.cpu,
    required this.memoryMb,
  });
}

class DriveInfo {
  final String name;
  final double totalBytes;
  final double usedBytes;
  final double freeBytes;
  final double usedPercent;

  const DriveInfo({
    required this.name,
    required this.totalBytes,
    required this.usedBytes,
    required this.freeBytes,
    required this.usedPercent,
  });
}

class MetricData {
  final String title;
  final String value;
  final String description;
  final Color color;
  final double progress;
  final String? indicatorText;

  const MetricData({
    required this.title,
    required this.value,
    required this.description,
    required this.color,
    this.progress = 0,
    this.indicatorText,
  });
}

class OverviewData {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;
  final List<double> history;
  final double maxValue;

  const OverviewData({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.history,
    required this.maxValue,
  });
}
