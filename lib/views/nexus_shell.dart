import 'package:material_ui/material_ui.dart';
import 'package:nexus_os/core/constants/app_colors.dart';

import 'package:nexus_os/views/dashboard_view.dart';
import 'package:nexus_os/views/gpu_view.dart';
import 'package:nexus_os/views/info_view.dart';
import 'package:nexus_os/views/performance_view.dart';
import 'package:nexus_os/views/processes_view.dart';
import 'package:nexus_os/views/reports_view.dart';
import 'package:nexus_os/views/simulator_view.dart';
import 'package:nexus_os/views/storage_view.dart';

import '../../widgets/nexus_drawer.dart';

class NexusShell extends StatefulWidget {
  const NexusShell({super.key});

  @override
  State<NexusShell> createState() => _NexusShellState();
}

class _NexusShellState extends State<NexusShell> {

  int selectedIndex = 0;

  late final List<NexusDrawerItem> drawerItems = [
    const NexusDrawerItem(
      title: 'Dashboard',
      icon: Icons.dashboard_rounded,
      route: '/dashboard',
    ),
    const NexusDrawerItem(
      title: 'Performance',
      icon: Icons.speed_rounded,
      route: '/performance',
    ),
    const NexusDrawerItem(
      title: 'Processes',
      icon: Icons.account_tree_rounded,
      route: '/processes',
    ),
    const NexusDrawerItem(
      title: 'Storage',
      icon: Icons.storage_rounded,
      route: '/storage',
    ),
    const NexusDrawerItem(
      title: 'GPU Monitor',
      icon: Icons.memory_rounded,
      route: '/gpu',
    ),
    const NexusDrawerItem(
      title: 'OS Simulator',
      icon: Icons.desktop_windows_rounded,
      route: '/simulator',
    ),
    const NexusDrawerItem(
      title: 'Reports',
      icon: Icons.analytics_rounded,
      route: '/reports',
    ),
    const NexusDrawerItem(
      title: 'Info',
      icon: Icons.info_outline_rounded,
      route: '/info',
    ),
  ];

  late final List<Widget Function()> _screenBuilders = [
    () => const DashboardView(),
    () => const PerformanceView(),
    () => const ProcessesView(),
    () => const StorageView(),
    () => const GpuView(),
    () => const SimulatorView(),
    () => const ReportsView(),
    () => const InfoView(),
  ];

  late final List<Widget?> _screenCache = List<Widget?>.filled(
    _screenBuilders.length,
    null,
  );

  @override
  void initState() {
    super.initState();
    _screenCache[0] = _screenBuilders[0]();
  }

  void changeScreen(int index, NexusDrawerItem item) {
    if (index < 0 ||
        index >= _screenBuilders.length ||
        index == selectedIndex) {
      return;
    }

    setState(() {
      _screenCache[index] ??= _screenBuilders[index]();
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBarColor,
      body: Row(
        children: [
          NexusDrawer(
            items: drawerItems,
            selectedIndex: selectedIndex,
            onItemSelected: changeScreen,
          ),
          Expanded(
            child: ColoredBox(
              color: AppColors.background,
              child: IndexedStack(
                index: selectedIndex,
                children: List<Widget>.generate(
                  _screenCache.length,
                  (index) => _screenCache[index] ?? const SizedBox.shrink(),
                  growable: false,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
