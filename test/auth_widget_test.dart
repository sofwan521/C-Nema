import 'dart:async';
import 'package:c_nema/app/app.dart';
import 'package:c_nema/app/controllers/auth_controller.dart';
import 'package:c_nema/app/controllers/demo_session_controller.dart';
import 'package:c_nema/app/models/auth_identity.dart';
import 'package:c_nema/app/routes/app_routes.dart';
import 'package:c_nema/app/services/supabase_bootstrap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'auth_test_support.dart';
import 'widget_test.dart' show tapVisible;

void main() {
  tearDown(() async => Get.reset());
  Future<FakeAuthRepository> open(
    WidgetTester tester, {
    FakeAuthRepository? repository,
  }) async {
    final fake = repository ?? FakeAuthRepository();
    addTearDown(fake.dispose);
    await tester.pumpWidget(
      CNemaApp(authentication: SupabaseBootstrap(repository: fake)),
    );
    await tester.pumpAndSettle();
    return fake;
  }

  testWidgets(
    'Configured mode removes anonymous bypass and guards Home and Detail',
    (tester) async {
      await open(tester);
      expect(find.byKey(const Key('enter-demo')), findsNothing);
      Get.toNamed(AppRoutes.home);
      await tester.pumpAndSettle();
      expect(Get.currentRoute, AppRoutes.login);
      Get.toNamed(AppRoutes.movie);
      await tester.pumpAndSettle();
      expect(Get.currentRoute, AppRoutes.login);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Signup verification remains on Login; callback restores access and Account email',
    (tester) async {
      final fake = await open(
        tester,
        repository: FakeAuthRepository()..verificationRequired = true,
      );
      await tapVisible(tester, find.byKey(const Key('toggle-register')));
      await tester.enterText(
        find.byKey(const Key('email-field')),
        'a@example.invalid',
      );
      await tester.enterText(
        find.byKey(const Key('password-field')),
        'unit-test-password',
      );
      await tester.enterText(
        find.byKey(const Key('confirm-password-field')),
        'unit-test-password',
      );
      await tapVisible(tester, find.byKey(const Key('submit-login')));
      expect(Get.currentRoute, AppRoutes.login);
      expect(find.byKey(const Key('resend-verification')), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('resend-verification')));
      expect(fake.resendCalls, 1);
      fake.events.add(userA);
      await tester.pumpAndSettle();
      expect(Get.currentRoute, AppRoutes.home);
      expect(Get.find<DemoSessionController>().reviews, isEmpty);
      await tapVisible(tester, find.byKey(const Key('tab-3')));
      expect(find.text(userA.email), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('logout')));
      await tapVisible(tester, find.byKey(const Key('confirm-demo-action')));
      expect(Get.currentRoute, AppRoutes.login);
      expect(Get.find<AuthController>().user.value, isNull);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Restored session navigates directly to Home and switching users discards old route',
    (tester) async {
      final fake = await open(
        tester,
        repository: FakeAuthRepository()..restored = userA,
      );
      expect(Get.currentRoute, AppRoutes.home);
      await tapVisible(tester, find.byKey(const Key('movie-157336')));
      await tapVisible(tester, find.byKey(const Key('write-review')));
      fake.events.add(userB);
      await tester.pumpAndSettle();
      expect(Get.currentRoute, AppRoutes.home);
      expect(find.byKey(const Key('save-review')), findsNothing);
      expect(Get.find<DemoSessionController>().reviews, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Login loading, safe error, and confirmation form avoid overflow with large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final fake = await open(tester);
      fake.loginPending = Completer<AuthIdentity>();
      await tester.enterText(
        find.byKey(const Key('email-field')),
        'a@example.invalid',
      );
      await tester.enterText(
        find.byKey(const Key('password-field')),
        'unit-test-password',
      );
      await tester.ensureVisible(find.byKey(const Key('submit-login')));
      await tester.tap(find.byKey(const Key('submit-login')));
      await tester.pump();
      expect(Get.find<AuthController>().busy.value, isTrue);
      expect(tester.takeException(), isNull);
      fake.loginPending!.completeError(
        const AuthenticationFailure('Incorrect email or password.'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Incorrect email or password.'), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('toggle-register')));
      await tester.showKeyboard(
        find.byKey(const Key('confirm-password-field')),
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      tester.view.resetViewInsets();
      tester.testTextInput.hide();
    },
  );
}
