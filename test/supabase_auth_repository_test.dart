import 'dart:convert';
import 'package:c_nema/app/models/auth_identity.dart';
import 'package:c_nema/app/repositories/supabase_auth_repository.dart';
import 'package:c_nema/app/services/supabase_bootstrap.dart';
import 'package:c_nema/app/services/supabase_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  Map<String, dynamic> identity() => {
    'id': 'a0000000-0000-4000-8000-000000000001',
    'aud': 'authenticated',
    'email': 'a@example.invalid',
    'app_metadata': <String, dynamic>{},
    'user_metadata': <String, dynamic>{},
    'created_at': '2026-11-01T00:00:00Z',
    'email_confirmed_at': '2026-11-01T00:00:00Z',
  };
  Map<String, dynamic> session() {
    final expiry = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600;
    String part(Object value) =>
        base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    final jwt =
        '${part({'alg': 'HS256', 'typ': 'JWT'})}.${part({'sub': identity()['id'], 'exp': expiry, 'role': 'authenticated'})}.unit-test-signature';
    return {
      'access_token': jwt,
      'token_type': 'bearer',
      'expires_in': 3600,
      'expires_at': expiry,
      'refresh_token': 'unit-test-refresh',
      'user': identity(),
    };
  }

  SupabaseClient client(Future<http.Response> Function(http.Request) handler) {
    final value = SupabaseClient(
      'https://example.supabase.co',
      'sb_publishable_unit_test_only',
      httpClient: MockClient(handler),
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    addTearDown(value.dispose);
    return value;
  }

  test(
    'SDK password login, current-session restore and logout use mocked HTTP',
    () async {
      final calls = <String>[];
      final sdk = client((request) async {
        calls.add(request.url.path);
        return request.url.path.endsWith('/logout')
            ? http.Response('', 204)
            : http.Response(
                jsonEncode(session()),
                200,
                headers: {'content-type': 'application/json'},
              );
      });
      final repository = SupabaseAuthRepository(sdk);
      final user = await repository.signIn(
        email: 'a@example.invalid',
        password: 'unit-test-password',
      );
      expect(user.email, 'a@example.invalid');
      expect((await repository.restoreSession())!.id, user.id);
      await repository.signOut();
      expect(sdk.auth.currentSession, isNull);
      expect(calls, containsAll(['/auth/v1/token', '/auth/v1/logout']));
    },
  );
  test(
    'Signup without session is treated as email verification required',
    () async {
      final sdk = client(
        (request) async => http.Response(
          jsonEncode(identity()),
          200,
          headers: {'content-type': 'application/json'},
        ),
      );
      final repository = SupabaseAuthRepository(sdk);
      final result = await repository.signUp(
        email: 'a@example.invalid',
        password: 'unit-test-password',
      );
      expect(result.needsVerification, isTrue);
      expect(sdk.auth.currentSession, isNull);
    },
  );
  test('SDK errors never expose server response details', () async {
    final sdk = client(
      (request) async => http.Response(
        jsonEncode({
          'error_code': 'invalid_credentials',
          'msg': 'private raw detail',
        }),
        400,
        headers: {'content-type': 'application/json'},
      ),
    );
    final repository = SupabaseAuthRepository(sdk);
    await expectLater(
      repository.signIn(
        email: 'a@example.invalid',
        password: 'unit-test-password',
      ),
      throwsA(
        isA<AuthenticationFailure>().having(
          (error) => error.message,
          'safe message',
          'Incorrect email or password.',
        ),
      ),
    );
  });
  for (final code in [
    'over_email_send_rate_limit',
    'over_request_rate_limit',
  ]) {
    test('Signup distinguishes $code without exposing raw response', () async {
      final sdk = client(
        (request) async => http.Response(
          jsonEncode({'error_code': code, 'msg': 'private raw detail'}),
          429,
          headers: {'content-type': 'application/json'},
        ),
      );
      final repository = SupabaseAuthRepository(sdk);
      await expectLater(
        repository.signUp(
          email: 'a@example.invalid',
          password: 'unit-test-password',
        ),
        throwsA(
          isA<AuthenticationFailure>()
              .having(
                (error) => error.message,
                'specific cause',
                contains(
                  code == 'over_email_send_rate_limit'
                      ? 'Verification email limit'
                      : 'Too many login attempts',
                ),
              )
              .having(
                (error) => error.message.contains('private raw detail'),
                'private response hidden',
                false,
              ),
        ),
      );
    });
  }
  test(
    'Missing or forbidden config preserves demo without calling SDK initialize',
    () async {
      final empty = await SupabaseBootstrap.initialize(
        const SupabaseConfig(url: '', publishableKey: ''),
      );
      expect(empty.repository, isNull);
      expect(empty.message, contains('Preview mode'));
      final secret = await SupabaseBootstrap.initialize(
        const SupabaseConfig(
          url: 'https://example.supabase.co',
          publishableKey: 'sb_secret_forbidden_in_client',
        ),
      );
      expect(secret.repository, isNull);
      expect(secret.message, isNot(contains('sb_secret_forbidden_in_client')));
    },
  );
}
