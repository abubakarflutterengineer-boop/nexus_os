import 'package:material_ui/material_ui.dart';
import '../../data/models/process_report.dart';
import 'report_top_process_panel.dart';

class ReportTopProcessSection extends StatelessWidget {
  final double width;
  final List<ProcessReport> processes;

  const ReportTopProcessSection({
    super.key, required this.width, required this.processes,
  });

  @override
  Widget build(BuildContext context) {
    final cpu = List<ProcessReport>.from(processes)
      ..sort((a, b) => b.cpu.compareTo(a.cpu));
    final memory = List<ProcessReport>.from(processes)
      ..sort((a, b) => b.memory.compareTo(a.memory));
    final cpuPanel = ReportTopProcessPanel(
        title: 'Top CPU Processes', processes: cpu.take(5).toList(), isCpu: true);
    final memoryPanel = ReportTopProcessPanel(
        title: 'Top Memory Processes', processes: memory.take(5).toList(), isCpu: false);

    if (width < 760) {
      return Column(children: [
        cpuPanel, const SizedBox(height: 12), memoryPanel,
      ]);
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: cpuPanel), const SizedBox(width: 12), Expanded(child: memoryPanel),
    ]);
  }
}
