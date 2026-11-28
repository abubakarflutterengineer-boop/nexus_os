import 'package:get/get.dart';

import '../controllers/nexus_drawer_controller.dart';

class NexusDrawerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NexusDrawerController>(() => NexusDrawerController());
  }
}
