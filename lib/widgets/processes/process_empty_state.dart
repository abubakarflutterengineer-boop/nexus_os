import 'package:flutter/material.dart';

import '../../core/theme/process_theme.dart';

class ProcessEmptyState extends StatelessWidget {
  const ProcessEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            color: ProcessesTheme.subtle,
            size: 30,
          ),
          SizedBox(height: 10),
          Text(
            'No processes found',
            style: TextStyle(
              color: ProcessesTheme.textColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Try changing your search or filter.',
            style: TextStyle(color: ProcessesTheme.muted, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
