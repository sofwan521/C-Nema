import 'package:get/get.dart';

import '../repositories/demo_movie_repository.dart';
import '../repositories/movie_repository.dart';
import '../controllers/demo_session_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<MovieRepository>(DemoMovieRepository(), permanent: true);
    Get.put(
      DemoSessionController(Get.find<MovieRepository>()),
      permanent: true,
    );
  }
}
