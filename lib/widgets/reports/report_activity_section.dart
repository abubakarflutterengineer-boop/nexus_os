import 'package:material_ui/material_ui.dart';
import '../../core/theme/reports_theme.dart';
import '../../core/utils/report_formatters.dart';
import 'report_metric_panel.dart';

class ReportActivitySection extends StatelessWidget {
  final double width;
  final double cpu;
  final double memory;
  final List<double> cpuHistory;
  final List<double> memoryHistory;

  const ReportActivitySection({
    super.key, required this.width, required this.cpu, required this.memory,
    required this.cpuHistory, required this.memoryHistory,
  });

  @override
  Widget build(BuildContext context) {
    final maxMemory = memoryHistory.isEmpty
        ? 1.0
        : (memoryHistory.reduce(reportMax) * 1.2).clamp(1.0, double.infinity).toDouble();
    final first = ReportMetricPanel(
      title: 'CPU Activity', value: '${cpu.toStringAsFixed(1)}%',
      subtitle: 'Combined process CPU estimate', color: ReportsTheme.orange,
      history: cpuHistory, maximum: 100,
    );
    final second = ReportMetricPanel(
      title: 'Process Memory', value: formatReportMemory(memory),
      subtitle: 'Combined process working set', color: ReportsTheme.primary,
      history: memoryHistory, maximum: maxMemory,
    );

    if (width < 760) {
      return Column(children: [
        SizedBox(height: 190, child: first),
        const SizedBox(height: 12),
        SizedBox(height: 190, child: second),
      ]);
    }
    return SizedBox(height: 190, child: Row(children: [
      Expanded(child: first), const SizedBox(width: 12), Expanded(child: second),
    ]));
  }
}
