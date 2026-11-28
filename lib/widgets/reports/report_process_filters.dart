import 'package:material_ui/material_ui.dart';
import 'report_dropdown.dart';
import 'report_search_field.dart';

class ReportProcessFilters extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final String filter;
  final String sort;
  final ValueChanged<String> onFilter;
  final ValueChanged<String> onSort;

  const ReportProcessFilters({
    super.key, required this.searchController, required this.onSearch,
    required this.filter, required this.sort,
    required this.onFilter, required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 8, runSpacing: 8, children: [
      ReportSearchField(controller: searchController, onChanged: onSearch),
      ReportDropdown(value: filter,
        items: const ['All Processes', 'High CPU', 'High Memory'],
        onChanged: onFilter),
      ReportDropdown(value: sort,
        items: const ['CPU Usage', 'Memory Usage', 'Name'],
        onChanged: onSort),
    ]);
  }
}
