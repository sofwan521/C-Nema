import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/demo_session_controller.dart';
import '../models/movie.dart';
import '../routes/app_routes.dart';
import '../services/display_format.dart';
import '../widgets/common.dart';
import '../widgets/demo_ui.dart';

class MovieDetailView extends StatelessWidget {
  const MovieDetailView({super.key});
  @override
  Widget build(BuildContext context) {
    final args = Get.arguments;
    final movie = args is Movie ? args : null;
    final session = Get.find<DemoSessionController>();
    return Scaffold(
      appBar: const CinemaHeader(title: 'DETAIL FILM', back: true),
      body: PageContent(
        child: movie == null
            ? const MissingMovie()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 1.48,
                    child: MoviePoster(movie: movie, showTitle: true),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${movie.title} (${movie.year})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      ...movie.genreList,
                      '${movie.duration} menit',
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
                          'Rating TMDB',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Stars(rating: (movie.tmdbRating / 2).round()),
                            Text(
                              '${DisplayFormat.rating(movie.tmdbRating)} / 10',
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
                              ? 'Tulis Review'
                              : 'Edit Review',
                          onPressed: () => Get.toNamed(
                            AppRoutes.writeReview,
                            arguments: movie,
                          ),
                        ),
                      );
                      final watchButton = Obx(
                        () => OutlinedButton(
                          key: const Key('toggle-watchlist'),
                          onPressed: () => session.toggleWatchlist(movie.id),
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
                  const SizedBox(height: 6),
                  Text(
                    'Metadata dan rating merupakan data contoh, bukan hasil API langsung.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
      ),
    );
  }
}
