import 'package:get/get.dart';
import 'package:flow_drawer/flow_drawer.dart';

class NexusDrawerController extends GetxController {
  late final FlowDrawerController flowController;

  final RxInt selectedIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    flowController = FlowDrawerController();
  }

  void selectItem(int index) {
    selectedIndex.value = index;
  }

  void openDrawer() {
    flowController.open();
  }

  void closeDrawer() {
    flowController.close();
  }

  void toggleDrawer() {
    flowController.toggle();
  }

  @override
  void onClose() {
    flowController.dispose();
    super.onClose();
  }
}
