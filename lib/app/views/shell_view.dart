import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/shell_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'account_view.dart';
import 'home_view.dart';
import 'review_history_view.dart';
import 'watchlist_view.dart';

class ShellView extends GetView<ShellController> {
  const ShellView({super.key});
  static const labels = ['Home', 'History', 'Watchlist', 'Account'];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const CinemaHeader(),
    body: Obx(
      () => IndexedStack(
        index: controller.selectedIndex.value,
        children: const [
          HomeView(),
          ReviewHistoryView(),
          WatchlistView(),
          AccountView(),
        ],
      ),
    ),
    bottomNavigationBar: DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.header,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Obx(
            () => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(labels.length, (index) {
                final selected = controller.selectedIndex.value == index;
                return Expanded(
                  child: Semantics(
                    selected: selected,
                    child: TextButton(
                      key: Key('tab-$index'),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 6,
                        ),
                        minimumSize: const Size(0, 48),
                        foregroundColor: selected
                            ? AppColors.text
                            : AppColors.muted,
                        backgroundColor: selected
                            ? AppColors.violet
                            : Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      onPressed: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        controller.select(index);
                      },
                      child: Text(
                        labels[index],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    ),
  );
}
