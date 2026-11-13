import 'package:get/get.dart';

import '../routes/app_routes.dart';
import 'demo_session_controller.dart';

class ShellController extends GetxController {
  final selectedIndex = 0.obs;

  void select(int index) => selectedIndex.value = index;

  void leaveDemo() {
    selectedIndex.value = 0;
    Get.find<DemoSessionController>().reset();
    Get.offAllNamed(AppRoutes.login);
  }
}
