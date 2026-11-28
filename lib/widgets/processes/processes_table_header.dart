import 'package:flutter/material.dart';

import '../../core/theme/process_theme.dart';

class ProcessTableHeader extends StatelessWidget {
  const ProcessTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ProcessesTheme.card,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      child: const Row(
        children: [
          Expanded(
            flex: 5,
            child: Text('PROCESS', style: ProcessesTheme.tableHeaderStyle),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'PID',
              textAlign: TextAlign.end,
              style: ProcessesTheme.tableHeaderStyle,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'CPU',
              textAlign: TextAlign.end,
              style: ProcessesTheme.tableHeaderStyle,
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              'MEMORY',
              textAlign: TextAlign.end,
              style: ProcessesTheme.tableHeaderStyle,
            ),
          ),
        ],
      ),
    );
  }
}
