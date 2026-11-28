import 'dart:async';
import 'package:c_nema/app/app.dart';
import 'package:c_nema/app/controllers/demo_session_controller.dart';
import 'package:c_nema/app/controllers/review_form_controller.dart';
import 'package:c_nema/app/repositories/tmdb_movie_repository.dart';
import 'package:c_nema/app/services/tmdb_config.dart';
import 'package:c_nema/app/services/tmdb_service.dart';
import 'package:c_nema/app/widgets/demo_ui.dart';
import 'package:c_nema/app/models/movie.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'tmdb_test_support.dart';
import 'widget_test.dart' show tapVisible;

void main() {
  tearDown(() async => Get.reset());
  testWidgets(
    'Failed poster download retains the gradient and readable title',
    (tester) async {
      final movie = Movie.fromJson(
        movieJson(101),
        posterUrl: 'https://image.tmdb.org/t/p/w500/missing.jpg',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 100,
            height: 150,
            child: MoviePoster(movie: movie, showTitle: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Film 101'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  Future<void> open(WidgetTester tester, MockClient client) async {
    final service = TmdbService(
      config: const TmdbConfig(readAccessToken: 'test-only'),
      client: client,
    );
    addTearDown(service.onClose);
    await tester.pumpWidget(CNemaApp(repository: TmdbMovieRepository(service)));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('enter-demo')));
  }

  testWidgets(
    'Live Home retry, empty search and detail retry remain functional at large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      var homeAttempts = 0;
      var detailAttempts = 0;
      await open(
        tester,
        MockClient((request) async {
          if (request.url.path.endsWith('configuration')) {
            return jsonResponse(imageJson);
          }
          if (request.url.path.endsWith('search/movie')) {
            return jsonResponse(pageJson([]));
          }
          if (request.url.path == '/3/movie/101') {
            detailAttempts++;
            return detailAttempts == 1
                ? http.Response('', 503)
                : jsonResponse({...movieJson(101), 'poster_path': null});
          }
          homeAttempts++;
          return homeAttempts == 1
              ? http.Response('', 503)
              : jsonResponse({
                  'page': 1,
                  'total_pages': 2,
                  'results': [
                    {...movieJson(101), 'poster_path': null},
                  ],
                });
        }),
      );
      await tapVisible(tester, find.byKey(const Key('retry-home')));
      expect(find.byKey(const Key('movie-101')), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('movie-101')));
      expect(find.byKey(const Key('retry-detail')), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('retry-detail')));
      expect(find.text('Film 101 (2024)'), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('toggle-watchlist')));
      final session = Get.find<DemoSessionController>();
      expect(session.movie(101).title, 'Film 101');
      expect(session.watchlist, contains(101));
      await tapVisible(tester, find.byKey(const Key('write-review')));
      expect(Get.find<ReviewFormController>().movie!.id, 101);
      await tapVisible(tester, find.byKey(const Key('star-4')));
      await tapVisible(tester, find.byKey(const Key('save-review')));
      expect(session.reviewFor(101)!.rating, 4);
      expect(session.watchlist, isNot(contains(101)));
      await tapVisible(tester, find.byKey(const Key('tab-0')));
      await tester.enterText(
        find.byKey(const Key('movie-search')),
        'tidak ada',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('No movies found.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Live loading state is visible while a mocked HTTP request is pending',
    (tester) async {
      final pending = Completer<http.Response>();
      final service = TmdbService(
        config: const TmdbConfig(readAccessToken: 'test-only'),
        client: MockClient(
          (request) async => request.url.path.endsWith('configuration')
              ? jsonResponse(imageJson)
              : pending.future,
        ),
      );
      addTearDown(service.onClose);
      await tester.pumpWidget(
        CNemaApp(repository: TmdbMovieRepository(service)),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('enter-demo')));
      await tester.tap(find.byKey(const Key('enter-demo')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      pending.complete(jsonResponse(pageJson([])));
      await tester.pumpAndSettle();
      expect(find.text('No movies found.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
