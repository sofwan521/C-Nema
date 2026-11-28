import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/database_records.dart';

class ReviewFailure implements Exception {
  const ReviewFailure(this.message);
  final String message;
}

abstract class PersonalDataRepository {
  bool get onlineCrudEnabled;
  String? get currentUserId;
  Future<List<ReviewRecord>> reviews(String userId);
  Future<ReviewRecord> create(ReviewRecord review);
  Future<ReviewRecord> update(ReviewRecord review);
  Future<void> delete(String userId, String id);
  Future<List<WatchlistRecord>> watchlist(String userId);
  Future<WatchlistRecord> addWatchlist(WatchlistRecord movie);
  Future<void> removeWatchlist(String userId, String id);
}

/// Uses the current user's JWT via Supabase's REST SDK and owner-filtered requests.
class SupabasePersonalDataRepository implements PersonalDataRepository {
  SupabasePersonalDataRepository(this._client);
  final SupabaseClient _client;
  static const reviewsTable = 'reviews';
  static const watchlistTable = 'watchlist';
  @override
  bool get onlineCrudEnabled => true;
  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  void _owner(String userId) {
    if (currentUserId == null || currentUserId != userId) {
      throw const ReviewFailure(
        'Your account has changed. Please log in again.',
      );
    }
  }

  Future<T> _request<T>(
    Future<T> Function() action, {
    bool watchlist = false,
  }) async {
    try {
      return await action().timeout(const Duration(seconds: 20));
    } on ReviewFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw ReviewFailure(switch (error.code) {
        '23505' =>
          watchlist
              ? 'This movie is already in your watchlist. Refresh the list.'
              : 'You have already reviewed this movie. Refresh History and choose Edit.',
        '23514' => 'Check your rating, review length and date watched.',
        '42501' || 'PGRST301' => 'Access denied. Please check your session.',
        '42P01' || 'PGRST205' =>
          watchlist
              ? 'Watchlist is unavailable. Please contact support.'
              : 'Reviews are unavailable. Please contact support.',
        _ =>
          watchlist
              ? 'Unable to update your watchlist. Please retry.'
              : 'Unable to update your review. Please retry.',
      });
    } catch (_) {
      throw ReviewFailure(
        watchlist
            ? 'Connection lost. Refresh your watchlist to check whether the change was saved before retrying.'
            : 'Connection lost. Refresh History to check whether the change was saved before retrying.',
      );
    }
  }

  @override
  Future<List<ReviewRecord>> reviews(String userId) => _request(() async {
    _owner(userId);
    final result = <ReviewRecord>[];
    const size = 200;
    for (var offset = 0; ; offset += size) {
      _owner(userId);
      final rows = await _client
          .from(reviewsTable)
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .order('id')
          .range(offset, offset + size - 1);
      result.addAll(rows.map(ReviewRecord.fromJson));
      if (rows.length < size) break;
    }
    _owner(userId);
    return result;
  });

  void _validate(ReviewRecord review) {
    _owner(review.userId);
    final now = DateTime.now();
    if (review.movieId <= 0 ||
        review.rating < 1 ||
        review.rating > 5 ||
        review.reviewText.runes.length > 500 ||
        review.watchedDate.isAfter(DateTime(now.year, now.month, now.day))) {
      throw const ReviewFailure(
        'Use a rating of 1–5, up to 500 characters, and a date no later than today.',
      );
    }
  }

  @override
  Future<ReviewRecord> create(ReviewRecord review) => _request(() async {
    _validate(review);
    final json = review.toJson()
      ..remove('id')
      ..remove('created_at');
    final row = await _client.from(reviewsTable).insert(json).select().single();
    return ReviewRecord.fromJson(row);
  });

  @override
  Future<ReviewRecord> update(ReviewRecord review) => _request(() async {
    _validate(review);
    if (review.id == null) {
      throw const ReviewFailure('Review not found. Refresh your history.');
    }
    final row = await _client
        .from(reviewsTable)
        .update({
          'rating': review.rating,
          'review_text': review.reviewText,
          'watched_date': review.toJson()['watched_date'],
        })
        .eq('user_id', review.userId)
        .eq('id', review.id!)
        .select()
        .maybeSingle();
    if (row == null) {
      throw const ReviewFailure(
        'Review not found or access denied. Refresh your history.',
      );
    }
    return ReviewRecord.fromJson(row);
  });

  @override
  Future<void> delete(String userId, String id) => _request(() async {
    _owner(userId);
    final rows = await _client
        .from(reviewsTable)
        .delete()
        .eq('user_id', userId)
        .eq('id', id)
        .select('id');
    if (rows.length != 1) {
      throw const ReviewFailure(
        'Review not found or access denied. Refresh your history.',
      );
    }
  });
  @override
  Future<List<WatchlistRecord>> watchlist(String userId) => _request(() async {
    _owner(userId);
    final result = <WatchlistRecord>[];
    const size = 200;
    for (var offset = 0; ; offset += size) {
      _owner(userId);
      final rows = await _client
          .from(watchlistTable)
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .order('id')
          .range(offset, offset + size - 1);
      result.addAll(rows.map(WatchlistRecord.fromJson));
      if (rows.length < size) break;
    }
    _owner(userId);
    return result;
  }, watchlist: true);

  @override
  Future<WatchlistRecord> addWatchlist(WatchlistRecord movie) =>
      _request(() async {
        _owner(movie.userId);
        if (movie.movieId <= 0 || movie.title.trim().isEmpty) {
          throw const ReviewFailure(
            'Invalid movie information. Select the movie again.',
          );
        }
        final input = movie.toJson()
          ..remove('id')
          ..remove('created_at');
        final row = await _client
            .from(watchlistTable)
            .insert(input)
            .select()
            .single();
        return WatchlistRecord.fromJson(row);
      }, watchlist: true);

  @override
  Future<void> removeWatchlist(String userId, String id) => _request(() async {
    _owner(userId);
    final rows = await _client
        .from(watchlistTable)
        .delete()
        .eq('user_id', userId)
        .eq('id', id)
        .select('id');
    if (rows.length != 1) {
      throw const ReviewFailure(
        'Movie not found or access denied. Refresh your watchlist.',
      );
    }
  }, watchlist: true);
}
