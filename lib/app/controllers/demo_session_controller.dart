import 'package:get/get.dart';
import '../models/demo_review.dart';
import '../models/database_records.dart';
import '../repositories/personal_data_repository.dart';
import '../services/tmdb_image_configuration.dart';
import '../models/movie.dart';
import '../repositories/movie_repository.dart';

/// Shared reactive view cache. Demo writes stay local; authenticated reviews
/// use PersonalDataRepository and are isolated by account generation.
class DemoSessionController extends GetxController {
  DemoSessionController(this.repository, {DateTime? now, this.personalData})
    : _fixedToday = now == null ? null : DateUtilsForDemo.day(now) {
    reset();
  }
  final MovieRepository repository;
  final DateTime? _fixedToday;
  DateTime get today => _fixedToday ?? DateUtilsForDemo.day(DateTime.now());
  final PersonalDataRepository? personalData;
  final loadingReviews = false.obs;
  final reviewsReady = false.obs;
  final reviewError = ''.obs;
  final mutatingReview = false.obs;
  final _records = <int, ReviewRecord>{};
  String? _userId;
  int _generation = 0;
  int _reads = 0;
  int _watchReads = 0;
  final loadingWatchlist = false.obs;
  final watchlistReady = false.obs;
  final watchlistError = ''.obs;
  final mutatingWatchlist = false.obs;
  final _watchRecords = <int, WatchlistRecord>{};
  bool get dataMutation => mutatingReview.value || mutatingWatchlist.value;

  Future<void> loadPersonalData() async {
    await Future.wait([loadReviews(), loadWatchlist()]);
  }

  Future<void> loadWatchlist({bool afterReview = false}) async {
    if (!onlineReviews ||
        _userId == null ||
        mutatingWatchlist.value ||
        (mutatingReview.value && !afterReview)) {
      return;
    }
    final generation = _generation;
    final read = ++_watchReads;
    loadingWatchlist.value = true;
    watchlistError.value = '';
    try {
      final rows = await personalData!.watchlist(_userId!);
      if (generation != _generation || read != _watchReads || isClosed) {
        return;
      }
      if (rows.any((row) => row.userId != _userId)) {
        throw const ReviewFailure(
          'Watchlist data does not match your account.',
        );
      }
      _watchRecords.clear();
      for (final row in rows) {
        _watchRecords[row.movieId] = row;
        _snapshots.putIfAbsent(row.movieId, () => _storedMovie(row));
      }
      watchlist.assignAll(rows.map((row) => row.movieId));
      watchlistReady.value = true;
    } catch (failure) {
      if (generation == _generation && read == _watchReads && !isClosed) {
        watchlistError.value = failure is ReviewFailure
            ? failure.message
            : 'Unable to load your watchlist. Check your connection and retry.';
      }
    } finally {
      if (generation == _generation && read == _watchReads && !isClosed) {
        loadingWatchlist.value = false;
      }
    }
  }

  Future<void> addToWatchlist(Movie movie) async {
    if (dataMutation) {
      return;
    }
    if (!_privateAccount) {
      remember(movie);
      if (!watchlist.contains(movie.id)) {
        toggleWatchlist(movie.id);
      }
      return;
    }
    if (!onlineReviews || _userId == null || !watchlistReady.value) {
      watchlistError.value = 'Load your watchlist before adding a movie.';
      return;
    }
    if (watchlist.contains(movie.id)) {
      notice.value = 'This movie is already in your watchlist.';
      return;
    }
    final generation = _generation;
    final owner = _userId!;
    mutatingWatchlist.value = true;
    _watchReads++;
    loadingWatchlist.value = false;
    watchlistError.value = '';
    notice.value = '';
    try {
      final row = await personalData!.addWatchlist(
        WatchlistRecord(
          userId: owner,
          movieId: movie.id,
          title: movie.title,
          posterPath: movie.posterPath,
          genres: movie.genreList,
          releaseYear: movie.year > 0 ? movie.year : null,
        ),
      );
      if (generation != _generation || isClosed) {
        return;
      }
      if (row.userId != owner || row.movieId != movie.id || row.id == null) {
        throw const ReviewFailure(
          'Unexpected watchlist response. Refresh your watchlist.',
        );
      }
      _watchRecords[row.movieId] = row;
      remember(movie);
      watchlist.insert(0, row.movieId);
      notice.value = 'Added to watchlist.';
    } catch (failure) {
      if (generation == _generation && !isClosed) {
        watchlistError.value = failure is ReviewFailure
            ? failure.message
            : 'Unable to save your watchlist. Check your connection.';
      }
    } finally {
      if (generation == _generation && !isClosed) {
        mutatingWatchlist.value = false;
      }
    }
  }

  Future<void> removeFromWatchlist(int movieId) async {
    if (dataMutation) {
      return;
    }
    if (!_privateAccount) {
      if (watchlist.contains(movieId)) {
        toggleWatchlist(movieId);
      }
      return;
    }
    final row = _watchRecords[movieId];
    if (!onlineReviews || _userId == null || row?.id == null) {
      watchlistError.value = 'Movie not loaded. Refresh your watchlist.';
      return;
    }
    final generation = _generation;
    mutatingWatchlist.value = true;
    _watchReads++;
    loadingWatchlist.value = false;
    watchlistError.value = '';
    notice.value = '';
    try {
      await personalData!.removeWatchlist(_userId!, row!.id!);
      if (generation != _generation || isClosed) {
        return;
      }
      _watchRecords.remove(movieId);
      watchlist.remove(movieId);
      notice.value = 'Removed from watchlist.';
    } catch (failure) {
      if (generation == _generation && !isClosed) {
        watchlistError.value = failure is ReviewFailure
            ? failure.message
            : 'Unable to remove the movie. Check your connection.';
      }
    } finally {
      if (generation == _generation && !isClosed) {
        mutatingWatchlist.value = false;
      }
    }
  }

  bool get onlineReviews => _privateAccount && personalData != null;
  int get accountGeneration => _generation;
  DateTime createdDate(DemoReview review) =>
      _records[review.movieId]?.createdAt ?? review.watchedDate;

  Movie _storedMovie(StoredMovie row) => Movie(
    id: row.movieId,
    title: row.title,
    year: row.releaseYear ?? 0,
    genres: row.genres.join(', '),
    duration: 0,
    synopsis: 'No synopsis available.',
    tmdbRating: 0,
    posterPath: row.posterPath,
    posterUrl: TmdbImageConfiguration.fallback.posterUrl(row.posterPath),
    isTmdb: true,
  );
  DemoReview _displayReview(ReviewRecord row) => DemoReview(
    movieId: row.movieId,
    rating: row.rating,
    watchedDate: row.watchedDate,
    text: row.reviewText,
  );

  Future<void> loadReviews() async {
    if (!onlineReviews || _userId == null || dataMutation) {
      return;
    }
    final generation = _generation;
    final read = ++_reads;
    loadingReviews.value = true;
    reviewError.value = '';
    try {
      final rows = await personalData!.reviews(_userId!);
      if (generation != _generation || read != _reads || isClosed) {
        return;
      }
      if (rows.any((row) => row.userId != _userId)) {
        throw const ReviewFailure(
          'Account data does not match. Refresh and try again.',
        );
      }
      _records.clear();
      for (final row in rows) {
        _records[row.movieId] = row;
        _snapshots.putIfAbsent(row.movieId, () => _storedMovie(row));
      }
      reviews.assignAll(rows.map(_displayReview));
      reviewsReady.value = true;
    } catch (failure) {
      if (generation == _generation && read == _reads && !isClosed) {
        reviewError.value = failure is ReviewFailure
            ? failure.message
            : 'Unable to load your history. Check your connection and retry.';
      }
    } finally {
      if (generation == _generation && read == _reads && !isClosed) {
        loadingReviews.value = false;
      }
    }
  }

  Future<bool> persistReview(
    DemoReview review,
    Movie movie, {
    required bool editing,
  }) async {
    if (dataMutation) {
      return false;
    }
    if (!_privateAccount) {
      saveReview(review);
      return true;
    }
    if (!reviewsReady.value) {
      throw const ReviewFailure('Load your history before saving a review.');
    }
    if (!onlineReviews || _userId == null) {
      throw const ReviewFailure(
        'Reviews are unavailable. Please log in again.',
      );
    }
    final generation = _generation;
    final existing = _records[review.movieId];
    if (editing && existing == null) {
      throw const ReviewFailure('Review not loaded. Refresh your history.');
    }
    final input = ReviewRecord(
      id: existing?.id,
      userId: _userId!,
      movieId: movie.id,
      title: existing?.title ?? movie.title,
      posterPath: existing?.posterPath ?? movie.posterPath,
      genres: existing?.genres ?? movie.genreList,
      releaseYear:
          existing?.releaseYear ?? (movie.year > 0 ? movie.year : null),
      rating: review.rating,
      reviewText: review.text,
      watchedDate: review.watchedDate,
    );
    mutatingReview.value = true;
    _watchReads++;
    loadingWatchlist.value = false;
    notice.value = '';
    _reads++;
    loadingReviews.value = false;
    try {
      final row = editing
          ? await personalData!.update(input)
          : await personalData!.create(input);
      if (generation != _generation || isClosed) {
        return false;
      }
      if (row.userId != _userId || row.movieId != movie.id) {
        throw const ReviewFailure(
          'Unexpected review response. Refresh your history.',
        );
      }
      _records[row.movieId] = row;
      remember(movie);
      final index = reviews.indexWhere((r) => r.movieId == row.movieId);
      if (index < 0) {
        reviews.add(_displayReview(row));
      } else {
        reviews[index] = _displayReview(row);
      }
      // Only re-read the result of the atomic database trigger; never issue a
      // separate watchlist DELETE from the review save path.
      await loadWatchlist(afterReview: true);
      if (generation != _generation || isClosed) {
        return false;
      }
      notice.value = editing ? 'Review updated.' : 'Review saved.';
      reviewError.value = '';
      return true;
    } finally {
      if (generation == _generation && !isClosed) {
        mutatingReview.value = false;
      }
    }
  }

  Future<void> deleteReview(int movieId) async {
    if (dataMutation) {
      return;
    }
    if (!_privateAccount) {
      removeReview(movieId);
      return;
    }
    final row = _records[movieId];
    if (!onlineReviews || row?.id == null || _userId == null) {
      return;
    }
    final generation = _generation;
    mutatingReview.value = true;
    _reads++;
    loadingReviews.value = false;
    reviewError.value = '';
    notice.value = '';
    try {
      await personalData!.delete(_userId!, row!.id!);
      if (generation != _generation || isClosed) {
        return;
      }
      _records.remove(movieId);
      reviews.removeWhere((r) => r.movieId == movieId);
      notice.value = 'Review deleted.';
    } catch (failure) {
      if (generation == _generation && !isClosed) {
        reviewError.value = failure is ReviewFailure
            ? failure.message
            : 'Unable to delete your review. Check your connection.';
      }
    } finally {
      if (generation == _generation && !isClosed) {
        mutatingReview.value = false;
      }
    }
  }

  final reviews = <DemoReview>[].obs;
  final watchlist = <int>[].obs;
  final email = 'preview@example.com'.obs;
  final notice = ''.obs;
  bool _privateAccount = false;
  final _snapshots = <int, Movie>{};
  List<Movie> get movies => _snapshots.values.toList(growable: false);
  void remember(Movie movie) => _snapshots[movie.id] = movie;
  Movie movie(int id) =>
      _snapshots[id] ?? repository.movies.firstWhere((movie) => movie.id == id);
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
      final source = _privateAccount
          ? (_records[review.movieId]?.genres ?? const <String>[])
          : movie(review.movieId).genreList;
      for (final genre
          in source.map((g) => g.trim()).where((g) => g.isNotEmpty).toSet()) {
        counts[genre] = (counts[genre] ?? 0) + 1;
        latest.putIfAbsent(genre, () => review.watchedDate);
      }
    }
    final genres = counts.keys.toList()
      ..sort((a, b) {
        final count = counts[b]!.compareTo(counts[a]!);
        if (count != 0) {
          return count;
        }
        final recent = latest[b]!.compareTo(latest[a]!);
        return recent != 0 ? recent : a.compareTo(b);
      });
    return genres.isEmpty ? 'Not available' : genres.first;
  }

  void reset({String demoEmail = 'preview@example.com'}) {
    _privateAccount = false;
    _snapshots.clear();
    for (final movie in repository.movies) {
      remember(movie);
    }
    reviews.assignAll([
      DemoReview(
        movieId: 157336,
        rating: 5,
        watchedDate: DateTime(today.year, today.month, 1),
        text:
            'The visuals are stunning, and the score makes the story even more moving. It stays with you after the credits.',
      ),
      DemoReview(
        movieId: 496243,
        rating: 4,
        watchedDate: DateTime(today.year, today.month - 1, 25),
        text:
            'The tension builds steadily, and small details make every scene more compelling.',
      ),
      DemoReview(
        movieId: 244786,
        rating: 4,
        watchedDate: DateTime(today.year, today.month - 1, 11),
        text:
            'Intense pacing, strong performances, and an unforgettable ending.',
      ),
    ]);
    watchlist.assignAll([569094, 872585, 693134, 666277]);
    email.value = demoEmail;
    notice.value = '';
  }

  void clearForAccount({String email = '', String? userId}) {
    _generation++;
    _reads++;
    _watchReads++;
    _watchRecords.clear();
    loadingWatchlist.value = false;
    watchlistReady.value = false;
    watchlistError.value = '';
    mutatingWatchlist.value = false;
    _userId = userId;
    reviewsReady.value = false;
    _records.clear();
    loadingReviews.value = false;
    mutatingReview.value = false;
    reviewError.value = '';
    _privateAccount = true;
    reviews.clear();
    watchlist.clear();
    _snapshots.clear();
    this.email.value = email;
    notice.value = '';
  }

  bool get isPrivateAccount => _privateAccount;

  void saveReview(DemoReview review) {
    if (_privateAccount) {
      return;
    }
    final index = reviews.indexWhere(
      (entry) => entry.movieId == review.movieId,
    );
    if (index < 0) {
      reviews.add(review);
    } else {
      reviews[index] = review;
    }
    watchlist.remove(review.movieId);
    notice.value = 'Review updated for this preview only.';
  }

  void removeReview(int id) {
    if (_privateAccount) {
      return;
    }
    reviews.removeWhere((entry) => entry.movieId == id);
    notice.value = 'Review deleted from this preview.';
  }

  void toggleWatchlist(int id) {
    if (_privateAccount) {
      return;
    }
    if (watchlist.contains(id)) {
      watchlist.remove(id);
      notice.value = 'Removed from this preview watchlist.';
    } else {
      watchlist.add(id);
      notice.value = 'Added to this preview watchlist.';
    }
  }
}

abstract final class DateUtilsForDemo {
  static DateTime day(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
