import '../models/movie.dart';

abstract class MovieRepository {
  List<Movie> get movies;
}
