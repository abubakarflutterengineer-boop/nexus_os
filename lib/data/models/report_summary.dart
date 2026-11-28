import 'package:material_ui/material_ui.dart';

class ReportSummary {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const ReportSummary({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}
