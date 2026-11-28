import 'package:material_ui/material_ui.dart';
import '../../data/models/report_summary.dart';
import 'report_summary_card.dart';

class ReportSummaryGrid extends StatelessWidget {
  final double width;
  final List<ReportSummary> items;

  const ReportSummaryGrid({super.key, required this.width, required this.items});

  @override
  Widget build(BuildContext context) {
    final columns = width > 1100 ? 4 : width > 700 ? 2 : 1;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 116,
      ),
      itemBuilder: (context, index) => ReportSummaryCard(item: items[index]),
    );
  }
}
