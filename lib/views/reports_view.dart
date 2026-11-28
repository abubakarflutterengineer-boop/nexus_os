import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/reports_controller.dart';
import '../core/theme/reports_theme.dart';
import '../core/utils/report_formatters.dart';
import '../widgets/reports/report_action_button.dart';
import '../widgets/reports/report_activity_section.dart';
import '../widgets/reports/report_error_panel.dart';
import '../widgets/reports/report_process_live_section.dart';
import '../widgets/reports/report_section_heading.dart';
import '../widgets/reports/report_system_materic.dart';
import '../widgets/reports/report_top_process_section.dart';
import '../widgets/reports/reports_footer.dart';
import '../widgets/reports/reports_header.dart';

class ReportsView extends StatefulWidget {
  const ReportsView({super.key});

  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView> {
  static const MethodChannel _systemChannel = MethodChannel('nexus_os/system');

  late final ReportsController _controller;

  final TextEditingController _searchController = TextEditingController();

  Timer? _systemTimer;

  double? _systemCpu;
  double? _ramUsage;
  double? _usedRamMb;
  double? _totalRamMb;

  bool _systemRequestInProgress = false;

  @override
  void initState() {
    super.initState();

    _controller = ReportsController();

    _loadSystemInfo();

    _systemTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _loadSystemInfo(),
    );
  }

  @override
  void dispose() {
    _systemTimer?.cancel();
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  Future<void> _loadSystemInfo() async {
    if (_systemRequestInProgress) return;

    _systemRequestInProgress = true;

    try {
      final result = await _systemChannel.invokeMethod<dynamic>(
        'getSystemInfo',
      );

      if (!mounted || result is! Map) return;

      final data = Map<String, dynamic>.from(result);

      final cpu = _toDouble(data['totalCpuUsage'] ?? data['cpuUsage']);

      final usedRam = _toDouble(data['usedRamMb']);
      final totalRam = _toDouble(data['totalRamMb']);

      double? ramPercent = _toDouble(data['ramUsage']);

      if (ramPercent == null &&
          usedRam != null &&
          totalRam != null &&
          totalRam > 0) {
        ramPercent = (usedRam / totalRam) * 100;
      }

      setState(() {
        _systemCpu = cpu?.clamp(0.0, 100.0).toDouble();
        _ramUsage = ramPercent?.clamp(0.0, 100.0).toDouble();
        _usedRamMb = usedRam;
        _totalRamMb = totalRam;
      });
    } catch (_) {
      if (!mounted) return;
    } finally {
      _systemRequestInProgress = false;
    }
  }

  Future<void> _exportReport() async {
    if (_controller.processes.isEmpty) return;

    final buffer = StringBuffer()
      ..writeln(
        'Process Name,Process ID,Type,CPU Usage (%),Memory (MB),Status',
      );

    for (final process in _controller.filteredProcesses) {
      buffer.writeln(
        [
          reportCsvValue(process.name),
          process.pid,
          reportCsvValue(process.type),
          process.cpu.toStringAsFixed(2),
          process.memory.toStringAsFixed(2),
          reportCsvValue(process.status),
        ].join(','),
      );
    }

    try {
      await Clipboard.setData(ClipboardData(text: buffer.toString()));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Process report copied as CSV.'),
          backgroundColor: Color(0xFF263B38),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to copy the report.')),
      );
    }
  }

  void _updateSearch(String value) {
    _controller.updateSearch(value);

    if (mounted) {
      setState(() {});
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _controller.updateSearch('');

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ReportsTheme.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            if (_controller.isLoading) {
              return _buildLoading();
            }

            return _buildContent();
          },
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                color: ReportsTheme.primary,
                strokeWidth: 2.5,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Generating system report...',
              textAlign: TextAlign.center,
              style: TextStyle(color: ReportsTheme.muted, fontSize: 13),
            ),
            if (_controller.error != null) ...[
              const SizedBox(height: 14),
              Text(
                _controller.error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: ReportsTheme.red, fontSize: 12),
              ),
              const SizedBox(height: 14),
              ReportActionButton(
                label: 'Try Again',
                icon: Icons.refresh,
                onPressed: _controller.refresh,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final controller = _controller;

        final horizontalPadding = constraints.maxWidth < 600
            ? 14.0
            : constraints.maxWidth < 1000
            ? 20.0
            : 28.0;

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ReportsHeader(
                    refreshing: controller.isRefreshing,
                    onRefresh: controller.refresh,
                    onExport: controller.processes.isEmpty
                        ? null
                        : _exportReport,
                  ),
                  const SizedBox(height: 26),
                  if (controller.error != null) ...[
                    ReportErrorPanel(
                      message: controller.error!,
                      onRetry: controller.refresh,
                    ),
                    const SizedBox(height: 20),
                  ],
                  const ReportSectionHeading(
                    title: 'System Overview',
                    subtitle: 'Live process, CPU and memory statistics',
                  ),
                  const SizedBox(height: 16),
                  ReportSystemMetrics(
                    processCount: controller.processes.length,
                    systemCpu: _systemCpu,
                    ramUsage: _ramUsage,
                    usedRamMb: _usedRamMb,
                    totalRamMb: _totalRamMb,
                    width: constraints.maxWidth,
                  ),
                  const SizedBox(height: 26),
                  ReportActivitySection(
                    width: constraints.maxWidth,
                    cpu: controller.totalCpu,
                    memory: controller.totalMemory,
                    cpuHistory: controller.cpuHistory,
                    memoryHistory: controller.memoryHistory,
                  ),
                  const SizedBox(height: 22),
                  ReportTopProcessSection(
                    width: constraints.maxWidth,
                    processes: controller.processes,
                  ),
                  const SizedBox(height: 26),
                  ReportLiveProcessSection(
                    processes: controller.filteredProcesses,
                    totalProcesses: controller.processes.length,
                    searchController: _searchController,
                    onSearchChanged: _updateSearch,
                    onClearSearch: _clearSearch,
                  ),
                  const SizedBox(height: 24),
                  ReportsFooter(lastUpdated: controller.lastUpdated),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
