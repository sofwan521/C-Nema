import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/movie_detail_controller.dart';
import '../routes/app_routes.dart';
import '../services/display_format.dart';
import '../widgets/common.dart';
import '../widgets/demo_ui.dart';

class MovieDetailView extends GetView<MovieDetailController> {
  const MovieDetailView({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const CinemaHeader(title: 'MOVIE DETAILS', back: true),
    body: PageContent(
      child: Obx(() {
        if (controller.loading.value) {
          return const CinemaPanel(
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (controller.error.value.isNotEmpty) {
          return CinemaPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(controller.error.value),
                TextButton(
                  key: const Key('retry-detail'),
                  onPressed: controller.load,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        final movie = controller.movie.value;
        final session = controller.session;
        if (movie == null) {
          return const MissingMovie();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.48,
              child: MoviePoster(movie: movie, showTitle: true),
            ),
            const SizedBox(height: 14),
            Text(
              '${movie.title} (${movie.yearLabel})',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                ...(movie.genreList.isEmpty
                    ? ['Genre unavailable']
                    : movie.genreList),
                movie.durationLabel,
              ].map((label) => Chip(label: Text(label))).toList(),
            ),
            const SizedBox(height: 10),
            Text(movie.synopsis),
            const SizedBox(height: 18),
            CinemaPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TMDB Rating',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Stars(rating: (movie.tmdbRating / 2).round()),
                      Text(
                        movie.tmdbRating > 0
                            ? '${DisplayFormat.rating(movie.tmdbRating)} / 10'
                            : 'Not rated',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final reviewButton = Obx(
                  () => GoldButton(
                    key: const Key('write-review'),
                    label: session.reviewFor(movie.id) == null
                        ? 'Write Review'
                        : 'Edit Review',
                    onPressed:
                        session.dataMutation ||
                            (session.onlineReviews &&
                                (!session.reviewsReady.value ||
                                    session.loadingReviews.value))
                        ? null
                        : () => Get.toNamed(
                            AppRoutes.writeReview,
                            arguments: movie,
                          ),
                  ),
                );
                final watchButton = Obx(
                  () => OutlinedButton(
                    key: const Key('toggle-watchlist'),
                    onPressed:
                        session.dataMutation ||
                            (session.onlineReviews &&
                                (!session.watchlistReady.value ||
                                    session.loadingWatchlist.value))
                        ? null
                        : () async {
                            final generation = session.accountGeneration;
                            if (session.watchlist.contains(movie.id)) {
                              if (await confirmDemoAction(
                                title: 'Remove from Watchlist?',
                                description: session.onlineReviews
                                    ? 'Remove this movie from your watchlist?'
                                    : 'Remove this movie from your watchlist?',
                                action: session.onlineReviews
                                    ? 'Remove'
                                    : 'Delete',
                              )) {
                                if (generation != session.accountGeneration) {
                                  return;
                                }
                                await session.removeFromWatchlist(movie.id);
                              }
                            } else {
                              await session.addToWatchlist(movie);
                            }
                          },
                    child: Text(
                      session.watchlist.contains(movie.id)
                          ? '✓ Watchlist'
                          : '+ Watchlist',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
                if (constraints.maxWidth < 290 ||
                    MediaQuery.textScalerOf(context).scale(14) > 20) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      reviewButton,
                      const SizedBox(height: 10),
                      watchButton,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: reviewButton),
                    const SizedBox(width: 10),
                    Expanded(child: watchButton),
                  ],
                );
              },
            ),
            const DemoNotice(),
          ],
        );
      }),
    ),
  );
}
