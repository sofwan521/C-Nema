import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/login_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});
  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  LoginController get controller => Get.find<LoginController>();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const CinemaHeader(),
    body: PageContent(
      child: Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Form(
          key: _formKey,
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.registering.value
                      ? 'Create an Account'
                      : 'Welcome to C-Nema',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 24),
                CinemaField(
                  label: 'EMAIL',
                  child: TextFormField(
                    key: const Key('email-field'),
                    controller: controller.email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'name@example.com',
                    ),
                    validator: (value) =>
                        RegExp(
                          r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                        ).hasMatch(value?.trim() ?? '')
                        ? null
                        : 'Enter a valid email address.',
                  ),
                ),
                const SizedBox(height: 14),
                CinemaField(
                  label: 'PASSWORD',
                  child: TextFormField(
                    key: const Key('password-field'),
                    controller: controller.password,
                    obscureText: controller.obscurePassword.value,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: controller.registering.value
                        ? TextInputAction.next
                        : TextInputAction.done,
                    decoration: InputDecoration(
                      hintText: 'At least 6 characters',
                      suffixIcon: IconButton(
                        tooltip: controller.obscurePassword.value
                            ? 'Show Password'
                            : 'Hide Password',
                        onPressed: controller.obscurePassword.toggle,
                        icon: Icon(
                          controller.obscurePassword.value
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 20,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                    validator: (value) => (value?.length ?? 0) < 6
                        ? 'Use at least 6 characters.'
                        : null,
                  ),
                ),
                if (!controller.registering.value)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      key: const Key('forgot-password'),
                      onPressed:
                          controller.auth.busy.value ||
                              controller.auth.restoring.value
                          ? null
                          : () {
                              controller.auth.clearFeedback();
                              Get.toNamed(
                                AppRoutes.forgotPassword,
                                arguments: controller.email.text.trim(),
                              );
                            },
                      child: const Text('Forgot password?'),
                    ),
                  ),
                if (controller.registering.value) ...[
                  const SizedBox(height: 14),
                  CinemaField(
                    label: 'CONFIRM PASSWORD',
                    child: TextFormField(
                      key: const Key('confirm-password-field'),
                      controller: controller.confirmation,
                      obscureText: controller.obscurePassword.value,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: InputDecoration(
                        hintText: 'Confirm your password',
                      ),
                      validator: (value) =>
                          value != controller.password.text ||
                              (value?.isEmpty ?? true)
                          ? 'Passwords do not match.'
                          : null,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                GoldButton(
                  key: const Key('submit-login'),
                  label: controller.auth.restoring.value
                      ? 'Restoring session…'
                      : controller.auth.busy.value
                      ? 'Please wait…'
                      : controller.registering.value
                      ? 'Sign Up'
                      : 'Log In',
                  onPressed:
                      controller.auth.busy.value ||
                          controller.auth.restoring.value
                      ? null
                      : () => controller.submitDemo(_formKey),
                ),
                if (controller.auth.busy.value ||
                    controller.auth.restoring.value)
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: LinearProgressIndicator(),
                  ),
                if (controller.auth.error.value.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      controller.auth.error.value,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                if (controller.auth.message.value.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(controller.auth.message.value),
                  ),
                if (controller.auth.verificationPending.value)
                  TextButton(
                    key: const Key('resend-verification'),
                    onPressed: controller.auth.busy.value
                        ? null
                        : () => controller.auth.resendVerification(
                            controller.email.text,
                          ),
                    child: const Text('Resend Verification Email'),
                  ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    key: const Key('toggle-register'),
                    onPressed: () => controller.toggleMode(formKey: _formKey),
                    child: Text(
                      controller.registering.value
                          ? 'Back to Log In'
                          : 'Create Account',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (!controller.auth.enabled)
                  TextButton(
                    key: const Key('enter-demo'),
                    onPressed: controller.enterDemo,
                    child: const Text('Preview Without an Account'),
                  ),
                if (controller.auth.configurationMessage.isNotEmpty)
                  Text(
                    controller.auth.configurationMessage,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
