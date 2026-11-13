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
        Text('Riwayat', style: Theme.of(context).textTheme.headlineMedium),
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
                    : '${controller.rating.value} bintang',
                value: controller.rating.value,
                options: const {
                  0: 'Semua rating',
                  5: '5 bintang',
                  4: '4 bintang',
                  3: '3 bintang',
                  2: '2 bintang',
                  1: '1 bintang',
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
                  '': 'Semua genre',
                  for (final genre in controller.genres) genre: genre,
                },
                onSelected: (value) => controller.genre.value = value,
              ),
            ),
            Obx(
              () => FilterMenu<int>(
                key: const Key('sort-filter'),
                label: [
                  'Terbaru',
                  'Terlama',
                  'Rating tertinggi',
                ][controller.order.value],
                value: controller.order.value,
                options: const {
                  0: 'Terbaru',
                  1: 'Terlama',
                  2: 'Rating tertinggi',
                },
                onSelected: (value) => controller.order.value = value,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Obx(() {
          final reviews = controller.visibleReviews;
          if (reviews.isEmpty) {
            return CinemaPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Belum ada review yang sesuai.'),
                  TextButton(
                    onPressed: controller.clearFilters,
                    child: const Text('Reset filter'),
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
                      'Ditonton ${DisplayFormat.date(review.watchedDate)}',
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
                          label: 'Hapus',
                          destructive: true,
                          onPressed: () async {
                            if (await confirmDemoAction(
                              title: 'Hapus review?',
                              description:
                                  'Review ${movie.title} akan dihapus dari sesi demo ini saja.',
                            )) {
                              controller.session.removeReview(movie.id);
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
        const DemoNotice(),
      ],
    ),
  );
}
