import 'movie.dart';

class MoviePage {
  const MoviePage({
    required this.movies,
    required this.page,
    required this.totalPages,
  });
  final List<Movie> movies;
  final int page;
  final int totalPages;
  bool get hasMore => page < totalPages && page < 500;
}
