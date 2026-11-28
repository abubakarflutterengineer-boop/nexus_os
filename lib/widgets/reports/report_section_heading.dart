import 'package:flutter/material.dart';
import 'package:nexus_os/widgets/reports/reports_view_style.dart';

class ReportSectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;

  const ReportSectionHeading({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: ReportViewStyles.text,
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(color: ReportViewStyles.muted, fontSize: 12),
        ),
      ],
    );
  }
}
