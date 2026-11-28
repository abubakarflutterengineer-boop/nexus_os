import 'package:flutter/material.dart';

import '../../controllers/dashboard_controller.dart';
import '../../data/models/dashboard/dashboard_formatters.dart';
import 'dashboard_header.dart';
import 'dashboard_tabs.dart';
import 'dashboard_overview_builder.dart';
import 'dashboard_section_builder.dart';
import 'dashboard_footer.dart';

class DashboardContent extends StatelessWidget {
  final DashboardController controller;

  const DashboardContent({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 36)
                .clamp(0.0, double.infinity)
                .toDouble();

            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DashboardHeader(
                    selectedRange: controller.selectedRange,
                    lastUpdated: controller.lastUpdated,
                    loading: controller.loading,
                    onRangeChanged: controller.setSelectedRange,
                    onRefresh: controller.refresh,
                  ),
                  const SizedBox(height: 20),
                  DashboardOverviewBuilder.build(
                    controller: controller,
                    width: width,
                  ),
                  const SizedBox(height: 22),
                  DashboardSectionBuilder.buildProcessors(controller),
                  const SizedBox(height: 22),
                  DashboardTabs(
                    selectedTab: controller.selectedTab,
                    onChanged: controller.setSelectedTab,
                  ),
                  const SizedBox(height: 16),
                  DashboardSectionBuilder.buildSelectedSection(
                    controller: controller,
                    width: width,
                  ),
                  const SizedBox(height: 18),
                  DashboardSectionBuilder.buildProcesses(controller),
                  const SizedBox(height: 18),
                  DashboardFooter(
                    lastUpdated: DashboardFormatters.clock(
                      controller.lastUpdated,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
