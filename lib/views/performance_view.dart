import 'package:flutter/material.dart';
import 'package:nexus_os/core/constants/app_colors.dart';

import '../controllers/performance_controller.dart';
import '../core/theme/performance_theme.dart';
import '../widgets/performance/performance_header.dart';
import '../widgets/performance/performance_summary.dart';
import '../widgets/performance/performance_resource_panel.dart';
import '../widgets/performance/performance_memory_panel.dart';
import '../widgets/performance/performance_device_panel.dart';
import '../widgets/performance/performance_system_panel.dart';

class PerformanceView extends StatefulWidget {
  const PerformanceView({super.key});

  @override
  State<PerformanceView> createState() => _PerformanceViewState();
}

class _PerformanceViewState extends State<PerformanceView> {
  late final PerformanceController controller;

  @override
  void initState() {
    super.initState();

    controller = PerformanceController();
    controller.start();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Widget _errorBanner() {
    if (controller.systemError.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: PerformanceTheme.error.withValues(alpha: 0.08),
        border: Border.all(
          color: PerformanceTheme.error.withValues(alpha: 0.3),
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              controller.systemError,
              style: const TextStyle(
                color: PerformanceTheme.heading,
                fontSize: 11,
              ),
            ),
          ),
          TextButton(
            onPressed: controller.refreshing
                ? null
                : () => controller.refreshData(manual: true),
            child: const Text(
              'Retry',
              style: TextStyle(color: PerformanceTheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _loadingView() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              color: PerformanceTheme.primary,
              strokeWidth: 2,
            ),
            SizedBox(height: 15),
            Text(
              'Connecting to Windows performance services...',
              textAlign: TextAlign.center,
              style: TextStyle(color: PerformanceTheme.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            if (controller.loading) {
              return _loadingView();
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding = constraints.maxWidth < 600
                    ? 15.0
                    : 24.0;

                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.all(horizontalPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PerformanceHeader(controller: controller),
                      const SizedBox(height: 24),
                      _errorBanner(),
                      const SizedBox(height: 15),
                      PerformanceSummary(controller: controller),
                      const SizedBox(height: 24),
                      const Text(
                        'Resource utilization',
                        style: PerformanceTheme.headingStyle,
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Live CPU and physical memory performance',
                        style: PerformanceTheme.mutedStyle,
                      ),
                      const SizedBox(height: 14),
                      PerformanceResourcePanel(controller: controller),
                      const SizedBox(height: 24),
                      PerformanceMemoryPanel(controller: controller),
                      const SizedBox(height: 24),
                      const Text(
                        'GPU and storage',
                        style: PerformanceTheme.headingStyle,
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Live utilization and capacity from native Windows services',
                        style: PerformanceTheme.mutedStyle,
                      ),
                      const SizedBox(height: 14),
                      PerformanceDevicePanel(controller: controller),
                      const SizedBox(height: 24),
                      PerformanceSystemPanel(controller: controller),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
