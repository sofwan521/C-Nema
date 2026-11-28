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
      appBar: CinemaHeader(
        title: controller.editing ? 'EDIT REVIEW' : 'WRITE REVIEW',
        back: true,
      ),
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
                          ? 'Choose a rating from 1 to 5.'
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
                                      tooltip: index == 0
                                          ? '1 star'
                                          : '${index + 1} stars',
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
                      label: 'DATE WATCHED',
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
                            ? 'Choose a date watched.'
                            : controller.watchedDate.isAfter(
                                controller.session.today,
                              )
                            ? 'The date cannot be in the future.'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    CinemaField(
                      label: 'REVIEW',
                      child: TextFormField(
                        key: const Key('review-text'),
                        controller: controller.reviewText,
                        minLines: 4,
                        maxLines: 7,
                        maxLength: 500,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'What did you think? (optional)',
                        ),
                        validator: (value) => (value?.runes.length ?? 0) > 500
                            ? 'Reviews can contain up to 500 characters.'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Obx(
                      () => Column(
                        children: [
                          if (controller.error.value.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                controller.error.value,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                          if (controller.saving.value)
                            const LinearProgressIndicator(),
                          GoldButton(
                            key: const Key('save-review'),
                            label: controller.saving.value
                                ? 'Saving…'
                                : 'Save Review',
                            onPressed: controller.saving.value
                                ? null
                                : controller.save,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const DemoNotice(),
                  ],
                ),
              ),
      ),
    );
  }
}
