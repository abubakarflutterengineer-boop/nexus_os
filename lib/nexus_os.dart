import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import 'package:nexus_os/core/routes/app_routes.dart';
import 'package:nexus_os/core/routes/app_pages.dart';

class NexusOs extends StatelessWidget {
  const NexusOs({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Nexus OS',
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 200),
    );
  }
}
