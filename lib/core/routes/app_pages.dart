import 'package:get/get.dart';

import 'package:nexus_os/bindings/gpu_binding.dart';
import 'package:nexus_os/views/dashboard_view.dart';
import 'package:nexus_os/views/gpu_view.dart';
import 'package:nexus_os/views/info_view.dart';
import 'package:nexus_os/views/nexus_shell.dart';
import 'package:nexus_os/views/performance_view.dart';
import 'package:nexus_os/views/processes_view.dart';
import 'package:nexus_os/views/reports_view.dart';
import 'package:nexus_os/views/simulator_view.dart';
import 'package:nexus_os/views/splash_screen.dart';
import 'package:nexus_os/views/storage_view.dart';

import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: AppRoutes.nexus_shell,
      page: () => const NexusShell(),
      transition: Transition.fade,
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.performance,
      page: () => const PerformanceView(),
      transition: Transition.circularReveal,
    ),
    GetPage(
      name: AppRoutes.processes,
      page: () => const ProcessesView(),
      transition: Transition.cupertino,
    ),
    GetPage(name: AppRoutes.storage, page: () => const StorageView()),
    GetPage(name: AppRoutes.gpu, page: () => GpuView(), binding: GpuBinding()),
    GetPage(name: AppRoutes.simulator, page: () => const SimulatorView()),
    GetPage(name: AppRoutes.reports, page: () => const ReportsView()),
    GetPage(name: AppRoutes.info, page: () => const InfoView()),
  ];
}
