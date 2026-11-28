import 'package:material_ui/material_ui.dart';
import '../../core/theme/reports_theme.dart';

class ReportSearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const ReportSearchField({
    super.key, required this.controller, required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 180, height: 36, child: TextField(
      controller: controller, onChanged: onChanged,
      style: const TextStyle(color: ReportsTheme.text, fontSize: 10),
      decoration: InputDecoration(
        hintText: 'Search processes...',
        hintStyle: TextStyle(color: ReportsTheme.muted, fontSize: 10),
        prefixIcon: const Icon(Icons.search, size: 15, color: ReportsTheme.muted),
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        filled: true, fillColor: ReportsTheme.card,
        border: _border(ReportsTheme.border),
        enabledBorder: _border(ReportsTheme.border),
        focusedBorder: _border(ReportsTheme.primary),
      ),
    ));
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: color),
  );
}
