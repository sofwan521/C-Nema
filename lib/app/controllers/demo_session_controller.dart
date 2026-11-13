import 'package:get/get.dart';
import '../models/demo_review.dart';
import '../models/movie.dart';
import '../repositories/movie_repository.dart';

/// In-memory UI sandbox. No database, API, disk writes, or real accounts.
class DemoSessionController extends GetxController {
  DemoSessionController(this.repository, {DateTime? now})
    : today = DateUtilsForDemo.day(now ?? DateTime.now()) {
    reset();
  }
  final MovieRepository repository;
  final DateTime today;
  final reviews = <DemoReview>[].obs;
  final watchlist = <int>[].obs;
  final email = 'nama@email.com'.obs;
  final notice = ''.obs;
  Movie movie(int id) =>
      repository.movies.firstWhere((movie) => movie.id == id);
  DemoReview? reviewFor(int id) =>
      reviews.firstWhereOrNull((review) => review.movieId == id);
  List<DemoReview> get monthlyReviews => reviews
      .where(
        (review) =>
            review.watchedDate.year == today.year &&
            review.watchedDate.month == today.month,
      )
      .toList();
  double average(Iterable<DemoReview> entries) => entries.isEmpty
      ? 0
      : entries.fold<int>(0, (sum, entry) => sum + entry.rating) /
            entries.length;
  String get favoriteGenre {
    final eligible = reviews.where((review) => review.rating >= 4).toList()
      ..sort((a, b) => b.watchedDate.compareTo(a.watchedDate));
    final counts = <String, int>{};
    final latest = <String, DateTime>{};
    for (final review in eligible) {
      for (final genre in movie(review.movieId).genreList) {
        counts[genre] = (counts[genre] ?? 0) + 1;
        latest.putIfAbsent(genre, () => review.watchedDate);
      }
    }
    final genres = counts.keys.toList()
      ..sort((a, b) {
        final count = counts[b]!.compareTo(counts[a]!);
        if (count != 0) return count;
        final recent = latest[b]!.compareTo(latest[a]!);
        return recent != 0 ? recent : a.compareTo(b);
      });
    return genres.isEmpty ? 'Belum tersedia' : genres.first;
  }

  void reset({String demoEmail = 'nama@email.com'}) {
    reviews.assignAll([
      DemoReview(
        movieId: 1,
        rating: 5,
        watchedDate: DateTime(today.year, today.month, 1),
        text:
            'Visualnya luar biasa dan musiknya membuat suasana makin emosional. Ceritanya membekas lama setelah selesai menonton.',
      ),
      DemoReview(
        movieId: 2,
        rating: 4,
        watchedDate: DateTime(today.year, today.month - 1, 25),
        text:
            'Ketegangan dibangun dengan rapi. Detail kecil di setiap adegan membuat ceritanya semakin menarik.',
      ),
      DemoReview(
        movieId: 3,
        rating: 4,
        watchedDate: DateTime(today.year, today.month - 1, 11),
        text:
            'Ritme yang intens, akting kuat, dan penutup yang sulit dilupakan.',
      ),
    ]);
    watchlist.assignAll([4, 5, 6, 7]);
    email.value = demoEmail;
    notice.value = '';
  }

  void saveReview(DemoReview review) {
    final index = reviews.indexWhere(
      (entry) => entry.movieId == review.movieId,
    );
    if (index < 0) {
      reviews.add(review);
    } else {
      reviews[index] = review;
    }
    watchlist.remove(review.movieId);
    notice.value =
        'Review diperbarui di sesi demo saja. Belum tersimpan permanen.';
  }

  void removeReview(int id) {
    reviews.removeWhere((entry) => entry.movieId == id);
    notice.value = 'Review dihapus dari sesi demo saja.';
  }

  void toggleWatchlist(int id) {
    if (watchlist.contains(id)) {
      watchlist.remove(id);
      notice.value = 'Film dihapus dari watchlist demo saja.';
    } else {
      watchlist.add(id);
      notice.value = 'Film ditambahkan ke watchlist demo saja.';
    }
  }
}

abstract final class DateUtilsForDemo {
  static DateTime day(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
