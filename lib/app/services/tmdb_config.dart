class TmdbConfig {
  const TmdbConfig({required this.readAccessToken});
  const TmdbConfig.fromEnvironment()
    : readAccessToken = const String.fromEnvironment('TMDB_READ_ACCESS_TOKEN');
  final String readAccessToken;
  bool get isConfigured => readAccessToken.trim().isNotEmpty;
  @override
  String toString() => 'TmdbConfig(configured: $isConfigured)';
}
