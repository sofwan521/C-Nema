import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/history_controller.dart';
import '../controllers/shell_controller.dart';
import '../routes/app_routes.dart';
import '../services/display_format.dart';
import '../widgets/common.dart';
import '../widgets/demo_ui.dart';
import '../theme/app_theme.dart';

class ReviewHistoryView extends GetView<HistoryController> {
  const ReviewHistoryView({super.key});
  @override
  Widget build(BuildContext context) => PageContent(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('History', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChoiceChip(
              label: Text('Review'),
              selected: true,
              onSelected: (_) {},
              labelStyle: TextStyle(
                fontFamily: 'Roboto',
                color: AppColors.background,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            ActionChip(
              label: const Text('Watchlist'),
              onPressed: () => Get.find<ShellController>().select(2),
            ),
            Obx(
              () => FilterMenu<int>(
                key: const Key('rating-filter'),
                label: controller.rating.value == 0
                    ? 'Rating'
                    : controller.rating.value == 1
                    ? '1 star'
                    : '${controller.rating.value} stars',
                value: controller.rating.value,
                options: const {
                  0: 'All Ratings',
                  5: '5 stars',
                  4: '4 stars',
                  3: '3 stars',
                  2: '2 stars',
                  1: '1 star',
                },
                onSelected: (value) => controller.rating.value = value,
              ),
            ),
            Obx(
              () => FilterMenu<String>(
                key: const Key('genre-filter'),
                label: controller.genre.value.isEmpty
                    ? 'Genre'
                    : controller.genre.value,
                value: controller.genre.value,
                options: {
                  '': 'All Genres',
                  for (final genre in controller.genres) genre: genre,
                },
                onSelected: (value) => controller.genre.value = value,
              ),
            ),
            Obx(
              () => FilterMenu<int>(
                key: const Key('sort-filter'),
                label: [
                  'Newest',
                  'Oldest',
                  'Highest Rated',
                ][controller.order.value],
                value: controller.order.value,
                options: const {0: 'Newest', 1: 'Oldest', 2: 'Highest Rated'},
                onSelected: (value) => controller.order.value = value,
              ),
            ),
          ],
        ),
        if (controller.session.onlineReviews)
          TextButton.icon(
            onPressed: controller.session.loadReviews,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh History'),
          ),
        const ReviewSyncStatus(),
        const SizedBox(height: 10),
        Obx(() {
          final reviews = controller.visibleReviews;
          if (controller.session.loadingReviews.value ||
              (!controller.session.reviewsReady.value &&
                  controller.session.onlineReviews)) {
            return const SizedBox.shrink();
          }
          if (reviews.isEmpty) {
            return CinemaPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('No reviews match your filters.'),
                  TextButton(
                    onPressed: controller.clearFilters,
                    child: const Text('Clear Filters'),
                  ),
                ],
              ),
            );
          }
          return Column(
            children: reviews.map((review) {
              final movie = controller.session.movie(review.movieId);
              return Padding(
                key: Key('review-row-${movie.id}'),
                padding: const EdgeInsets.only(bottom: 18),
                child: MovieIdentity(
                  movie: movie,
                  showMetadata: false,
                  children: [
                    const SizedBox(height: 3),
                    Stars(rating: review.rating),
                    Text(
                      'Watched ${DisplayFormat.date(review.watchedDate)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (review.text.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          review.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    Wrap(
                      spacing: 8,
                      children: [
                        SmallAction(
                          key: Key('edit-review-${movie.id}'),
                          label: 'Edit',
                          onPressed: () => Get.toNamed(
                            AppRoutes.writeReview,
                            arguments: movie,
                          ),
                        ),
                        SmallAction(
                          key: Key('delete-review-${movie.id}'),
                          label: 'Delete',
                          destructive: true,
                          onPressed: () async {
                            if (controller.session.mutatingReview.value) return;
                            final generation =
                                controller.session.accountGeneration;
                            if (await confirmDemoAction(
                              action: controller.session.onlineReviews
                                  ? 'Delete Review'
                                  : 'Delete',
                              title: 'Delete Review?',
                              description: controller.session.onlineReviews
                                  ? 'Delete your review of ${movie.title}?'
                                  : 'Delete your review of ${movie.title}?',
                            )) {
                              if (generation !=
                                  controller.session.accountGeneration) {
                                return;
                              }
                              await controller.session.deleteReview(movie.id);
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        }),
        const DemoNotice(showSync: false),
      ],
    ),
  );
}
