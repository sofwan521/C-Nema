import 'package:get/get.dart';

import '../repositories/demo_movie_repository.dart';
import '../repositories/movie_repository.dart';
import '../controllers/demo_session_controller.dart';
import '../repositories/tmdb_movie_repository.dart';
import '../services/tmdb_config.dart';
import '../services/tmdb_service.dart';
import 'package:http/http.dart' as http;
import '../controllers/auth_controller.dart';
import '../services/supabase_bootstrap.dart';
import '../repositories/personal_data_repository.dart';

class AppBinding extends Bindings {
  AppBinding({
    this.config = const TmdbConfig.fromEnvironment(),
    this.repository,
    this.portfolioDemo = false,
    this.authentication = const SupabaseBootstrap(),
  });
  final bool portfolioDemo;
  final TmdbConfig config;
  final MovieRepository? repository;
  final SupabaseBootstrap authentication;
  @override
  void dependencies() {
    final demo = DemoMovieRepository();
    Get.put(config, permanent: true);
    MovieRepository catalog = repository ?? demo;
    if (repository == null && config.isConfigured) {
      final service = Get.put(
        TmdbService(config: config, client: http.Client()),
        permanent: true,
      );
      catalog = TmdbMovieRepository(service);
    }
    Get.put<MovieRepository>(catalog, permanent: true);

    if (authentication.client != null) {
      Get.put<PersonalDataRepository>(
        SupabasePersonalDataRepository(authentication.client!),
        permanent: true,
      );
    }
    Get.put(
      DemoSessionController(
        demo,
        personalData: Get.isRegistered<PersonalDataRepository>()
            ? Get.find<PersonalDataRepository>()
            : null,
      ),
      permanent: true,
    );
    Get.put(
      AuthController(
        portfolioDemo: portfolioDemo,
        demoSession: Get.find<DemoSessionController>(),
        repository: authentication.repository,
        configurationMessage: authentication.message,
      ),
      permanent: true,
    );
  }
}
