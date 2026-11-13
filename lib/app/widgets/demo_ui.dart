import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/demo_session_controller.dart';
import '../models/movie.dart';
import '../services/display_format.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class DemoNotice extends GetView<DemoSessionController> {
  const DemoNotice({super.key});
  @override
  Widget build(BuildContext context) => Obx(
    () => Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Text(
        controller.notice.value.isEmpty
            ? 'Mode demo • perubahan hanya selama sesi'
            : controller.notice.value,
        style: Theme.of(context).textTheme.bodySmall,
      ),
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
        palettes[(movie.id == 7
                ? 0
                : movie.id == 6
                ? 1
                : movie.id == 5
                ? 2
                : movie.id - 1) %
            4];
    return Semantics(
      label: 'Poster contoh ${movie.title}',
      image: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: palette,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Align(
            alignment: Alignment.bottomLeft,
            child: showTitle
                ? Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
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
                '${movie.year} · ${movie.genres}',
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
    label: '$rating dari 5 bintang',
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
          monthly ? 'Reviewmu bulan ini' : 'Ringkasan',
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
                label: monthly ? 'film' : 'film direview',
              ),
              _Metric(
                inline: monthly,
                value: count == 0 ? '—' : DisplayFormat.rating(average),
                label: monthly ? 'rata-rata' : 'rata-rata rating',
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
              text: 'Genre favorit: ',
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
          const Text('Mulai dengan menulis review pertamamu.'),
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
  String action = 'Hapus dari demo',
}) async =>
    await Get.dialog<bool>(
      AlertDialog(
        title: Text(title),
        content: Text(description),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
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
    child: Text(
      'Film belum dipilih. Kembali dan pilih film dari Beranda atau Watchlist.',
    ),
  );
}
