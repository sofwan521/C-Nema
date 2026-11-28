import '../models/movie.dart';
import '../models/movie_page.dart';
import '../services/tmdb_service.dart';
import 'movie_repository.dart';

class TmdbMovieRepository implements MovieRepository {
  TmdbMovieRepository(this.service);
  final TmdbService service;
  final _knownMovies = <int, Movie>{};
  @override
  bool get isLive => true;
  @override
  List<Movie> get movies => _knownMovies.values.toList(growable: false);
  @override
  Future<MoviePage> fetchMovies({
    required int category,
    required int page,
    String query = '',
  }) async {
    final result = await service.fetchMovies(
      category: category,
      page: page,
      query: query,
    );
    for (final movie in result.movies) {
      _knownMovies[movie.id] = movie;
    }
    return result;
  }

  @override
  Future<Movie> detail(int id) async {
    // Always fetch detail, never substitute incomplete list metadata.
    final movie = await service.detail(id);
    _knownMovies[id] = movie;
    return movie;
  }
}
