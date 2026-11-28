import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/demo_session_controller.dart';
import '../controllers/shell_controller.dart';
import '../widgets/common.dart';
import '../services/display_format.dart';
import '../widgets/demo_ui.dart';
import '../theme/app_theme.dart';
import '../controllers/auth_controller.dart';

class AccountView extends GetView<ShellController> {
  const AccountView({super.key});
  @override
  Widget build(BuildContext context) {
    final session = Get.find<DemoSessionController>();
    final auth = Get.find<AuthController>();
    return PageContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Account', style: Theme.of(context).textTheme.headlineMedium),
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
          Obx(
            () => Text(
              'Reviews this month: ${session.monthlyReviews.length}',
              style: Theme.of(context).textTheme.bodySmall,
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
                      '${DisplayFormat.movies(session.watchlist.length)} to watch \u203a',
                      style: const TextStyle(color: AppColors.text),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (!auth.portfolioDemo)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                key: const Key('logout'),
                onPressed: () async {
                  if (auth.busy.value) return;
                  if (await confirmDemoAction(
                    title: auth.enabled ? 'Log Out?' : 'Log Out?',
                    description: auth.enabled
                        ? 'Your saved reviews and watchlist will be here when you return.'
                        : 'Preview changes will be cleared.',
                    action: 'Log Out',
                  )) {
                    await controller.leaveDemo();
                  }
                },
                child: const Text('Log Out'),
              ),
            ),
          Obx(
            () => auth.busy.value
                ? const LinearProgressIndicator()
                : const SizedBox.shrink(),
          ),
          Obx(
            () => auth.error.value.isEmpty
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      auth.error.value,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
          ),
          const DemoNotice(),
          const SizedBox(height: 12),
          Text(
            'This product uses the TMDB API but is not endorsed or certified by TMDB.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
