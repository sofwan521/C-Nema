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
    this.posterPath,
    this.posterUrl,
    this.isTmdb = false,
  });

  final int id;
  final String title;
  final int year;
  final String genres;
  final int duration;
  final String synopsis;
  final double tmdbRating;
  final double popularity;
  final String? posterPath;
  final String? posterUrl;
  final bool isTmdb;
  List<String> get genreList =>
      genres.split(', ').where((genre) => genre.trim().isNotEmpty).toList();
  String get yearLabel => year > 0 ? '$year' : 'Year unavailable';
  String get genreLabel => genres.isEmpty ? 'Genre unavailable' : genres;
  String get durationLabel =>
      duration > 0 ? '$duration min' : 'Runtime unavailable';

  factory Movie.fromJson(Map<String, dynamic> json, {String? posterUrl}) {
    final id = json['id'];
    if (id is! num || id.toInt() <= 0) {
      throw const FormatException('Invalid movie ID');
    }
    String text(String key) =>
        json[key] is String ? (json[key] as String).trim() : '';
    final title = text('title').isNotEmpty
        ? text('title')
        : text('original_title');
    final releaseYear =
        int.tryParse(text('release_date').split('-').first) ?? 0;
    final genres = (json['genres'] is List ? json['genres'] as List : const [])
        .whereType<Map>()
        .map((genre) => genre['name'])
        .whereType<String>()
        .where((name) => name.trim().isNotEmpty)
        .join(', ');
    final rating = json['vote_average'] is num
        ? (json['vote_average'] as num).toDouble()
        : 0.0;
    return Movie(
      id: id.toInt(),
      title: title.isEmpty ? 'Untitled movie' : title,
      year: releaseYear,
      genres: genres,
      duration: json['runtime'] is num
          ? (json['runtime'] as num).toInt().clamp(0, 10000)
          : 0,
      synopsis: text('overview').isEmpty
          ? 'No synopsis available.'
          : text('overview'),
      tmdbRating: rating.isFinite ? rating.clamp(0, 10).toDouble() : 0,
      popularity: json['popularity'] is num
          ? (json['popularity'] as num).toDouble()
          : 0,
      posterPath: text('poster_path').isEmpty ? null : text('poster_path'),
      posterUrl: posterUrl,
      isTmdb: true,
    );
  }
}
