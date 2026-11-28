import 'package:get/get.dart';
import '../models/movie.dart';
import '../repositories/movie_repository.dart';
import '../services/tmdb_service.dart';
import 'demo_session_controller.dart';

class MovieDetailController extends GetxController {
  MovieDetailController(this.repository, this.session);
  final MovieRepository repository;
  final DemoSessionController session;
  final movie = Rxn<Movie>();
  final loading = false.obs;
  final error = ''.obs;
  int? _selectedId;
  int _generation = 0;
  @override
  void onInit() {
    super.onInit();
    final selected = Get.arguments;
    if (selected is! Movie) return;
    _selectedId = selected.id;
    if (!repository.isLive) {
      movie.value = selected;
      session.remember(selected);
    } else {
      load();
    }
  }

  Future<void> load() async {
    final id = _selectedId;
    if (id == null) return;
    final generation = ++_generation;
    loading.value = true;
    error.value = '';
    movie.value = null;
    try {
      final result = await repository.detail(id);
      if (isClosed || generation != _generation) return;
      if (result.id != id) {
        throw const TmdbException(
          TmdbFailure.invalidData,
          'Movie details do not match your selection.',
        );
      }
      session.remember(result);
      movie.value = result;
    } catch (failure) {
      if (!isClosed && generation == _generation) {
        error.value = failure is TmdbException
            ? failure.message
            : 'Unable to load movie details. Please retry.';
      }
    } finally {
      if (!isClosed && generation == _generation) loading.value = false;
    }
  }

  @override
  void onClose() {
    _generation++;
    super.onClose();
  }
}
