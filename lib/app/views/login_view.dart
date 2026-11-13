import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/login_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const CinemaHeader(),
    body: PageContent(
      child: Padding(
        padding: const EdgeInsets.only(top: 36),
        child: Form(
          key: controller.formKey,
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ulas. Simpan. Temukan.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  controller.registering.value
                      ? 'Mulai cerita filmmu'
                      : 'Selamat datang di C-Nema',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Catat setiap film yang kamu tonton dan nilai dengan caramu sendiri.',
                ),
                const SizedBox(height: 28),
                CinemaField(
                  label: 'EMAIL',
                  child: TextFormField(
                    key: const Key('email-field'),
                    controller: controller.email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'nama@email.com',
                    ),
                    validator: (value) =>
                        RegExp(
                          r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                        ).hasMatch(value?.trim() ?? '')
                        ? null
                        : 'Masukkan email yang valid.',
                  ),
                ),
                const SizedBox(height: 14),
                CinemaField(
                  label: 'KATA SANDI',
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
                      hintText: 'Minimal 6 karakter',
                      suffixIcon: IconButton(
                        tooltip: controller.obscurePassword.value
                            ? 'Tampilkan kata sandi'
                            : 'Sembunyikan kata sandi',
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
                        ? 'Kata sandi minimal 6 karakter.'
                        : null,
                  ),
                ),
                if (controller.registering.value) ...[
                  const SizedBox(height: 14),
                  CinemaField(
                    label: 'KONFIRMASI KATA SANDI',
                    child: TextFormField(
                      key: const Key('confirm-password-field'),
                      controller: controller.confirmation,
                      obscureText: controller.obscurePassword.value,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: const InputDecoration(
                        hintText: 'Ulangi kata sandi contoh',
                      ),
                      validator: (value) =>
                          value != controller.password.text ||
                              (value?.isEmpty ?? true)
                          ? 'Konfirmasi kata sandi belum cocok.'
                          : null,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                GoldButton(
                  key: const Key('submit-login'),
                  label: controller.registering.value ? 'Daftar' : 'Masuk',
                  onPressed: controller.submitDemo,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    key: const Key('toggle-register'),
                    onPressed: controller.toggleMode,
                    child: Text(
                      controller.registering.value
                          ? 'Kembali ke masuk'
                          : 'Daftar akun baru',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Demo UI saja. Akun dan perubahan tidak disimpan permanen. Gunakan email dan kata sandi contoh.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                TextButton(
                  key: const Key('enter-demo'),
                  onPressed: controller.enterDemo,
                  child: const Text('Jelajahi demo tanpa akun'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
