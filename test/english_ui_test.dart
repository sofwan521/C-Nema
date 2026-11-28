import 'package:c_nema/app/app.dart';
import 'package:c_nema/app/models/movie.dart';
import 'package:c_nema/app/repositories/demo_movie_repository.dart';
import 'package:c_nema/app/routes/app_routes.dart';
import 'package:c_nema/app/services/display_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'widget_test.dart' show openDemo, tapVisible;

void main() {
  tearDown(Get.reset);
  test('English date and decimal formatting do not change stored dates', () {
    final date = DateTime(2026, 1, 9);
    expect(DisplayFormat.date(date), '9 January 2026');
    expect(DisplayFormat.weekdayDate(date), 'Friday, 9 January 2026');
    expect(DisplayFormat.rating(4.3), '4.3');
    expect(DisplayFormat.movies(1), '1 movie');
    expect(DisplayFormat.movies(0), '0 movies');
    expect(date.toIso8601String(), startsWith('2026-01-09'));
  });
  testWidgets(
    'English login, system controls, navigation and filters remain functional',
    (tester) async {
      await tester.pumpWidget(const CNemaApp());
      await tester.pumpAndSettle();
      final context = tester.element(find.byKey(const Key('submit-login')));
      expect(Localizations.localeOf(context), const Locale('en', 'US'));
      expect(MaterialLocalizations.of(context).backButtonTooltip, 'Back');
      expect(find.text('Log In'), findsOneWidget);
      expect(find.text('PASSWORD'), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('toggle-register')));
      expect(find.text('Create an Account'), findsOneWidget);
      expect(find.text('CONFIRM PASSWORD'), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('enter-demo')));
      for (final label in ['Home', 'History', 'Watchlist', 'Account']) {
        expect(find.text(label), findsWidgets);
      }
      for (final label in ['Trending', 'Popular', 'Top Rated']) {
        expect(find.text(label), findsOneWidget);
      }
      await tapVisible(tester, find.byKey(const Key('tab-1')));
      expect(find.text('History'), findsWidgets);
      await tapVisible(tester, find.byKey(const Key('sort-filter')));
      expect(find.text('Newest'), findsWidgets);
      expect(find.text('Oldest'), findsOneWidget);
      expect(find.text('Highest Rated'), findsOneWidget);
      await tester.tap(find.text('Oldest'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('tab-3')));
      expect(find.text('Log Out'), findsOneWidget);
      expect(
        find.textContaining('Favorite Genre:', findRichText: true),
        findsOneWidget,
      );
      await tapVisible(tester, find.byKey(const Key('logout')));
      expect(find.text('Log Out?'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Long movie titles, absent poster and user-written review survive English UI at large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openDemo(tester);
      final movie = Movie(
        id: 999001,
        title: List.filled(8, 'A Very Long Original Movie Title').join(' '),
        year: 2026,
        genres: 'Drama, Science Fiction',
        duration: 180,
        synopsis: 'English synopsis.',
        tmdbRating: 8.7,
      );
      Get.toNamed(AppRoutes.movie, arguments: movie);
      await tester.pumpAndSettle();
      expect(find.text('MOVIE DETAILS'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tapVisible(tester, find.byKey(const Key('write-review')));
      expect(find.text('WRITE REVIEW'), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('star-5')));
      const originalReview = 'Ceritanya bagus. Tidak perlu diterjemahkan.';
      await tester.enterText(
        find.byKey(const Key('review-text')),
        originalReview,
      );
      await tapVisible(tester, find.byKey(const Key('save-review')));
      expect(find.text(originalReview), findsOneWidget);
      expect(find.text('History'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
  test('Preview catalog titles remain unchanged', () {
    expect(DemoMovieRepository().movies.first.title, 'Interstellar');
  });
}
