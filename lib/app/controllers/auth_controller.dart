import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../models/auth_identity.dart';
import '../repositories/auth_repository.dart';
import '../routes/app_routes.dart';
import 'demo_session_controller.dart';

class AuthController extends GetxController {
  AuthController({
    required this.demoSession,
    this.repository,
    this.configurationMessage = '',
    this.navigate = true,
    this.portfolioDemo = false,
  });
  final DemoSessionController demoSession;
  final AuthRepository? repository;
  final String configurationMessage;
  final bool portfolioDemo;
  final bool navigate;
  final user = Rxn<AuthIdentity>();
  final restoring = false.obs;
  final busy = false.obs;
  final error = ''.obs;
  final message = ''.obs;
  final verificationPending = false.obs;
  final recoveringPassword = false.obs;
  PasswordRecoveryRepository? get passwordRecovery {
    final source = repository;
    return source is PasswordRecoveryRepository
        ? source as PasswordRecoveryRepository
        : null;
  }

  StreamSubscription<AuthIdentity?>? _subscription;
  int _events = 0;
  int _navigation = 0;
  bool _resetProtectedStack = false;
  bool get enabled => repository != null;
  bool get mayEnter =>
      !enabled ||
      !restoring.value && !recoveringPassword.value && user.value != null;

  @override
  void onInit() {
    super.onInit();
    if (!enabled) return;
    demoSession.clearForAccount();
    restoring.value = true;
    _subscription = repository!.changes.listen(
      (identity) {
        _events++;
        _accept(identity);
      },
      onError: (Object _, StackTrace _) {
        _events++;
        error.value =
            'Your session could not be refreshed. Please log in again.';
        _accept(null);
      },
    );
    _restore();
  }

  Future<void> _restore() async {
    final revision = _events;
    try {
      final identity = await repository!.restoreSession();
      if (!isClosed && revision == _events) _accept(identity);
    } catch (_) {
      if (!isClosed && revision == _events) {
        error.value =
            'Your session could not be restored. Please log in again.';
        _accept(null);
      }
    } finally {
      if (!isClosed) {
        restoring.value = false;
        _route();
      }
    }
  }

  void _accept(AuthIdentity? identity) {
    if (isClosed) return;
    recoveringPassword.value =
        identity != null && (passwordRecovery?.recoveringPassword ?? false);
    final changed = user.value?.id != identity?.id;
    if (changed) {
      demoSession.clearForAccount(
        email: identity?.email ?? '',
        userId: identity?.id,
      );
      if (identity != null) unawaited(demoSession.loadPersonalData());
      _resetProtectedStack = identity != null;
    }
    user.value = identity;
    if (identity != null) demoSession.email.value = identity.email;
    _route();
  }

  void _route() {
    if (!navigate || !enabled || restoring.value) return;
    final revision = ++_navigation;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isClosed || revision != _navigation) return;
      if (Get.key.currentState == null) {
        _route();
        return;
      }
      final target = recoveringPassword.value
          ? AppRoutes.resetPassword
          : user.value == null
          ? AppRoutes.login
          : AppRoutes.home;
      final reset = _resetProtectedStack;
      if (target == AppRoutes.home &&
          !reset &&
          Get.currentRoute != AppRoutes.login &&
          Get.currentRoute != AppRoutes.resetPassword &&
          Get.currentRoute.isNotEmpty) {
        return;
      }
      _resetProtectedStack = false;
      if (reset || Get.currentRoute != target) Get.offAllNamed(target);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void clearFeedback() {
    error.value = '';
    message.value = '';
    verificationPending.value = false;
  }

  Future<void> sendPasswordReset(String email) async {
    if (busy.value || restoring.value) return;
    clearFeedback();
    final recovery = passwordRecovery;
    if (recovery == null) {
      error.value =
          'Password reset is unavailable. Check your account service configuration.';
      return;
    }
    busy.value = true;
    try {
      await recovery.sendPasswordReset(email.trim());
      message.value =
          'If an account exists for this email, a password reset link has been sent. Check your inbox or spam and open the link on this device.';
    } catch (failure) {
      error.value = _safeMessage(failure);
    } finally {
      if (!isClosed) busy.value = false;
    }
  }

  Future<bool> updatePassword(String password) async {
    if (busy.value || restoring.value) return false;
    clearFeedback();
    final recovery = passwordRecovery;
    if (recovery == null || !recoveringPassword.value || user.value == null) {
      error.value = 'Open a valid password reset link from your email first.';
      return false;
    }
    busy.value = true;
    try {
      await recovery.updatePassword(password);
      recoveringPassword.value = false;
      _resetProtectedStack = true;
      _route();
      return true;
    } catch (failure) {
      error.value = _safeMessage(failure);
      return false;
    } finally {
      if (!isClosed) busy.value = false;
    }
  }

  Future<void> signIn(String email, String password) async {
    if (!enabled || busy.value || restoring.value) return;
    busy.value = true;
    clearFeedback();
    try {
      _accept(
        await repository!.signIn(email: email.trim(), password: password),
      );
    } catch (failure) {
      error.value = _safeMessage(failure);
    } finally {
      if (!isClosed) busy.value = false;
    }
  }

  Future<void> signUp(String email, String password) async {
    if (!enabled || busy.value || restoring.value) return;
    busy.value = true;
    clearFeedback();
    try {
      final result = await repository!.signUp(
        email: email.trim(),
        password: password,
      );
      if (result.identity != null) {
        _accept(result.identity);
      } else {
        verificationPending.value = true;
        message.value =
            'If this address is eligible, a verification email has been sent. Check your inbox or spam, verify your email, then log in.';
      }
    } catch (failure) {
      error.value = _safeMessage(failure);
    } finally {
      if (!isClosed) busy.value = false;
    }
  }

  Future<void> resendVerification(String email) async {
    if (!enabled || busy.value || email.trim().isEmpty) return;
    busy.value = true;
    error.value = '';
    try {
      await repository!.resendVerification(email.trim());
      message.value =
          'If eligible, a verification email has been resent. Check your inbox or spam.';
    } catch (failure) {
      error.value = _safeMessage(failure);
    } finally {
      if (!isClosed) busy.value = false;
    }
  }

  Future<void> signOut() async {
    if (!enabled || busy.value) return;
    busy.value = true;
    clearFeedback();
    try {
      await repository!.signOut();
      _accept(null);
    } catch (failure) {
      error.value = _safeMessage(failure);
    } finally {
      if (!isClosed) busy.value = false;
    }
  }

  String _safeMessage(Object error) => error is AuthenticationFailure
      ? error.message
      : 'Unable to log in. Check your connection and try again.';
  @override
  void onClose() {
    _navigation++;
    _subscription?.cancel();
    super.onClose();
  }
}
