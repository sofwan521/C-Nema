import 'package:c_nema/app/controllers/demo_session_controller.dart';
import 'package:c_nema/app/controllers/movie_detail_controller.dart';
import 'package:c_nema/app/controllers/review_form_controller.dart';
import 'package:c_nema/app/controllers/shell_controller.dart';
import 'package:c_nema/app/repositories/demo_movie_repository.dart';
import 'package:c_nema/app/repositories/personal_data_repository.dart';
import 'package:c_nema/app/routes/app_routes.dart';
import 'package:c_nema/app/theme/app_theme.dart';
import 'package:c_nema/app/views/movie_detail_view.dart';
import 'package:c_nema/app/views/watchlist_view.dart';
import 'package:c_nema/app/views/write_review_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'watchlist_test_support.dart';

void main() {
  tearDown(Get.reset);
  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'Remote watchlist navigates, confirms deletion, retry and review sync at text $scale',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final backend = WatchlistFake();
        final catalog = DemoMovieRepository();
        final movie = catalog.movies.firstWhere((m) => m.id == 157336);
        final cache = Get.put(
          DemoSessionController(catalog, personalData: backend),
          permanent: true,
        )..clearForAccount(userId: testOwnerA);
        await cache.loadPersonalData();
        Get.put(ShellController());
        await tester.pumpWidget(
          GetMaterialApp(
            theme: AppTheme.dark,
            locale: const Locale('en', 'US'),
            supportedLocales: const [Locale('en', 'US')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            initialRoute: AppRoutes.home,
            getPages: [
              GetPage(
                name: AppRoutes.home,
                page: () => const Scaffold(body: WatchlistView()),
              ),
              GetPage(
                name: AppRoutes.movie,
                page: () => const MovieDetailView(),
                binding: BindingsBuilder(
                  () =>
                      Get.lazyPut(() => MovieDetailController(catalog, cache)),
                ),
              ),
              GetPage(
                name: AppRoutes.writeReview,
                page: () => const WriteReviewView(),
                binding: BindingsBuilder(
                  () => Get.lazyPut(() => ReviewFormController(cache)),
                ),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();
        Future<void> tap(Finder finder) async {
          await tester.ensureVisible(finder);
          await tester.tap(finder);
          await tester.pumpAndSettle();
        }

        expect(
          find.text('Your watchlist is empty. Find a movie on Home.'),
          findsOneWidget,
        );
        Get.toNamed(AppRoutes.movie, arguments: movie);
        await tester.pumpAndSettle();
        await tap(find.byKey(const Key('toggle-watchlist')));
        expect(cache.watchlist, [157336]);
        expect(backend.adds, 1);
        await tap(find.byKey(const Key('toggle-watchlist')));
        await tap(find.text('Cancel'));
        expect(cache.watchlist, [157336]);
        expect(backend.deletes, 0);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('watchlist-row-157336')), findsOneWidget);
        await tap(find.byKey(const Key('remove-watch-157336')));
        await tap(find.byKey(const Key('confirm-demo-action')));
        expect(cache.watchlist, isEmpty);
        expect(backend.deletes, 1);
        backend.watches.add(watchRow());
        backend.readFailure = const ReviewFailure('Jaringan tidak tersedia');
        await tap(find.text('Refresh Watchlist'));
        expect(find.text('Jaringan tidak tersedia'), findsOneWidget);
        backend.readFailure = null;
        await tap(find.text('Retry Watchlist'));
        expect(cache.watchlist, [157336]);
        // Use the existing review form; fake server applies the transaction trigger.
        await tap(find.byKey(const Key('watch-review-157336')));
        await tap(find.byKey(const Key('star-5')));
        await tap(find.byKey(const Key('save-review')));
        expect(Get.currentRoute, AppRoutes.home);
        expect(cache.watchlist, isEmpty);
        expect(cache.reviews.length, 1);
        expect(backend.deletes, 1); // No extra DELETE after review save.
        expect(
          find.text('Your watchlist is empty. Find a movie on Home.'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
