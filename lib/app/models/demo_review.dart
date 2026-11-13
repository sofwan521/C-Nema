class DemoReview {
  const DemoReview({
    required this.movieId,
    required this.rating,
    required this.watchedDate,
    required this.text,
  });
  final int movieId;
  final int rating;
  final DateTime watchedDate;
  final String text;
}
