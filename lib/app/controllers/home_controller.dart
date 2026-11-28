import 'dart:async';
import 'package:get/get.dart';
import '../models/movie.dart';
import '../repositories/movie_repository.dart';
import '../services/tmdb_service.dart';

class HomeController extends GetxController {
  HomeController(this.repository);
  final MovieRepository repository;
  final query = ''.obs;
  final category = 0.obs;
  final items = <Movie>[].obs;
  final loading = false.obs;
  final loadingMore = false.obs;
  final error = ''.obs;
  final moreError = ''.obs;
  final hasMore = false.obs;
  static const categories = ['Trending', 'Popular', 'Top Rated'];
  Timer? _debounce;
  Worker? _queryWorker;
  Worker? _categoryWorker;
  int _generation = 0;
  int _page = 0;
  @override
  void onInit() {
    super.onInit();
    if (!repository.isLive) return;
    _queryWorker = ever(query, (_) {
      _debounce?.cancel();
      final generation = _reset();
      _debounce = Timer(
        const Duration(milliseconds: 400),
        () => _fetch(generation: generation),
      );
    });
    _categoryWorker = ever(category, (_) => reload());
    reload();
  }

  int _reset() {
    _generation++;
    _page = 0;
    items.clear();
    error.value = '';
    moreError.value = '';
    hasMore.value = false;
    loadingMore.value = false;
    loading.value = true;
    return _generation;
  }

  Future<void> reload() async {
    if (!repository.isLive) return;
    _debounce?.cancel();
    await _fetch(generation: _reset());
  }

  Future<void> loadMore() async {
    if (loading.value || loadingMore.value || !hasMore.value) return;
    loadingMore.value = true;
    moreError.value = '';
    await _fetch(generation: _generation, append: true);
  }

  Future<void> _fetch({required int generation, bool append = false}) async {
    if (isClosed || generation != _generation) return;
    final next = append ? _page + 1 : 1;
    try {
      final result = await repository.fetchMovies(
        category: category.value,
        page: next,
        query: query.value.trim(),
      );
      if (isClosed || generation != _generation) return;
      if (result.page != next) {
        throw const TmdbException(
          TmdbFailure.invalidData,
          'Unexpected movie page. Please retry.',
        );
      }
      final known = <int>{if (append) ...items.map((movie) => movie.id)};
      final unique = result.movies
          .where((movie) => known.add(movie.id))
          .toList();
      if (append) {
        items.addAll(unique);
      } else {
        items.assignAll(unique);
      }
      _page = result.page;
      hasMore.value = result.hasMore;
    } catch (failure) {
      if (isClosed || generation != _generation) return;
      final message = failure is TmdbException
          ? failure.message
          : 'Unable to load movies. Please retry.';
      if (append) {
        moreError.value = message;
      } else {
        error.value = message;
      }
    } finally {
      if (!isClosed && generation == _generation) {
        loading.value = false;
        loadingMore.value = false;
      }
    }
  }

  List<Movie> get visibleMovies {
    if (repository.isLive) return items.toList(growable: false);
    final term = query.value.trim().toLowerCase();
    if (term.isNotEmpty) {
      return repository.movies
          .where((movie) => movie.title.toLowerCase().contains(term))
          .toList();
    }
    if (category.value == 0) return repository.movies.take(3).toList();
    final movies = repository.movies.toList();
    movies.sort(
      (a, b) => category.value == 1
          ? b.popularity.compareTo(a.popularity)
          : b.tmdbRating.compareTo(a.tmdbRating),
    );
    return movies;
  }

  @override
  void onClose() {
    _generation++;
    _debounce?.cancel();
    _queryWorker?.dispose();
    _categoryWorker?.dispose();
    super.onClose();
  }
}
