import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/movie.dart';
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
  final reviewText = TextEditingController();
  final dateText = TextEditingController();
  late final Movie? movie;
  late DateTime watchedDate;
  late final bool editing;
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    movie = args is Movie ? args : null;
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
      helpText: 'TANGGAL TONTON',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked != null && !isClosed) {
      watchedDate = picked;
      dateText.text = DisplayFormat.date(picked);
    }
  }

  void save() {
    if (movie == null || !(formKey.currentState?.validate() ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();
    session.saveReview(
      DemoReview(
        movieId: movie!.id,
        rating: rating.value,
        watchedDate: watchedDate,
        text: reviewText.text.trim(),
      ),
    );
    if (Get.isRegistered<ShellController>()) {
      Get.find<ShellController>().select(1);
      Get.until((route) => route.settings.name == AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.home);
    }
  }

  @override
  void onClose() {
    reviewText.dispose();
    dateText.dispose();
    super.onClose();
  }
}
