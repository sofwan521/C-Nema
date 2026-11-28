import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../controllers/demo_session_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/demo_ui.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});
  @override
  Widget build(BuildContext context) {
    final session = Get.find<DemoSessionController>();
    return PageContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              'Discover Movies',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            key: const Key('movie-search'),
            onChanged: (value) => controller.query.value = value,
            decoration: const InputDecoration(
              hintText: 'Search movies...',
              prefixIcon: Icon(
                Icons.search_rounded,
                color: AppColors.muted,
                size: 20,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Obx(
            () => Wrap(
              spacing: 8,
              children: List.generate(HomeController.categories.length, (
                index,
              ) {
                final selected = controller.category.value == index;
                return ChoiceChip(
                  label: Text(HomeController.categories[index]),
                  selected: selected,
                  labelStyle: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    color: selected ? AppColors.background : AppColors.muted,
                  ),
                  onSelected: (_) => controller.category.value = index,
                );
              }),
            ),
          ),
          const SizedBox(height: 12),
          Obx(
            () => Text(
              controller.query.value.trim().isNotEmpty
                  ? 'Search Results'
                  : [
                      'Trending This Week',
                      'Popular Movies',
                      'Top Rated Movies',
                    ][controller.category.value],
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 10),
          Obx(() {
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
                      key: const Key('retry-home'),
                      onPressed: controller.reload,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            final movies = controller.visibleMovies;
            if (movies.isEmpty) {
              return CinemaPanel(child: Text('No movies found.'));
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                final width = ((constraints.maxWidth - 20) / 3).clamp(
                  88.0,
                  160.0,
                );
                return SizedBox(
                  height: width * 1.5,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: movies.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, i) => SizedBox(
                      width: width,
                      child: Semantics(
                        button: true,
                        child: InkWell(
                          key: Key('movie-${movies[i].id}'),
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            FocusManager.instance.primaryFocus?.unfocus();
                            Get.toNamed(AppRoutes.movie, arguments: movies[i]);
                          },
                          child: MoviePoster(movie: movies[i], showTitle: true),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          }),
          const SizedBox(height: 18),
          if (controller.repository.isLive)
            Obx(
              () =>
                  (controller.hasMore.value ||
                      controller.moreError.value.isNotEmpty)
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (controller.moreError.value.isNotEmpty)
                            Text(controller.moreError.value),
                          if (controller.loadingMore.value)
                            const LinearProgressIndicator()
                          else
                            OutlinedButton(
                              key: const Key('load-more'),
                              onPressed: controller.loadMore,
                              child: Text(
                                controller.moreError.value.isNotEmpty
                                    ? 'Retry'
                                    : 'Load More',
                              ),
                            ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          Obx(
            () => ReviewSummary(
              count: session.monthlyReviews.length,
              average: session.average(session.monthlyReviews),
              monthly: true,
            ),
          ),
          const DemoNotice(),
        ],
      ),
    );
  }
}
