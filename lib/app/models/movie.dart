class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.year,
    required this.genres,
    required this.duration,
    required this.synopsis,
    required this.tmdbRating,
    this.popularity = 0,
  });

  final int id;
  final String title;
  final int year;
  final String genres;
  final int duration;
  final String synopsis;
  final double tmdbRating;
  final int popularity;
  List<String> get genreList => genres.split(', ');
}
