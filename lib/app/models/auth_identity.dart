class AuthIdentity {
  const AuthIdentity({required this.id, required this.email});
  final String id;
  final String email;
}

class RegistrationResult {
  const RegistrationResult({this.identity});
  final AuthIdentity? identity;
  bool get needsVerification => identity == null;
}

class AuthenticationFailure implements Exception {
  const AuthenticationFailure(this.message);
  final String message;
  @override
  String toString() => message;
}
