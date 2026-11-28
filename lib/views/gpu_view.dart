import 'package:flutter/material.dart';

import '../controllers/gpu_controller.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/gpu_theme.dart';
import '../widgets/gpu/gpu_common.dart';
import '../widgets/gpu/gpu_engine_section.dart';
import '../widgets/gpu/gpu_header.dart';
import '../widgets/gpu/gpu_history_section.dart';
import '../widgets/gpu/gpu_information_section.dart';
import '../widgets/gpu/gpu_memory_section.dart';
import '../widgets/gpu/gpu_overview_section.dart';
import '../widgets/gpu/gpu_status_banner.dart';

class GpuView extends StatefulWidget {
  const GpuView({super.key});

  @override
  State<GpuView> createState() => _GpuViewState();
}

class _GpuViewState extends State<GpuView> {
  late final GpuController controller;

  @override
  void initState() {
    super.initState();

    controller = GpuController();
    controller.addListener(_onControllerUpdate);
    controller.start();
  }

  void _onControllerUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    controller.removeListener(_onControllerUpdate);
    controller.dispose();
    super.dispose();
  }

  Widget _wideDetails() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const GpuSectionHeading(title: 'GPU Engine Activity'),
              GpuEngineSection(controller: controller),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const GpuSectionHeading(title: 'GPU Memory'),
              GpuMemorySection(controller: controller),
              const SizedBox(height: 24),
              const GpuSectionHeading(title: 'Adapter Information'),
              GpuInformationSection(controller: controller),
            ],
          ),
        ),
      ],
    );
  }

  Widget _compactDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const GpuSectionHeading(title: 'GPU Engine Activity'),
        GpuEngineSection(controller: controller),
        const SizedBox(height: 27),
        const GpuSectionHeading(title: 'GPU Memory'),
        GpuMemorySection(controller: controller),
        const SizedBox(height: 27),
        const GpuSectionHeading(title: 'Adapter Information'),
        GpuInformationSection(controller: controller),
      ],
    );
  }

  Widget _buildContent(double width) {
    final wide = width >= 1000;
    final horizontalPadding = width < 500 ? 14.0 : 25.0;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        22,
        horizontalPadding,
        30,
      ),
      children: [
        GpuHeader(
          updatedTime: controller.updatedTime,
          refreshing: controller.refreshing,
          onRefresh: controller.refresh,
        ),
        const SizedBox(height: 22),
        GpuStatusBanner(
          detected: controller.gpuAvailable,
          loading: controller.loading,
          refreshing: controller.refreshing,
          error: controller.error,
        ),
        const SizedBox(height: 25),
        const GpuSectionHeading(
          title: 'GPU Overview',
          subtitle: 'Live graphics and memory utilization',
        ),
        GpuOverviewSection(controller: controller),
        const SizedBox(height: 27),
        const GpuSectionHeading(title: 'Performance History'),
        GpuHistorySection(controller: controller),
        const SizedBox(height: 27),
        if (wide) _wideDetails() else _compactDetails(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: GpuTheme.primary,
          backgroundColor: GpuTheme.panel,
          onRefresh: controller.refresh,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return _buildContent(constraints.maxWidth);
            },
          ),
        ),
      ),
    );
  }
}
