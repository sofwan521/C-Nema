import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/demo_session_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/common.dart';
import '../services/display_format.dart';
import '../widgets/demo_ui.dart';

class WatchlistView extends GetView<DemoSessionController> {
  const WatchlistView({super.key});
  @override
  Widget build(BuildContext context) => PageContent(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Watchlist', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        Obx(
          () => Text(
            '${DisplayFormat.movies(controller.watchlist.length)} to watch',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        if (controller.onlineReviews)
          TextButton.icon(
            onPressed: controller.loadWatchlist,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh Watchlist'),
          ),
        const WatchlistSyncStatus(),
        const SizedBox(height: 18),
        Obx(() {
          if (controller.loadingWatchlist.value ||
              (controller.onlineReviews && !controller.watchlistReady.value)) {
            return const SizedBox.shrink();
          }
          if (controller.watchlist.isEmpty) {
            return const CinemaPanel(
              child: Text('Your watchlist is empty. Find a movie on Home.'),
            );
          }
          return Column(
            children: controller.watchlist.map((id) {
              final movie = controller.movie(id);
              return Padding(
                key: Key('watchlist-row-$id'),
                padding: const EdgeInsets.only(bottom: 16),
                child: MovieIdentity(
                  movie: movie,
                  onTitleTap: () =>
                      Get.toNamed(AppRoutes.movie, arguments: movie),
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        SmallAction(
                          key: Key('watch-review-$id'),
                          label: controller.reviewFor(id) == null
                              ? 'Write Review'
                              : 'Edit Review',
                          onPressed: () {
                            if (controller.dataMutation ||
                                (controller.onlineReviews &&
                                    !controller.reviewsReady.value)) {
                              return;
                            }
                            Get.toNamed(
                              AppRoutes.writeReview,
                              arguments: movie,
                            );
                          },
                        ),
                        SmallAction(
                          key: Key('remove-watch-$id'),
                          label: 'Delete',
                          destructive: true,
                          onPressed: () async {
                            if (controller.dataMutation) {
                              return;
                            }
                            final generation = controller.accountGeneration;
                            if (await confirmDemoAction(
                              action: controller.onlineReviews
                                  ? 'Remove'
                                  : 'Delete',
                              title: 'Remove from Watchlist?',
                              description: controller.onlineReviews
                                  ? 'Remove ${movie.title} from your watchlist?'
                                  : 'Remove ${movie.title} from your watchlist?',
                            )) {
                              if (generation != controller.accountGeneration) {
                                return;
                              }
                              await controller.removeFromWatchlist(id);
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
        const DemoNotice(showWatchSync: false),
      ],
    ),
  );
}
