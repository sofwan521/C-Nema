import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import 'demo_session_controller.dart';

class LoginController extends GetxController {
  LoginController(this.session);
  final DemoSessionController session;
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmation = TextEditingController();
  final registering = false.obs;
  final obscurePassword = true.obs;

  void toggleMode() {
    registering.toggle();
    formKey.currentState?.reset();
    confirmation.clear();
  }

  void submitDemo() {
    if (!(formKey.currentState?.validate() ?? false)) return;
    session.reset(demoEmail: email.text.trim());
    navigateToDemo();
  }

  void enterDemo() {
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
