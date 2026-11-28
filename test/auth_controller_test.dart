import 'dart:async';
import 'package:c_nema/app/controllers/auth_controller.dart';
import 'package:c_nema/app/controllers/demo_session_controller.dart';
import 'package:c_nema/app/models/auth_identity.dart';
import 'package:c_nema/app/models/demo_review.dart';
import 'package:c_nema/app/repositories/demo_movie_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'auth_test_support.dart';

void main() {
  tearDown(() async => Get.reset());
  Future<(AuthController, DemoSessionController, FakeAuthRepository)> setup({
    bool restore = false,
  }) async {
    final session = DemoSessionController(DemoMovieRepository());
    final repository = FakeAuthRepository()..restored = restore ? userA : null;
    addTearDown(repository.dispose);
    final controller = Get.put(
      AuthController(
        demoSession: session,
        repository: repository,
        navigate: false,
      ),
    );
    await Future<void>.value();
    return (controller, session, repository);
  }

  testWidgets(
    'Restored session unlocks protected routes and starts with empty private data',
    (tester) async {
      final (auth, session, _) = await setup(restore: true);
      expect(auth.mayEnter, isTrue);
      expect(auth.user.value!.id, userA.id);
      expect(session.reviews, isEmpty);
      expect(session.watchlist, isEmpty);
      expect(session.email.value, userA.email);
      expect(session.isPrivateAccount, isTrue);
    },
  );
  testWidgets('Email confirmation blocks access until a real session exists', (
    tester,
  ) async {
    final (auth, session, repository) = await setup();
    repository.verificationRequired = true;
    await auth.signUp('a@example.invalid', 'unit-test-password');
    expect(auth.verificationPending.value, isTrue);
    expect(auth.mayEnter, isFalse);
    expect(session.reviews, isEmpty);
    await auth.resendVerification('a@example.invalid');
    expect(repository.resendCalls, 1);
    repository.events.add(userA);
    await tester.pump();
    expect(auth.mayEnter, isTrue);
  });
  testWidgets(
    'Duplicate login is blocked while loading and errors are sanitized',
    (tester) async {
      final (auth, _, repository) = await setup();
      repository.loginPending = Completer<AuthIdentity>();
      final first = auth.signIn('a@example.invalid', 'unit-test-password');
      await auth.signIn('a@example.invalid', 'unit-test-password');
      expect(auth.busy.value, isTrue);
      expect(repository.loginCalls, 1);
      repository.loginPending!.complete(userA);
      await first;
      expect(auth.busy.value, isFalse);
      repository.failure = StateError('private raw detail');
      await auth.signOut();
      expect(auth.error.value, isNot(contains('private raw detail')));
      expect(auth.user.value!.id, userA.id);
    },
  );
  testWidgets(
    'Switching users clears temporary data; refresh for same user preserves it',
    (tester) async {
      final (auth, session, repository) = await setup(restore: true);
      session.remember(session.repository.movies.first);
      session.reviews.add(
        DemoReview(
          movieId: 157336,
          rating: 4,
          watchedDate: session.today,
          text: 'A private temporary review',
        ),
      );
      repository.events.add(
        const AuthIdentity(
          id: 'a0000000-0000-4000-8000-000000000001',
          email: 'a@example.invalid',
        ),
      );
      expect(session.reviews.length, 1);
      repository.events.add(userB);
      expect(auth.user.value!.id, userB.id);
      expect(session.reviews, isEmpty);
      expect(session.watchlist, isEmpty);
      expect(session.email.value, userB.email);
      await auth.signOut();
      expect(auth.user.value, isNull);
      expect(auth.mayEnter, isFalse);
      expect(session.email.value, isEmpty);
    },
  );
  testWidgets('Auth stream errors fail closed without an uncaught exception', (
    tester,
  ) async {
    final (auth, _, repository) = await setup(restore: true);
    repository.events.addError(StateError('private refresh detail'));
    await tester.pump();
    expect(auth.mayEnter, isFalse);
    expect(auth.error.value, isNot(contains('private refresh detail')));
    expect(tester.takeException(), isNull);
  });
  testWidgets('A stale startup restore cannot overwrite a newer auth event', (
    tester,
  ) async {
    final session = DemoSessionController(DemoMovieRepository());
    final repository = FakeAuthRepository()
      ..restorePending = Completer<AuthIdentity?>();
    addTearDown(repository.dispose);
    final auth = Get.put(
      AuthController(
        demoSession: session,
        repository: repository,
        navigate: false,
      ),
    );
    expect(auth.restoring.value, isTrue);
    repository.events.add(userB);
    repository.restorePending!.complete(null);
    await tester.pump();
    expect(auth.user.value!.id, userB.id);
    expect(auth.mayEnter, isTrue);
  });
}
