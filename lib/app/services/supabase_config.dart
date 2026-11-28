class SupabaseConfig {
  const SupabaseConfig({required this.url, required this.publishableKey});
  const SupabaseConfig.fromEnvironment()
    : url = const String.fromEnvironment('SUPABASE_URL'),
      publishableKey = const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  final String url;
  final String publishableKey;
  bool get hasAnyValue =>
      url.trim().isNotEmpty || publishableKey.trim().isNotEmpty;
  bool get isConfigured {
    final uri = Uri.tryParse(url.trim());
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        uri.query.isEmpty &&
        uri.fragment.isEmpty &&
        publishableKey.startsWith('sb_publishable_') &&
        publishableKey.length > 20;
  }

  static const verificationRedirect = 'io.cnema.app://login-callback/';
  @override
  String toString() => 'SupabaseConfig(configured: $isConfigured)';
}
