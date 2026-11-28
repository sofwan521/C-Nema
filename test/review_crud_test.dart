import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:c_nema/app/controllers/review_form_controller.dart';
import 'package:c_nema/app/controllers/shell_controller.dart';
import 'package:c_nema/app/routes/app_routes.dart';
import 'package:c_nema/app/views/write_review_view.dart';
import 'package:c_nema/app/views/review_history_view.dart';
import 'package:c_nema/app/theme/app_theme.dart';
import 'dart:convert';
import 'package:c_nema/app/controllers/demo_session_controller.dart';
import 'package:c_nema/app/controllers/history_controller.dart';
import 'package:c_nema/app/models/database_records.dart';
import 'package:c_nema/app/models/demo_review.dart';
import 'package:c_nema/app/repositories/demo_movie_repository.dart';
import 'package:c_nema/app/repositories/personal_data_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

ReviewRecord row({
  String user = 'A',
  int movie = 157336,
  int rating = 4,
  DateTime? created,
}) => ReviewRecord(
  id: 'row-$movie',
  userId: user,
  movieId: movie,
  title: 'Snapshot',
  genres: const ['Drama'],
  posterPath: '/poster.jpg',
  releaseYear: 2014,
  rating: rating,
  reviewText: '',
  watchedDate: DateTime(2020),
  createdAt: created ?? DateTime(2026),
);

class FakeReviews implements PersonalDataRepository {
  @override
  bool get onlineCrudEnabled => true;
  @override
  String? currentUserId = 'A';
  final rows = <ReviewRecord>[];
  Object? failure;
  Completer<List<ReviewRecord>>? pendingRead;
  Completer<ReviewRecord>? pendingWrite;
  int writes = 0;
  int watchDeletes = 0;
  @override
  Future<List<WatchlistRecord>> watchlist(String userId) async => [];
  @override
  Future<WatchlistRecord> addWatchlist(WatchlistRecord movie) async => movie;
  @override
  Future<void> removeWatchlist(String userId, String id) async {
    watchDeletes++;
  }

  @override
  Future<List<ReviewRecord>> reviews(String userId) async {
    if (failure != null) throw failure!;
    return pendingRead?.future ??
        rows.where((r) => r.userId == userId).toList();
  }

  @override
  Future<ReviewRecord> create(ReviewRecord value) async {
    writes++;
    if (failure != null) throw failure!;
    return pendingWrite?.future ??
        row(user: value.userId, movie: value.movieId, rating: value.rating);
  }

  @override
  Future<ReviewRecord> update(ReviewRecord value) => create(value);
  @override
  Future<void> delete(String userId, String id) async {
    if (failure != null) throw failure!;
  }
}

void main() {
  late FakeReviews fake;
  late DemoSessionController cache;
  setUp(() {
    fake = FakeReviews();
    cache = DemoSessionController(DemoMovieRepository(), personalData: fake);
    cache.clearForAccount(userId: 'A');
  });
  DemoReview draft() => DemoReview(
    movieId: 157336,
    rating: 5,
    watchedDate: DateTime(2020),
    text: '',
  );

  test(
    'Authenticated account reads only remote snapshots and newest-created sorting',
    () async {
      fake.rows.addAll([row(), row(movie: 496243, created: DateTime(2026, 2))]);
      await cache.loadReviews();
      expect(cache.reviews.length, 2);
      expect(cache.movie(157336).title, 'Snapshot');
      expect(cache.movie(157336).posterUrl, endsWith('/w500/poster.jpg'));
      expect(HistoryController(cache).visibleReviews.first.movieId, 496243);
    },
  );
  test(
    'Create/update/delete refresh statistics only after response, re-reads watchlist without a Flutter DELETE',
    () async {
      await cache.loadReviews();
      cache.watchlist.add(157336);
      final movie = DemoMovieRepository().movies.firstWhere(
        (m) => m.id == 157336,
      );
      expect(await cache.persistReview(draft(), movie, editing: false), true);
      expect(cache.reviews.length, 1);
      expect(cache.average(cache.reviews), 5);
      expect(cache.watchlist, isEmpty);
      expect(fake.watchDeletes, 0);
      expect(await cache.persistReview(draft(), movie, editing: true), true);
      await cache.deleteReview(157336);
      expect(cache.reviews, isEmpty);
      expect(cache.average(cache.reviews), 0);
    },
  );
  test('Repeated save while pending sends one request', () async {
    await cache.loadReviews();
    fake.pendingWrite = Completer();
    final movie = DemoMovieRepository().movies.firstWhere(
      (m) => m.id == 157336,
    );
    final first = cache.persistReview(draft(), movie, editing: false);
    expect(await cache.persistReview(draft(), movie, editing: false), false);
    expect(fake.writes, 1);
    expect(cache.reviews, isEmpty);
    expect(cache.notice.value, isEmpty);
    fake.pendingWrite!.complete(row());
    expect(await first, true);
  });
  test(
    'Network save failure never claims success or mutates cached data',
    () async {
      await cache.loadReviews();
      fake.failure = const ReviewFailure('Offline');
      final movie = DemoMovieRepository().movies.firstWhere(
        (m) => m.id == 157336,
      );
      await expectLater(
        cache.persistReview(draft(), movie, editing: false),
        throwsA(isA<ReviewFailure>()),
      );
      expect(cache.reviews, isEmpty);
      expect(cache.notice.value, isEmpty);
      expect(cache.mutatingReview.value, false);
    },
  );
  test('Read/delete failure retains cached rows and offers retry', () async {
    fake.rows.add(row());
    await cache.loadReviews();
    fake.failure = const ReviewFailure('Offline');
    await cache.deleteReview(157336);
    expect(cache.reviews.length, 1);
    expect(cache.notice.value, isEmpty);
    await cache.loadReviews();
    expect(cache.reviewError.value, 'Offline');
    fake.failure = null;
    await cache.loadReviews();
    expect(cache.reviewError.value, isEmpty);
  });
  test('Late read from A cannot populate B cache', () async {
    fake.pendingRead = Completer();
    final read = cache.loadReviews();
    cache.clearForAccount(userId: 'B');
    fake.pendingRead!.complete([row()]);
    await read;
    expect(cache.reviews, isEmpty);
    expect(cache.movies, isEmpty);
    expect(cache.reviewsReady.value, false);
  });
  test(
    'Late write after account switch cannot show success or affect B',
    () async {
      await cache.loadReviews();
      fake.pendingWrite = Completer();
      final movie = DemoMovieRepository().movies.firstWhere(
        (m) => m.id == 157336,
      );
      final write = cache.persistReview(draft(), movie, editing: false);
      cache.clearForAccount(userId: 'B');
      fake.pendingWrite!.complete(row());
      expect(await write, false);
      expect(cache.reviews, isEmpty);
      expect(cache.notice.value, isEmpty);
    },
  );
  test(
    'Read started before write cannot overwrite successful mutation',
    () async {
      await cache.loadReviews();
      fake.pendingRead = Completer();
      final read = cache.loadReviews();
      final movie = DemoMovieRepository().movies.firstWhere(
        (m) => m.id == 157336,
      );
      await cache.persistReview(draft(), movie, editing: false);
      fake.pendingRead!.complete([]);
      await read;
      expect(cache.reviews.length, 1);
    },
  );

  testWidgets(
    'Online form shows failure, locks repeated saves, then returns History on acknowledgement',
    (tester) async {
      addTearDown(Get.reset);
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await cache.loadReviews();
      Get.put(cache, permanent: true);
      Get.put(ShellController());
      Get.put(HistoryController(cache));
      final movie = DemoMovieRepository().movies.firstWhere(
        (m) => m.id == 157336,
      );
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.dark,
          locale: const Locale('en', 'US'),
          supportedLocales: const [Locale('en', 'US')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          initialRoute: AppRoutes.home,
          getPages: [
            GetPage(
              name: AppRoutes.home,
              page: () => const Scaffold(body: ReviewHistoryView()),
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
      Get.toNamed(AppRoutes.writeReview, arguments: movie);
      await tester.pumpAndSettle();
      Future<void> tap(Key key) async {
        final finder = find.byKey(key);
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pump();
      }

      await tap(const Key('star-5'));
      fake.failure = const ReviewFailure('Offline - coba lagi');
      await tap(const Key('save-review'));
      await tester.pumpAndSettle();
      expect(find.text('Offline - coba lagi'), findsOneWidget);
      expect(cache.notice.value, isEmpty);
      expect(Get.currentRoute, AppRoutes.writeReview);
      fake.failure = null;
      fake.pendingWrite = Completer();
      await tap(const Key('save-review'));
      expect(find.byType(LinearProgressIndicator), findsWidgets);
      final calls = fake.writes;
      await tap(const Key('save-review'));
      expect(fake.writes, calls);
      fake.pendingWrite!.complete(row());
      await tester.pumpAndSettle();
      expect(Get.currentRoute, AppRoutes.home);
      expect(cache.reviews.length, 1);
      expect(find.text('Review saved.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tap(const Key('delete-review-157336'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Review'), findsOneWidget);
      await tap(const Key('confirm-demo-action'));
      await tester.pumpAndSettle();
      expect(cache.reviews, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  group('Supabase REST adapter', () {
    const owner = 'a0000000-0000-4000-8000-000000000001';
    Future<SupabaseClient> sdk(
      Future<http.Response> Function(http.Request) handler,
    ) async {
      final client = SupabaseClient(
        'https://example.supabase.co',
        'sb_publishable_unit_test_only',
        httpClient: MockClient((request) async {
          if (request.url.path.contains('/auth/')) {
            String part(Object value) => base64Url
                .encode(utf8.encode(jsonEncode(value)))
                .replaceAll('=', '');
            final expiry = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600;
            return http.Response(
              jsonEncode({
                'access_token':
                    '${part({'alg': 'HS256'})}.${part({'sub': owner, 'exp': expiry, 'role': 'authenticated'})}.test-signature',
                'refresh_token': 'unit-test-only',
                'token_type': 'bearer',
                'expires_in': 3600,
                'user': {
                  'id': owner,
                  'aud': 'authenticated',
                  'email': 'test@example.invalid',
                  'app_metadata': {},
                  'user_metadata': {},
                  'created_at': '2026-01-01T00:00:00Z',
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          final response = await handler(request);
          return http.Response(
            response.body,
            response.statusCode,
            headers: response.headers,
            request: request,
          );
        }),
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      addTearDown(client.dispose);
      await client.auth.signInWithPassword(
        email: 'test@example.invalid',
        password: 'unit-test-only',
      );
      return client;
    }

    http.Response json(Object? body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
    );

    test(
      'CRUD uses JWT, owner filters and snapshots; update preserves metadata',
      () async {
        final calls = <http.Request>[];
        final value = row(user: owner);
        final client = await sdk((request) async {
          calls.add(request);
          expect(request.headers['authorization'], startsWith('Bearer '));
          expect(request.url.path, '/rest/v1/reviews');
          if (request.method == 'GET') return json([value.toJson()]);
          if (request.method == 'DELETE') {
            return json([
              {'id': value.id},
            ]);
          }
          final body = jsonDecode(request.body) as Map;
          if (request.method == 'POST') {
            expect(body['movie_id'], 157336);
            expect(body['title'], 'Snapshot');
            expect(body.containsKey('id'), false);
          } else {
            expect(body.keys.toSet(), {
              'rating',
              'review_text',
              'watched_date',
            });
          }
          return json(value.toJson());
        });
        final repo = SupabasePersonalDataRepository(client);
        expect((await repo.reviews(owner)).length, 1);
        await repo.create(value);
        await repo.update(value);
        await repo.delete(owner, value.id!);
        expect(calls.map((r) => r.method), ['GET', 'POST', 'PATCH', 'DELETE']);
        for (final request in calls.where((r) => r.method != 'POST')) {
          expect(request.url.queryParameters['user_id'], 'eq.$owner');
        }
      },
    );
    test('Pagination retrieves beyond API page boundary', () async {
      var calls = 0;
      final client = await sdk((request) async {
        calls++;
        expect(request.url.queryParameters['offset'], calls == 1 ? '0' : '200');
        return json(
          calls == 1
              ? List.generate(
                  200,
                  (i) => row(user: owner, movie: i + 1).toJson(),
                )
              : [row(user: owner, movie: 201).toJson()],
        );
      });
      expect(
        (await SupabasePersonalDataRepository(client).reviews(owner)).length,
        201,
      );
      expect(calls, 2);
    });
    test(
      'Validation and account mismatch fail before network request',
      () async {
        var calls = 0;
        final client = await sdk((r) async {
          calls++;
          return json([]);
        });
        final repo = SupabasePersonalDataRepository(client);
        await expectLater(
          repo.create(row(user: 'other')),
          throwsA(isA<ReviewFailure>()),
        );
        await expectLater(
          repo.create(row(user: owner, rating: 0)),
          throwsA(isA<ReviewFailure>()),
        );
        for (final value in [
          ReviewRecord(
            userId: owner,
            movieId: 1,
            title: 'Film',
            rating: 5,
            reviewText: 'x' * 501,
            watchedDate: DateTime(2020),
          ),
          ReviewRecord(
            userId: owner,
            movieId: 1,
            title: 'Film',
            rating: 5,
            reviewText: '',
            watchedDate: DateTime.now().add(const Duration(days: 2)),
          ),
        ]) {
          await expectLater(repo.create(value), throwsA(isA<ReviewFailure>()));
        }
        expect(calls, 0);
      },
    );
    test(
      'Duplicate constraint response is translated and never upserts',
      () async {
        final client = await sdk((r) async {
          expect(r.method, 'POST');
          return json({
            'code': '23505',
            'message': 'private database detail',
          }, 409);
        });
        await expectLater(
          SupabasePersonalDataRepository(client).create(row(user: owner)),
          throwsA(
            isA<ReviewFailure>().having(
              (e) => e.message,
              'safe message',
              contains('already reviewed'),
            ),
          ),
        );
      },
    );
    test('Zero affected rows cannot claim delete or update success', () async {
      final client = await sdk(
        (r) async => json(r.method == 'DELETE' ? [] : null),
      );
      final repo = SupabasePersonalDataRepository(client);
      await expectLater(
        repo.delete(owner, 'row'),
        throwsA(isA<ReviewFailure>()),
      );
      await expectLater(
        repo.update(row(user: owner)),
        throwsA(isA<ReviewFailure>()),
      );
    });
    test('Network exception is sanitized', () async {
      final client = await sdk(
        (r) async => throw http.ClientException('private token and URL'),
      );
      await expectLater(
        SupabasePersonalDataRepository(client).create(row(user: owner)),
        throwsA(
          isA<ReviewFailure>().having(
            (e) => e.message,
            'message',
            isNot(contains('private')),
          ),
        ),
      );
    });
  });
}
