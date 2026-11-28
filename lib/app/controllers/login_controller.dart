import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import 'demo_session_controller.dart';
import 'auth_controller.dart';

class LoginController extends GetxController {
  LoginController(this.session, this.auth);
  final DemoSessionController session;
  final AuthController auth;
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmation = TextEditingController();
  final registering = false.obs;
  final obscurePassword = true.obs;

  void toggleMode({GlobalKey<FormState>? formKey}) {
    if (auth.busy.value || auth.restoring.value) return;
    auth.clearFeedback();
    registering.toggle();
    formKey?.currentState?.reset();
    confirmation.clear();
  }

  Future<void> submitDemo(GlobalKey<FormState> formKey) async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (auth.enabled) {
      if (registering.value) {
        await auth.signUp(email.text, password.text);
      } else {
        await auth.signIn(email.text, password.text);
      }
      if (!isClosed) {
        password.clear();
        confirmation.clear();
      }
      return;
    }
    session.reset(demoEmail: email.text.trim());
    navigateToDemo();
  }

  void enterDemo() {
    if (auth.enabled) return;
    session.reset();
    navigateToDemo();
  }

  void navigateToDemo() {
    FocusManager.instance.primaryFocus?.unfocus();
    Get.offAllNamed(AppRoutes.home);
  }

  @override
  void onClose() {
    email.dispose();
    password.dispose();
    confirmation.dispose();
    super.onClose();
  }
}
