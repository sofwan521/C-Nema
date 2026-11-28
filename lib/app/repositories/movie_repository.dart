import '../models/movie.dart';
import '../models/movie_page.dart';

abstract class MovieRepository {
  List<Movie> get movies;
  bool get isLive;
  Future<MoviePage> fetchMovies({
    required int category,
    required int page,
    String query = '',
  });
  Future<Movie> detail(int id);
}
