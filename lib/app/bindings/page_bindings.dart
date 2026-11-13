import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../controllers/login_controller.dart';
import '../controllers/shell_controller.dart';
import '../repositories/movie_repository.dart';
import '../controllers/demo_session_controller.dart';
import '../controllers/history_controller.dart';
import '../controllers/review_form_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() =>
      Get.lazyPut(() => LoginController(Get.find<DemoSessionController>()));
}

class ShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(ShellController.new);
    Get.lazyPut(() => HomeController(Get.find<MovieRepository>()));
    Get.lazyPut(() => HistoryController(Get.find<DemoSessionController>()));
  }
}

class ReviewFormBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(
    () => ReviewFormController(Get.find<DemoSessionController>()),
  );
}
