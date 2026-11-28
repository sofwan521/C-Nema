import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/movie.dart';
import '../repositories/personal_data_repository.dart';
import '../models/demo_review.dart';
import '../services/display_format.dart';
import '../routes/app_routes.dart';
import 'demo_session_controller.dart';
import 'shell_controller.dart';

class ReviewFormController extends GetxController {
  ReviewFormController(this.session);
  final DemoSessionController session;
  final formKey = GlobalKey<FormState>();
  final rating = 0.obs;
  final saving = false.obs;
  final error = ''.obs;
  final reviewText = TextEditingController();
  final dateText = TextEditingController();
  late final Movie? movie;
  late DateTime watchedDate;
  late final bool editing;
  late final int _openedGeneration;
  @override
  void onInit() {
    super.onInit();
    _openedGeneration = session.accountGeneration;
    final args = Get.arguments;
    movie = args is Movie ? args : null;
    if (movie != null) session.remember(movie!);
    final existing = movie == null ? null : session.reviewFor(movie!.id);
    editing = existing != null;
    rating.value = existing?.rating ?? 0;
    reviewText.text = existing?.text ?? '';
    watchedDate = existing?.watchedDate ?? session.today;
    dateText.text = DisplayFormat.date(watchedDate);
  }

  Future<void> pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: watchedDate,
      firstDate: DateTime(1900),
      lastDate: session.today,
      helpText: 'DATE WATCHED',
      cancelText: 'Cancel',
      confirmText: 'Select',
    );
    if (picked != null && !isClosed) {
      watchedDate = picked;
      dateText.text = DisplayFormat.date(picked);
    }
  }

  Future<void> save() async {
    if (_openedGeneration != session.accountGeneration) return;
    if (saving.value ||
        movie == null ||
        !(formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    saving.value = true;
    error.value = '';
    final generation = session.accountGeneration;
    try {
      final saved = await session.persistReview(
        DemoReview(
          movieId: movie!.id,
          rating: rating.value,
          watchedDate: watchedDate,
          text: reviewText.text.trim(),
        ),
        movie!,
        editing: editing,
      );
      if (!saved || isClosed || generation != session.accountGeneration) {
        return;
      }
      if (Get.isRegistered<ShellController>()) {
        Get.find<ShellController>().select(1);
        Get.until((route) => route.settings.name == AppRoutes.home);
      } else {
        Get.offAllNamed(AppRoutes.home);
      }
    } catch (failure) {
      if (!isClosed && generation == session.accountGeneration) {
        error.value = failure is ReviewFailure
            ? failure.message
            : 'Unable to save your review. Check your connection.';
      }
    } finally {
      if (!isClosed) saving.value = false;
    }
  }

  @override
  void onClose() {
    reviewText.dispose();
    dateText.dispose();
    super.onClose();
  }
}
