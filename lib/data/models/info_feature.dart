import 'package:flutter/material.dart';

class InfoFeature {
  final String number;
  final String title;
  final String description;
  final IconData icon;
  final Color accent;

  const InfoFeature({
    required this.number,
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
  });
}

const List<InfoFeature> infoFeatures = [
  InfoFeature(
    number: '01',
    title: 'Dashboard',
    description: 'A central overview of your system resources and activity.',
    icon: Icons.dashboard_rounded,
    accent: Color(0xFF91B5A3),
  ),
  InfoFeature(
    number: '02',
    title: 'Performance',
    description: 'Monitor resource usage and observe system performance.',
    icon: Icons.speed_rounded,
    accent: Color(0xFF91A9B8),
  ),
  InfoFeature(
    number: '03',
    title: 'Processor',
    description: 'Explore CPU activity, logical processors and usage.',
    icon: Icons.memory_rounded,
    accent: Color(0xFFC2A17A),
  ),
  InfoFeature(
    number: '04',
    title: 'Storage',
    description: 'Inspect drives, folders, files and disk space.',
    icon: Icons.storage_rounded,
    accent: Color(0xFFA69BB9),
  ),
  InfoFeature(
    number: '05',
    title: 'GPU Monitor',
    description: 'View graphics activity, memory and engine information.',
    icon: Icons.developer_board_rounded,
    accent: Color(0xFF91B5A3),
  ),
  InfoFeature(
    number: '06',
    title: 'Processes',
    description: 'Review active processes and their resource consumption.',
    icon: Icons.view_list_rounded,
    accent: Color(0xFFC58E91),
  ),
  InfoFeature(
    number: '07',
    title: 'Reports',
    description: 'Understand system activity through reports and summaries.',
    icon: Icons.analytics_rounded,
    accent: Color(0xFFC2A17A),
  ),
  InfoFeature(
    number: '08',
    title: 'OS Simulator',
    description: 'Experiment with CPU scheduling and process execution.',
    icon: Icons.account_tree_rounded,
    accent: Color(0xFFA69BB9),
  ),
  InfoFeature(
    number: '09',
    title: 'Memory Analysis',
    description: 'Explore memory usage and understand RAM allocation.',
    icon: Icons.tune_rounded,
    accent: Color(0xFF91A9B8),
  ),
];
