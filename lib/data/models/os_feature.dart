import 'package:material_ui/material_ui.dart';

class OSFeature {
  final IconData icon;
  final String title;
  final String description;

  const OSFeature(this.icon, this.title, this.description);

  static const List<OSFeature> defaults = [
    OSFeature(Icons.speed_rounded, 'CPU Monitoring',
        'Processor performance and utilization'),
    OSFeature(Icons.memory_rounded, 'Memory Monitoring',
        'RAM usage and memory activity'),
    OSFeature(Icons.settings_applications_rounded, 'Process Manager',
        'Running processes and resource usage'),
    OSFeature(Icons.storage_rounded, 'Storage Manager',
        'Drive capacity and storage usage'),
    OSFeature(Icons.analytics_rounded, 'System Analytics',
        'Hardware activity and performance'),
    OSFeature(Icons.dashboard_rounded, 'System Dashboard',
        'Centralized system overview'),
  ];
}
