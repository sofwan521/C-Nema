import 'package:c_nema/app/controllers/demo_session_controller.dart';
import 'package:c_nema/app/controllers/history_controller.dart';
import 'package:c_nema/app/models/demo_review.dart';
import 'package:c_nema/app/repositories/demo_movie_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  late DemoSessionController session;
  setUp(
    () => session = DemoSessionController(
      DemoMovieRepository(),
      now: DateTime(2026, 11, 13),
    ),
  );
  test(
    'Initial summaries share one source and monthly dates are consistent',
    () {
      expect(session.reviews.length, 3);
      expect(session.average(session.reviews), closeTo(13 / 3, .001));
      expect(session.monthlyReviews.length, 1);
      expect(session.average(session.monthlyReviews), 5);
      expect(session.favoriteGenre, 'Drama');
    },
  );
  test(
    'Saving review replaces existing entry and removes matching watchlist film',
    () {
      session.saveReview(
        DemoReview(
          movieId: 569094,
          rating: 4,
          watchedDate: session.today,
          text: 'Contoh',
        ),
      );
      session.saveReview(
        DemoReview(
          movieId: 569094,
          rating: 5,
          watchedDate: session.today,
          text: 'Revisi',
        ),
      );
      expect(session.reviews.length, 4);
      expect(session.watchlist, isNot(contains(569094)));
      expect(session.reviewFor(569094)!.text, 'Revisi');
      session.reset();
      expect(session.reviews.length, 3);
      expect(session.watchlist, contains(569094));
    },
  );
  test('Favorite genre handles ties, low ratings and no reviews', () {
    session.reviews.assignAll([
      DemoReview(
        movieId: 569094,
        rating: 5,
        watchedDate: DateTime(2026, 11, 12),
        text: '',
      ),
      DemoReview(
        movieId: 693134,
        rating: 5,
        watchedDate: DateTime(2026, 11, 13),
        text: '',
      ),
    ]);
    expect(session.favoriteGenre, 'Adventure');
    session.reviews.assignAll([
      DemoReview(
        movieId: 157336,
        rating: 3,
        watchedDate: session.today,
        text: '',
      ),
    ]);
    expect(session.favoriteGenre, 'Not available');
    session.reviews.clear();
    expect(session.average(session.reviews), 0);
    expect(session.favoriteGenre, 'Not available');
  });
  test(
    'Combined filters and ordering work without changing source reviews',
    () {
      final history = HistoryController(session);
      history.rating.value = 4;
      history.genre.value = 'Drama';
      history.order.value = 1;
      expect(history.visibleReviews.map((review) => review.movieId), [
        244786,
        496243,
      ]);
      expect(session.reviews.length, 3);
      history.clearFilters();
      expect(history.visibleReviews.first.movieId, 157336);
    },
  );
}
