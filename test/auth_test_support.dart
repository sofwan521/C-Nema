import 'dart:async';
import 'package:c_nema/app/models/auth_identity.dart';
import 'package:c_nema/app/repositories/auth_repository.dart';

const userA = AuthIdentity(
  id: 'a0000000-0000-4000-8000-000000000001',
  email: 'a@example.invalid',
);
const userB = AuthIdentity(
  id: 'b0000000-0000-4000-8000-000000000002',
  email: 'b@example.invalid',
);

class FakeAuthRepository implements AuthRepository {
  final events = StreamController<AuthIdentity?>.broadcast(sync: true);
  AuthIdentity? restored;
  AuthIdentity loginIdentity = userA;
  bool verificationRequired = false;
  Object? failure;
  Completer<AuthIdentity?>? restorePending;
  Completer<AuthIdentity>? loginPending;
  var loginCalls = 0;
  var resendCalls = 0;
  @override
  Stream<AuthIdentity?> get changes => events.stream;
  @override
  Future<AuthIdentity?> restoreSession() async {
    if (failure != null) throw failure!;
    return restorePending?.future ?? restored;
  }

  @override
  Future<AuthIdentity> signIn({
    required String email,
    required String password,
  }) async {
    loginCalls++;
    if (failure != null) throw failure!;
    final identity =
        await (loginPending?.future ?? Future.value(loginIdentity));
    events.add(identity);
    return identity;
  }

  @override
  Future<RegistrationResult> signUp({
    required String email,
    required String password,
  }) async {
    if (failure != null) throw failure!;
    if (verificationRequired) return const RegistrationResult();
    events.add(loginIdentity);
    return RegistrationResult(identity: loginIdentity);
  }

  @override
  Future<void> signOut() async {
    if (failure != null) throw failure!;
    events.add(null);
  }

  @override
  Future<void> resendVerification(String email) async {
    if (failure != null) throw failure!;
    resendCalls++;
  }

  Future<void> dispose() => events.close();
}
