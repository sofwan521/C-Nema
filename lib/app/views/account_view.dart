import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/demo_session_controller.dart';
import '../controllers/shell_controller.dart';
import '../widgets/common.dart';
import '../widgets/demo_ui.dart';
import '../theme/app_theme.dart';

class AccountView extends GetView<ShellController> {
  const AccountView({super.key});
  @override
  Widget build(BuildContext context) {
    final session = Get.find<DemoSessionController>();
    return PageContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Akun', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Obx(
            () => Text(
              session.email.value,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 18),
          Obx(
            () => ReviewSummary(
              count: session.reviews.length,
              average: session.average(session.reviews),
              favorite: session.favoriteGenre,
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            key: const Key('account-watchlist'),
            borderRadius: BorderRadius.circular(14),
            onTap: () => controller.select(2),
            child: CinemaPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Watchlist',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Obx(
                    () => Text(
                      '${session.watchlist.length} film menunggu ditonton ›',
                      style: const TextStyle(color: AppColors.text),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              key: const Key('logout'),
              onPressed: () async {
                if (await confirmDemoAction(
                  title: 'Keluar dari demo?',
                  description:
                      'Perubahan selama sesi akan direset. Tidak ada akun atau data yang disimpan permanen.',
                  action: 'Keluar Akun',
                )) {
                  controller.leaveDemo();
                }
              },
              child: const Text('Keluar Akun'),
            ),
          ),
          const DemoNotice(),
          const SizedBox(height: 12),
          Text(
            'Data film dan rating pada demo ini berupa contoh. Rancangan menggunakan sumber TMDB. Aplikasi ini tidak disahkan atau disertifikasi oleh TMDB.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
