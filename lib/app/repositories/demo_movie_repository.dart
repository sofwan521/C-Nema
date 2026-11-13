import '../models/movie.dart';
import '../services/demo_catalog.dart';
import 'movie_repository.dart';

class DemoMovieRepository implements MovieRepository {
  @override
  List<Movie> get movies => DemoCatalog.movies;
}
