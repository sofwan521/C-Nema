import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/review_form_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/demo_ui.dart';

class WriteReviewView extends GetView<ReviewFormController> {
  const WriteReviewView({super.key});
  @override
  Widget build(BuildContext context) {
    final movie = controller.movie;
    return Scaffold(
      appBar: const CinemaHeader(title: 'TULIS REVIEW', back: true),
      body: PageContent(
        child: movie == null
            ? const MissingMovie()
            : Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MovieIdentity(movie: movie),
                    const SizedBox(height: 22),
                    FormField<int>(
                      key: const Key('rating-field'),
                      initialValue: controller.rating.value,
                      validator: (value) =>
                          value == null || value < 1 || value > 5
                          ? 'Pilih rating 1 sampai 5.'
                          : null,
                      builder: (field) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CinemaPanel(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'RATING (1–5)',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: AppColors.gold),
                                ),
                                Wrap(
                                  children: List.generate(
                                    5,
                                    (index) => IconButton(
                                      key: Key('star-${index + 1}'),
                                      tooltip: '${index + 1} bintang',
                                      constraints: const BoxConstraints(
                                        minWidth: 40,
                                        minHeight: 44,
                                      ),
                                      onPressed: () {
                                        controller.rating.value = index + 1;
                                        field.didChange(index + 1);
                                      },
                                      icon: Icon(
                                        index < (field.value ?? 0)
                                            ? Icons.star_rounded
                                            : Icons.star_border_rounded,
                                        color: AppColors.gold,
                                        size: 28,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (field.hasError)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                field.errorText!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    CinemaField(
                      label: 'TANGGAL TONTON',
                      child: TextFormField(
                        key: const Key('watched-date'),
                        controller: controller.dateText,
                        readOnly: true,
                        onTap: () => controller.pickDate(context),
                        decoration: const InputDecoration(
                          suffixIcon: Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                          ),
                        ),
                        validator: (_) => controller.dateText.text.isEmpty
                            ? 'Tanggal tonton wajib diisi.'
                            : controller.watchedDate.isAfter(
                                controller.session.today,
                              )
                            ? 'Tanggal tidak boleh di masa depan.'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    CinemaField(
                      label: 'ULASAN',
                      child: TextFormField(
                        key: const Key('review-text'),
                        controller: controller.reviewText,
                        minLines: 4,
                        maxLines: 7,
                        maxLength: 500,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Bagaimana kesanmu setelah menonton?',
                        ),
                        validator: (value) =>
                            (value?.characters.length ?? 0) > 500
                            ? 'Ulasan maksimal 500 karakter.'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GoldButton(
                      key: const Key('save-review'),
                      label: 'Simpan Review',
                      onPressed: controller.save,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Rating wajib dipilih, tanggal tonton tidak boleh di masa depan, dan satu film hanya boleh satu review per pengguna.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const DemoNotice(),
                  ],
                ),
              ),
      ),
    );
  }
}
