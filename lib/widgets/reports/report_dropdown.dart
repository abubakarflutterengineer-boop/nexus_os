import 'package:material_ui/material_ui.dart';
import '../../core/theme/reports_theme.dart';

class ReportDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  const ReportDropdown({
    super.key, required this.value, required this.items, required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36, padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(color: ReportsTheme.card,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: ReportsTheme.border)),
      child: DropdownButtonHideUnderline(child: DropdownButton<String>(
        value: value, dropdownColor: ReportsTheme.card,
        icon: const Icon(Icons.keyboard_arrow_down,
            color: ReportsTheme.muted, size: 16),
        style: const TextStyle(color: ReportsTheme.text, fontSize: 10),
        items: items.map((item) =>
          DropdownMenuItem<String>(value: item, child: Text(item))).toList(),
        onChanged: (selected) {
          if (selected != null) onChanged(selected);
        },
      )),
    );
  }
}
