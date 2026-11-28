/// Database row shapes. Network operations belong to the repository.
class StoredMovie {
  const StoredMovie({
    this.id,
    required this.userId,
    required this.movieId,
    required this.title,
    this.posterPath,
    this.genres = const [],
    this.releaseYear,
    this.createdAt,
  });
  final String? id;
  final String userId;
  final int movieId;
  final String title;
  final String? posterPath;
  final List<String> genres;
  final int? releaseYear;
  final DateTime? createdAt;
  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'user_id': userId,
    'movie_id': movieId,
    'title': title,
    'poster_path': posterPath,
    'genres': genres,
    'release_year': releaseYear,
    if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
  };
}

class WatchlistRecord extends StoredMovie {
  const WatchlistRecord({
    super.id,
    required super.userId,
    required super.movieId,
    required super.title,
    super.posterPath,
    super.genres,
    super.releaseYear,
    super.createdAt,
  });
  factory WatchlistRecord.fromJson(Map<String, dynamic> json) =>
      WatchlistRecord(
        id: json['id'] as String?,
        userId: json['user_id'] as String,
        movieId: (json['movie_id'] as num).toInt(),
        title: json['title'] as String,
        posterPath: json['poster_path'] as String?,
        genres: (json['genres'] as List? ?? []).cast<String>(),
        releaseYear: json['release_year'] as int?,
        createdAt: json['created_at'] == null
            ? null
            : DateTime.parse(json['created_at'] as String),
      );
}

class ReviewRecord extends StoredMovie {
  const ReviewRecord({
    super.id,
    required super.userId,
    required super.movieId,
    required super.title,
    super.posterPath,
    super.genres,
    super.releaseYear,
    super.createdAt,
    required this.rating,
    required this.reviewText,
    required this.watchedDate,
  });
  final int rating;
  final String reviewText;
  final DateTime watchedDate;
  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'rating': rating,
    'review_text': reviewText,
    'watched_date': watchedDate.toIso8601String().split('T').first,
  };
  factory ReviewRecord.fromJson(Map<String, dynamic> json) => ReviewRecord(
    id: json['id'] as String?,
    userId: json['user_id'] as String,
    movieId: (json['movie_id'] as num).toInt(),
    title: json['title'] as String,
    posterPath: json['poster_path'] as String?,
    genres: (json['genres'] as List? ?? []).cast<String>(),
    releaseYear: json['release_year'] as int?,
    createdAt: json['created_at'] == null
        ? null
        : DateTime.parse(json['created_at'] as String),
    rating: (json['rating'] as num).toInt(),
    reviewText: json['review_text'] as String? ?? '',
    watchedDate: DateTime.parse(json['watched_date'] as String),
  );
}
