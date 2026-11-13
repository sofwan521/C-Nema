import 'package:get/get.dart';
import '../models/demo_review.dart';
import 'demo_session_controller.dart';

class HistoryController extends GetxController {
  HistoryController(this.session);
  final DemoSessionController session;
  final rating = 0.obs;
  final genre = ''.obs;
  final order = 0.obs;
  List<String> get genres =>
      session.repository.movies
          .expand((movie) => movie.genreList)
          .toSet()
          .toList()
        ..sort();
  List<DemoReview> get visibleReviews {
    final result = session.reviews
        .where(
          (review) =>
              (rating.value == 0 || review.rating == rating.value) &&
              (genre.value.isEmpty ||
                  session
                      .movie(review.movieId)
                      .genreList
                      .contains(genre.value)),
        )
        .toList();
    result.sort((a, b) {
      if (order.value == 2) {
        final comparison = b.rating.compareTo(a.rating);
        if (comparison != 0) return comparison;
      }
      return order.value == 1
          ? a.watchedDate.compareTo(b.watchedDate)
          : b.watchedDate.compareTo(a.watchedDate);
    });
    return result;
  }

  void clearFilters() {
    rating.value = 0;
    genre.value = '';
    order.value = 0;
  }
}
