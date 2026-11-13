import 'package:get/get.dart';

import '../models/movie.dart';
import '../repositories/movie_repository.dart';

class HomeController extends GetxController {
  HomeController(this.repository);
  final MovieRepository repository;
  final query = ''.obs;
  final category = 0.obs;
  static const categories = ['Trending', 'Populer', 'Rating Tinggi'];

  List<Movie> get visibleMovies {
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
}
