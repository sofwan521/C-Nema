import '../models/auth_identity.dart';

abstract class PasswordRecoveryRepository {
  bool get recoveringPassword;
  Future<void> sendPasswordReset(String email);
  Future<void> updatePassword(String password);
}

abstract class AuthRepository {
  Stream<AuthIdentity?> get changes;
  Future<AuthIdentity?> restoreSession();
  Future<AuthIdentity> signIn({
    required String email,
    required String password,
  });
  Future<RegistrationResult> signUp({
    required String email,
    required String password,
  });
  Future<void> resendVerification(String email);
  Future<void> signOut();
}
