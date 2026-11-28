class TmdbImageConfiguration {
  const TmdbImageConfiguration({
    required this.baseUrl,
    required this.posterSize,
  });
  // Documented TMDB CDN fallback if /configuration is temporarily unavailable.
  static const fallback = TmdbImageConfiguration(
    baseUrl: 'https://image.tmdb.org/t/p/',
    posterSize: 'w500',
  );
  final String baseUrl;
  final String posterSize;
  factory TmdbImageConfiguration.fromJson(Map<String, dynamic> json) {
    final images = json['images'];
    if (images is! Map) {
      throw const FormatException('Invalid image configuration');
    }
    final base = images['secure_base_url'];
    final sizes = images['poster_sizes'];
    if (base is! String ||
        Uri.tryParse(base)?.scheme != 'https' ||
        Uri.tryParse(base)?.host != 'image.tmdb.org' ||
        sizes is! List ||
        sizes.isEmpty) {
      throw const FormatException('Invalid image configuration');
    }
    final available = sizes
        .whereType<String>()
        .where((size) => RegExp(r'^w\d+$').hasMatch(size))
        .toList();
    final size = available.contains('w500')
        ? 'w500'
        : available.isNotEmpty
        ? available.last
        : 'original';
    return TmdbImageConfiguration(
      baseUrl: base.endsWith('/') ? base : '$base/',
      posterSize: size,
    );
  }
  String? posterUrl(String? path) {
    if (path == null || !RegExp(r'^/[a-zA-Z0-9_.-]+$').hasMatch(path)) {
      return null;
    }
    return '$baseUrl$posterSize$path';
  }
}
