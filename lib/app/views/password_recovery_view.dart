import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/common.dart';

class PasswordRecoveryView extends StatefulWidget {
  const PasswordRecoveryView({super.key, this.reset = false});
  final bool reset;

  @override
  State<PasswordRecoveryView> createState() => _PasswordRecoveryViewState();
}

class _PasswordRecoveryViewState extends State<PasswordRecoveryView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _auth = Get.find<AuthController>();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    final email = Get.arguments;
    if (!widget.reset && email is String) _email.text = email;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (widget.reset) {
      final updated = await _auth.updatePassword(_password.text);
      if (mounted && updated) {
        _password.clear();
        _confirmation.clear();
      }
    } else {
      await _auth.sendPasswordReset(_email.text);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const CinemaHeader(),
    body: PageContent(
      child: Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Form(
          key: _formKey,
          child: Obx(() {
            final busy = _auth.busy.value || _auth.restoring.value;
            final validRecovery =
                !widget.reset || _auth.recoveringPassword.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.reset ? 'Reset Password' : 'Forgot Password?',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  widget.reset
                      ? 'Choose a new password for your account.'
                      : 'Enter your account email. We will send a link to reset your password. Open it on this device.',
                ),
                const SizedBox(height: 24),
                if (!widget.reset)
                  CinemaField(
                    label: 'EMAIL',
                    child: TextFormField(
                      key: const Key('reset-email-field'),
                      controller: _email,
                      enabled: !busy,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        hintText: 'name@example.com',
                      ),
                      validator: (value) =>
                          RegExp(
                            r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                          ).hasMatch(value?.trim() ?? '')
                          ? null
                          : 'Enter a valid email address.',
                      onFieldSubmitted: (_) {
                        if (!busy) _submit();
                      },
                    ),
                  ),
                if (widget.reset && validRecovery) ...[
                  CinemaField(
                    label: 'NEW PASSWORD',
                    child: TextFormField(
                      key: const Key('new-password-field'),
                      controller: _password,
                      enabled: !busy,
                      obscureText: _obscure,
                      autocorrect: false,
                      enableSuggestions: false,
                      autofillHints: const [AutofillHints.newPassword],
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: 'At least 6 characters',
                        suffixIcon: IconButton(
                          tooltip: _obscure ? 'Show Password' : 'Hide Password',
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (value) => (value?.length ?? 0) < 6
                          ? 'Use at least 6 characters.'
                          : null,
                    ),
                  ),
                  const SizedBox(height: 14),
                  CinemaField(
                    label: 'CONFIRM NEW PASSWORD',
                    child: TextFormField(
                      key: const Key('confirm-new-password-field'),
                      controller: _confirmation,
                      enabled: !busy,
                      obscureText: _obscure,
                      autocorrect: false,
                      enableSuggestions: false,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        hintText: 'Confirm your new password',
                      ),
                      validator: (value) =>
                          value == _password.text &&
                              (value?.isNotEmpty ?? false)
                          ? null
                          : 'Passwords do not match.',
                      onFieldSubmitted: (_) {
                        if (!busy) _submit();
                      },
                    ),
                  ),
                ],
                if (!validRecovery)
                  const Text(
                    'Open a valid reset link from your email, or request a new link from the login screen.',
                  ),
                const SizedBox(height: 20),
                GoldButton(
                  key: const Key('submit-password-reset'),
                  label: busy
                      ? 'Please wait...'
                      : widget.reset
                      ? 'Save New Password'
                      : 'Send Reset Link',
                  onPressed: busy || !validRecovery ? null : _submit,
                ),
                if (busy)
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: LinearProgressIndicator(),
                  ),
                if (_auth.error.value.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _auth.error.value,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                if (_auth.message.value.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(_auth.message.value),
                  ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: busy
                      ? null
                      : () async {
                          if (widget.reset && _auth.user.value != null) {
                            await _auth.signOut();
                          } else {
                            _auth.clearFeedback();
                            Get.offAllNamed(AppRoutes.login);
                          }
                        },
                  child: const Text('Back to Log In'),
                ),
              ],
            );
          }),
        ),
      ),
    ),
  );
}
