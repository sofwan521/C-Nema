import 'package:c_nema/app/app.dart';
import 'package:c_nema/app/controllers/demo_session_controller.dart';
import 'package:c_nema/app/controllers/review_form_controller.dart';
import 'package:c_nema/app/controllers/history_controller.dart';
import 'package:c_nema/app/controllers/home_controller.dart';
import 'package:c_nema/app/controllers/shell_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openDemo(WidgetTester tester) async {
  await tester.pumpWidget(const CNemaApp());
  await tester.pumpAndSettle();
  await tapVisible(tester, find.byKey(const Key('enter-demo')));
}

void main() {
  tearDown(() async => Get.reset());

  testWidgets(
    'Registration validates email, password and confirmation without real auth',
    (tester) async {
      await tester.pumpWidget(const CNemaApp());
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('submit-login')));
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(find.text('Use at least 6 characters.'), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('toggle-register')));
      expect(find.byKey(const Key('confirm-password-field')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('email-field')),
        'film@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('password-field')),
        'contoh123',
      );
      await tester.enterText(
        find.byKey(const Key('confirm-password-field')),
        'berbeda',
      );
      await tapVisible(tester, find.byKey(const Key('submit-login')));
      expect(find.text('Passwords do not match.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('confirm-password-field')),
        'contoh123',
      );
      await tapVisible(tester, find.byKey(const Key('submit-login')));
      expect(find.text('Discover Movies'), findsOneWidget);
      expect(Get.find<DemoSessionController>().email.value, 'film@example.com');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Seven screens open and selected films retain their own metadata',
    (tester) async {
      await openDemo(tester);
      await tapVisible(tester, find.byKey(const Key('movie-496243')));
      expect(find.text('Parasite (2019)'), findsOneWidget);
      expect(find.text('132 min'), findsOneWidget);
      expect(find.text('8.5 / 10'), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('write-review')));
      expect(find.text('EDIT REVIEW'), findsOneWidget);
      expect(Get.find<ReviewFormController>().movie!.id, 496243);
      expect(Get.find<ReviewFormController>().rating.value, 4);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      for (var index = 1; index < 4; index++) {
        await tapVisible(tester, find.byKey(Key('tab-$index')));
        expect(Get.find<ShellController>().selectedIndex.value, index);
        expect(tester.takeException(), isNull);
      }
      await tapVisible(tester, find.byKey(const Key('account-watchlist')));
      expect(Get.find<ShellController>().selectedIndex.value, 2);
    },
  );

  testWidgets(
    'Home categories differ, local search covers the catalog and survives tab changes',
    (tester) async {
      await openDemo(tester);
      await tapVisible(tester, find.text('Popular'));
      expect(Get.find<HomeController>().visibleMovies.first.id, 569094);
      await tapVisible(tester, find.text('Top Rated'));
      expect(Get.find<HomeController>().visibleMovies.first.id, 496243);
      await tester.enterText(
        find.byKey(const Key('movie-search')),
        'past lives',
      );
      await tester.pumpAndSettle();
      expect(find.text('Past Lives'), findsOneWidget);
      expect(find.text('Interstellar'), findsNothing);
      await tapVisible(tester, find.byKey(const Key('tab-1')));
      await tapVisible(tester, find.byKey(const Key('tab-0')));
      expect(find.text('Past Lives'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('movie-search')),
        'tidak-ada',
      );
      await tester.pumpAndSettle();
      expect(find.text('No movies found.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Review form validates stars and date, limits text, and updates shared demo state',
    (tester) async {
      await openDemo(tester);
      final session = Get.find<DemoSessionController>();
      await tapVisible(tester, find.byKey(const Key('tab-2')));
      await tapVisible(tester, find.byKey(const Key('watch-review-569094')));
      final form = Get.find<ReviewFormController>();
      await tapVisible(tester, find.byKey(const Key('save-review')));
      expect(find.text('Choose a rating from 1 to 5.'), findsOneWidget);
      expect(session.reviews.length, 3);
      await tapVisible(tester, find.byKey(const Key('star-5')));
      await tapVisible(tester, find.byKey(const Key('watched-date')));
      expect(find.byType(DatePickerDialog), findsOneWidget);
      final picker = tester.widget<DatePickerDialog>(
        find.byType(DatePickerDialog),
      );
      expect(picker.lastDate, session.today);
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();
      form.watchedDate = session.today.add(const Duration(days: 1));
      await tapVisible(tester, find.byKey(const Key('save-review')));
      expect(find.text('The date cannot be in the future.'), findsOneWidget);
      form.watchedDate = session.today;
      await tester.enterText(find.byKey(const Key('review-text')), 'a' * 501);
      expect(form.reviewText.text.length, 500);
      await tester.enterText(
        find.byKey(const Key('review-text')),
        'Ceritanya seru dan visualnya indah.',
      );
      await tapVisible(tester, find.byKey(const Key('save-review')));
      expect(session.reviews.length, 4);
      expect(session.watchlist.contains(569094), isFalse);
      expect(session.reviewFor(569094)!.rating, 5);
      expect(Get.find<ShellController>().selectedIndex.value, 1);
      expect(find.text('Ceritanya seru dan visualnya indah.'), findsOneWidget);
      expect(find.textContaining('for this preview only.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Editing replaces a review; delete cancellation and confirmation work',
    (tester) async {
      await openDemo(tester);
      final session = Get.find<DemoSessionController>();
      await tapVisible(tester, find.byKey(const Key('tab-1')));
      await tapVisible(tester, find.byKey(const Key('edit-review-157336')));
      expect(
        Get.find<ReviewFormController>().reviewText.text,
        session.reviewFor(157336)!.text,
      );
      await tapVisible(tester, find.byKey(const Key('star-3')));
      await tapVisible(tester, find.byKey(const Key('save-review')));
      expect(session.reviews.length, 3);
      expect(session.reviewFor(157336)!.rating, 3);
      await tapVisible(tester, find.byKey(const Key('delete-review-157336')));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(session.reviews.length, 3);
      await tapVisible(tester, find.byKey(const Key('delete-review-157336')));
      await tester.tap(find.byKey(const Key('confirm-demo-action')));
      await tester.pumpAndSettle();
      expect(session.reviews.length, 2);
      expect(session.reviewFor(157336), isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('History rating, genre and ordering controls filter the list', (
    tester,
  ) async {
    await openDemo(tester);
    await tapVisible(tester, find.byKey(const Key('tab-1')));
    await tapVisible(tester, find.byKey(const Key('rating-filter')));
    await tester.tap(find.text('5 stars'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('review-row-157336')), findsOneWidget);
    expect(find.byKey(const Key('review-row-496243')), findsNothing);
    await tapVisible(tester, find.byKey(const Key('genre-filter')));
    await tester.tap(find.text('Animation'));
    await tester.pumpAndSettle();
    expect(find.text('No reviews match your filters.'), findsOneWidget);
    await tapVisible(tester, find.text('Clear Filters'));
    await tapVisible(tester, find.byKey(const Key('sort-filter')));
    await tester.tap(find.text('Oldest').last);
    await tester.pumpAndSettle();
    expect(Get.find<HistoryController>().visibleReviews.first.movieId, 244786);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Watchlist add/remove is local, unique, and consistent with account count',
    (tester) async {
      await openDemo(tester);
      final session = Get.find<DemoSessionController>();
      await tapVisible(tester, find.byKey(const Key('movie-157336')));
      await tapVisible(tester, find.byKey(const Key('toggle-watchlist')));
      expect(session.watchlist.length, 5);
      await tapVisible(tester, find.byKey(const Key('toggle-watchlist')));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(session.watchlist.length, 5);
      await tapVisible(tester, find.byKey(const Key('toggle-watchlist')));
      await tester.tap(find.byKey(const Key('confirm-demo-action')));
      await tester.pumpAndSettle();
      expect(session.watchlist.length, 4);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('tab-2')));
      await tapVisible(tester, find.byKey(const Key('remove-watch-569094')));
      await tester.tap(find.byKey(const Key('confirm-demo-action')));
      await tester.pumpAndSettle();
      expect(session.watchlist.length, 3);
      await tapVisible(tester, find.byKey(const Key('tab-3')));
      expect(find.text('3 movies to watch ›'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Logout resets the demo and disposes route controllers', (
    tester,
  ) async {
    await openDemo(tester);
    final session = Get.find<DemoSessionController>();
    session.removeReview(157336);
    await tapVisible(tester, find.byKey(const Key('tab-3')));
    await tapVisible(tester, find.byKey(const Key('logout')));
    await tester.tap(find.byKey(const Key('confirm-demo-action')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to C-Nema'), findsOneWidget);
    expect(session.reviews.length, 3);
    expect(Get.isRegistered<HomeController>(), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Empty history, watchlist and account summaries remain usable', (
    tester,
  ) async {
    await openDemo(tester);
    final session = Get.find<DemoSessionController>();
    session.reviews.clear();
    session.watchlist.clear();
    await tapVisible(tester, find.byKey(const Key('tab-1')));
    expect(find.text('No reviews match your filters.'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('tab-2')));
    expect(
      find.text('Your watchlist is empty. Find a movie on Home.'),
      findsOneWidget,
    );
    await tapVisible(tester, find.byKey(const Key('tab-3')));
    expect(find.text('No reviews yet.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final settings in [
    (const Size(320, 568), 1.0),
    (const Size(412, 915), 1.0),
    (const Size(320, 568), 2.0),
  ]) {
    testWidgets(
      'All screens avoid overflow at ${settings.$1} and text ${settings.$2}',
      (tester) async {
        tester.view.physicalSize = settings.$1;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = settings.$2;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(const CNemaApp());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tapVisible(tester, find.byKey(const Key('toggle-register')));
        expect(tester.takeException(), isNull);
        await tester.showKeyboard(
          find.byKey(const Key('confirm-password-field')),
        );
        tester.view.viewInsets = const FakeViewPadding(bottom: 240);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        tester.view.resetViewInsets();
        tester.testTextInput.hide();
        await tapVisible(tester, find.byKey(const Key('enter-demo')));
        expect(tester.takeException(), isNull);
        await tapVisible(tester, find.byKey(const Key('movie-157336')));
        expect(tester.takeException(), isNull);
        await tapVisible(tester, find.byKey(const Key('write-review')));
        expect(tester.takeException(), isNull);
        await tester.showKeyboard(find.byKey(const Key('review-text')));
        tester.view.viewInsets = const FakeViewPadding(bottom: 240);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        tester.view.resetViewInsets();
        tester.testTextInput.hide();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        for (var index = 1; index < 4; index++) {
          await tapVisible(tester, find.byKey(Key('tab-$index')));
          expect(tester.takeException(), isNull);
        }
      },
    );
  }
}
