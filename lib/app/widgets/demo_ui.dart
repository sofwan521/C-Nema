import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/demo_session_controller.dart';
import '../models/movie.dart';
import '../services/display_format.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class ReviewSyncStatus extends GetView<DemoSessionController> {
  const ReviewSyncStatus({super.key});
  @override
  Widget build(BuildContext context) => Obx(
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (controller.loadingReviews.value || controller.mutatingReview.value)
          const LinearProgressIndicator(),
        if (controller.reviewError.value.isNotEmpty) ...[
          Text(
            controller.reviewError.value,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          TextButton(
            onPressed:
                controller.loadingReviews.value ||
                    controller.mutatingReview.value
                ? null
                : controller.loadReviews,
            child: const Text('Retry'),
          ),
        ],
      ],
    ),
  );
}

class WatchlistSyncStatus extends GetView<DemoSessionController> {
  const WatchlistSyncStatus({super.key});
  @override
  Widget build(BuildContext context) => Obx(
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (controller.loadingWatchlist.value ||
            controller.mutatingWatchlist.value)
          const LinearProgressIndicator(),
        if (controller.watchlistError.value.isNotEmpty) ...[
          Text(
            controller.watchlistError.value,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          TextButton(
            onPressed:
                controller.dataMutation || controller.loadingWatchlist.value
                ? null
                : controller.loadWatchlist,
            child: const Text('Retry Watchlist'),
          ),
        ],
      ],
    ),
  );
}

class DemoNotice extends GetView<DemoSessionController> {
  const DemoNotice({
    super.key,
    this.showSync = true,
    this.showWatchSync = true,
  });
  final bool showWatchSync;
  final bool showSync;
  @override
  Widget build(BuildContext context) => Obx(
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showSync) const ReviewSyncStatus(),
        if (showWatchSync) const WatchlistSyncStatus(),
        if (controller.notice.value.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              controller.notice.value,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    ),
  );
}

class MoviePoster extends StatelessWidget {
  const MoviePoster({super.key, required this.movie, this.showTitle = false});
  final Movie movie;
  final bool showTitle;
  @override
  Widget build(BuildContext context) {
    const palettes = [
      [Color(0xFF483199), Color(0xFFB64B90)],
      [Color(0xFF116779), Color(0xFF269B7B)],
      [Color(0xFF8D342E), Color(0xFFE68C39)],
      [Color(0xFF304A95), Color(0xFF63B1D4)],
    ];
    final palette =
        palettes[switch (movie.id) {
          157336 || 666277 => 0,
          496243 || 693134 => 1,
          244786 || 872585 => 2,
          569094 => 3,
          _ => movie.id % 4,
        }];
    return Semantics(
      label: 'Poster for ${movie.title}',
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: palette,
                ),
              ),
            ),
            if (movie.posterUrl != null)
              Image.network(
                movie.posterUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
                loadingBuilder: (_, child, progress) => progress == null
                    ? child
                    : const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
              ),
            if (showTitle && movie.posterUrl != null)
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC000000)],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 10),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: showTitle
                    ? Text(
                        movie.title,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MovieIdentity extends StatelessWidget {
  const MovieIdentity({
    super.key,
    required this.movie,
    this.children = const [],
    this.onTitleTap,
    this.showMetadata = true,
  });
  final Movie movie;
  final List<Widget> children;
  final VoidCallback? onTitleTap;
  final bool showMetadata;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(width: 56, height: 82, child: MoviePoster(movie: movie)),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: onTitleTap,
              child: Text(
                movie.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (showMetadata)
              Text(
                '${movie.yearLabel} · ${movie.genreLabel}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ...children,
          ],
        ),
      ),
    ],
  );
}

class Stars extends StatelessWidget {
  const Stars({super.key, required this.rating});
  final int rating;
  @override
  Widget build(BuildContext context) => Semantics(
    label: '$rating out of 5 stars',
    child: Wrap(
      children: List.generate(
        5,
        (i) => Icon(
          i < rating ? Icons.star_rounded : Icons.star_border_rounded,
          size: 17,
          color: AppColors.gold,
        ),
      ),
    ),
  );
}

class ReviewSummary extends StatelessWidget {
  const ReviewSummary({
    super.key,
    required this.count,
    required this.average,
    this.favorite,
    this.monthly = false,
  });
  final int count;
  final double average;
  final String? favorite;
  final bool monthly;
  @override
  Widget build(BuildContext context) => CinemaPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          monthly ? 'This Month' : 'Your Stats',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final stack = MediaQuery.textScalerOf(context).scale(14) > 22;
            final children = [
              _Metric(
                value: '$count',
                inline: monthly,
                label: monthly
                    ? (count == 1 ? 'movie' : 'movies')
                    : 'Movies Reviewed',
              ),
              _Metric(
                inline: monthly,
                value: count == 0 ? '—' : DisplayFormat.rating(average),
                label: 'Average Rating',
              ),
            ];
            return stack
                ? Wrap(spacing: 24, runSpacing: 10, children: children)
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: children
                        .map((child) => Expanded(child: child))
                        .toList(),
                  );
          },
        ),
        if (favorite != null) ...[
          const SizedBox(height: 14),
          Text.rich(
            TextSpan(
              text: 'Favorite Genre: ',
              children: [
                TextSpan(
                  text: favorite,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        if (count == 0) ...[
          const SizedBox(height: 12),
          const Text('No reviews yet.'),
        ],
      ],
    ),
  );
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.value,
    required this.label,
    this.inline = false,
  });
  final String value;
  final String label;
  final bool inline;
  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      Text(
        value,
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: AppColors.gold,
        ),
      ),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ];
    return inline
        ? Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          );
  }
}

class SmallAction extends StatelessWidget {
  const SmallAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.destructive = false,
  });
  final String label;
  final VoidCallback onPressed;
  final bool destructive;
  @override
  Widget build(BuildContext context) => OutlinedButton(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 32),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      foregroundColor: destructive ? const Color(0xFFF08D9C) : AppColors.muted,
      side: BorderSide(
        color: destructive ? const Color(0xFF784052) : AppColors.border,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      textStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 12),
    ),
    onPressed: onPressed,
    child: Text(label, textAlign: TextAlign.center),
  );
}

class FilterMenu<T> extends StatelessWidget {
  const FilterMenu({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onSelected,
  });
  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onSelected;
  @override
  Widget build(BuildContext context) => PopupMenuButton<T>(
    tooltip: label,
    initialValue: value,
    onSelected: onSelected,
    itemBuilder: (_) => options.entries
        .map(
          (entry) =>
              PopupMenuItem<T>(value: entry.key, child: Text(entry.value)),
        )
        .toList(),
    child: Chip(
      label: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(label),
          const Icon(Icons.expand_more_rounded, size: 14),
        ],
      ),
    ),
  );
}

Future<bool> confirmDemoAction({
  required String title,
  required String description,
  String action = 'Delete',
}) async =>
    await Get.dialog<bool>(
      AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(description),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('confirm-demo-action'),
            onPressed: () => Get.back(result: true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

class MissingMovie extends StatelessWidget {
  const MissingMovie({super.key});
  @override
  Widget build(BuildContext context) => const CinemaPanel(
    child: Text('No movie selected. Choose a movie from Home or Watchlist.'),
  );
}
