import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/auth_identity.dart';
import '../services/supabase_config.dart';
import 'auth_repository.dart';

class SupabaseAuthRepository
    implements AuthRepository, PasswordRecoveryRepository {
  SupabaseAuthRepository(this.client);
  final SupabaseClient client;
  @override
  bool recoveringPassword = false;
  AuthIdentity? _identity(Session? session) {
    if (session == null || session.isExpired) return null;
    return AuthIdentity(id: session.user.id, email: session.user.email ?? '');
  }

  @override
  Stream<AuthIdentity?> get changes =>
      client.auth.onAuthStateChange.map((state) {
        if (state.event == AuthChangeEvent.passwordRecovery) {
          recoveringPassword = true;
        } else if (state.event == AuthChangeEvent.signedOut) {
          recoveringPassword = false;
        }
        return _identity(state.session);
      });

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await client.auth.resetPasswordForEmail(
        email,
        redirectTo: SupabaseConfig.verificationRedirect,
      );
    } catch (error) {
      throw _safe(error);
    }
  }

  @override
  Future<void> updatePassword(String password) async {
    try {
      await client.auth.updateUser(UserAttributes(password: password));
      recoveringPassword = false;
    } catch (error) {
      throw _safe(error);
    }
  }

  @override
  Future<AuthIdentity?> restoreSession() async {
    final session = client.auth.currentSession;
    if (session == null) return null;
    if (!session.isExpired) return _identity(session);
    try {
      return _identity((await client.auth.refreshSession()).session);
    } catch (error) {
      throw _safe(error);
    }
  }

  @override
  Future<AuthIdentity> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final result = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final identity = _identity(result.session);
      if (identity == null) {
        throw const AuthenticationFailure(
          'No active session. Verify your email, then log in again.',
        );
      }
      return identity;
    } catch (error) {
      throw _safe(error);
    }
  }

  @override
  Future<RegistrationResult> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final result = await client.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: SupabaseConfig.verificationRedirect,
      );
      return RegistrationResult(identity: _identity(result.session));
    } catch (error) {
      throw _safe(error);
    }
  }

  @override
  Future<void> resendVerification(String email) async {
    try {
      await client.auth.resend(
        type: OtpType.signup,
        email: email,
        emailRedirectTo: SupabaseConfig.verificationRedirect,
      );
    } catch (error) {
      throw _safe(error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await client.auth.signOut(scope: SignOutScope.local);
    } catch (error) {
      throw _safe(error);
    }
  }

  AuthenticationFailure _safe(Object error) {
    if (error is AuthenticationFailure) return error;
    if (error is AuthException) {
      final message = switch (error.code) {
        'invalid_credentials' => 'Incorrect email or password.',
        'email_not_confirmed' =>
          'Verify your email before logging in. Check your inbox or spam.',
        'weak_password' =>
          'Your password does not meet the security requirements.',
        'same_password' =>
          'Choose a password different from your current password.',
        'otp_expired' || 'flow_state_expired' || 'flow_state_not_found' =>
          'This reset link has expired or is invalid. Request a new reset email.',
        'over_email_send_rate_limit' =>
          'Email sending limit reached. Check your inbox or try again later.',
        'over_request_rate_limit' =>
          'Too many login attempts. Please wait and try again.',
        'signup_disabled' => 'Sign-up is currently unavailable.',
        'user_already_exists' || 'email_exists' =>
          'Unable to sign up. Try logging in or check your verification email.',
        _ =>
          'Unable to authenticate. Check your email, password and connection, then retry.',
      };
      return AuthenticationFailure(message);
    }
    return const AuthenticationFailure(
      'Unable to reach the login service. Check your connection and retry.',
    );
  }
}
