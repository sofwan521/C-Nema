import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/auth_identity.dart';
import '../repositories/auth_repository.dart';
import '../repositories/supabase_auth_repository.dart';
import 'supabase_config.dart';

class SupabaseBootstrap {
  const SupabaseBootstrap({this.repository, this.client, this.message = ''});
  final AuthRepository? repository;
  final SupabaseClient? client;
  final String message;
  static Future<SupabaseBootstrap> initialize(SupabaseConfig config) async {
    if (!config.isConfigured) {
      return SupabaseBootstrap(
        message: config.hasAnyValue
            ? 'Account services are not configured. Preview mode is available.'
            : 'Account services are not configured. Preview mode is available.',
      );
    }
    try {
      await Supabase.initialize(
        url: config.url.trim(),
        publishableKey: config.publishableKey.trim(),
        debug: false,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      final client = Supabase.instance.client;
      return SupabaseBootstrap(
        repository: SupabaseAuthRepository(client),
        client: client,
      );
    } catch (_) {
      // Configured mode stays fail-closed, never turns into an anonymous bypass.
      const message =
          'Unable to start account services. Check your connection and reopen the app.';
      return const SupabaseBootstrap(
        repository: _UnavailableAuthRepository(),
        message: message,
      );
    }
  }
}

class _UnavailableAuthRepository implements AuthRepository {
  const _UnavailableAuthRepository();
  static const failure = AuthenticationFailure(
    'Account services are unavailable. Reopen the app and try again.',
  );
  @override
  Stream<AuthIdentity?> get changes => const Stream.empty();
  @override
  Future<AuthIdentity?> restoreSession() async => throw failure;
  @override
  Future<AuthIdentity> signIn({
    required String email,
    required String password,
  }) async => throw failure;
  @override
  Future<RegistrationResult> signUp({
    required String email,
    required String password,
  }) async => throw failure;
  @override
  Future<void> resendVerification(String email) async => throw failure;
  @override
  Future<void> signOut() async => throw failure;
}
