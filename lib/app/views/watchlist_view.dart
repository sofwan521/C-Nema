import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/demo_session_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/common.dart';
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
            '${controller.watchlist.length} film menunggu ditonton',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: 18),
        Obx(() {
          if (controller.watchlist.isEmpty) {
            return const CinemaPanel(
              child: Text('Watchlist masih kosong. Temukan film dari Beranda.'),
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
                          label: 'Tulis Review',
                          onPressed: () => Get.toNamed(
                            AppRoutes.writeReview,
                            arguments: movie,
                          ),
                        ),
                        SmallAction(
                          key: Key('remove-watch-$id'),
                          label: 'Hapus',
                          destructive: true,
                          onPressed: () async {
                            if (await confirmDemoAction(
                              title: 'Hapus dari watchlist?',
                              description:
                                  '${movie.title} akan dihapus dari watchlist demo saja.',
                            )) {
                              controller.toggleWatchlist(id);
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
