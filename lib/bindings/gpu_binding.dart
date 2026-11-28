import 'package:get/get.dart';

import '../controllers/gpu_controller.dart';

class GpuBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GpuController>(() => GpuController());
  }
}
