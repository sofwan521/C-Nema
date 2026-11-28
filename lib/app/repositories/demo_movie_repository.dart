import '../models/movie.dart';
import '../services/demo_catalog.dart';
import 'movie_repository.dart';
import '../models/movie_page.dart';

class DemoMovieRepository implements MovieRepository {
  @override
  List<Movie> get movies => DemoCatalog.movies;
  @override
  bool get isLive => false;
  @override
  Future<MoviePage> fetchMovies({
    required int category,
    required int page,
    String query = '',
  }) async {
    final entries = movies
        .where(
          (movie) =>
              movie.title.toLowerCase().contains(query.trim().toLowerCase()),
        )
        .toList();
    if (query.trim().isEmpty) {
      if (category == 0) {
        return MoviePage(
          movies: movies.take(3).toList(),
          page: 1,
          totalPages: 1,
        );
      }
      entries.sort(
        (a, b) => category == 1
            ? b.popularity.compareTo(a.popularity)
            : b.tmdbRating.compareTo(a.tmdbRating),
      );
    }
    return MoviePage(movies: entries, page: 1, totalPages: 1);
  }

  @override
  Future<Movie> detail(int id) async =>
      movies.firstWhere((movie) => movie.id == id);
}
