import 'dart:async';
import 'dart:convert';
import 'package:c_nema/app/controllers/demo_session_controller.dart';
import 'package:c_nema/app/models/demo_review.dart';
import 'package:c_nema/app/models/movie.dart';
import 'package:c_nema/app/models/database_records.dart';
import 'package:c_nema/app/repositories/demo_movie_repository.dart';
import 'package:c_nema/app/repositories/personal_data_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'watchlist_test_support.dart';

void main() {
  late WatchlistFake backend;
  late DemoSessionController cache;
  final movie = DemoMovieRepository().movies.firstWhere((m) => m.id == 157336);
  DemoSessionController fresh() => DemoSessionController(
    DemoMovieRepository(),
    personalData: backend,
    now: DateTime(2026, 11, 14),
  );
  setUp(() {
    backend = WatchlistFake();
    cache = fresh()..clearForAccount(userId: testOwnerA);
  });

  test(
    'Watchlist add/delete uses confirmed snapshots and shared count',
    () async {
      await cache.loadPersonalData();
      await cache.addToWatchlist(movie);
      expect(cache.watchlist, [movie.id]);
      expect(backend.watches.single.genres, movie.genreList);
      expect(backend.watches.single.title, movie.title);
      expect(backend.watches.single.releaseYear, movie.year);
      await cache.removeFromWatchlist(movie.id);
      expect(cache.watchlist, isEmpty);
      expect(backend.watches, isEmpty);
      expect(cache.notice.value, contains('Removed'));
    },
  );
  test(
    'Repeated taps and duplicate in current cache issue one insert',
    () async {
      await cache.loadWatchlist();
      backend.pendingAdd = Completer();
      final pending = cache.addToWatchlist(movie);
      await cache.addToWatchlist(movie);
      expect(backend.adds, 1);
      expect(cache.watchlist, isEmpty);
      expect(cache.notice.value, isEmpty);
      backend.pendingAdd!.complete(watchRow());
      await pending;
      await cache.addToWatchlist(movie);
      expect(backend.adds, 1);
      expect(cache.watchlist.length, 1);
    },
  );
  test('Load failure does not show ready empty state and can retry', () async {
    backend.readFailure = const ReviewFailure('Offline');
    await cache.loadWatchlist();
    expect(cache.watchlistReady.value, false);
    expect(cache.watchlistError.value, 'Offline');
    backend.readFailure = null;
    backend.watches.add(watchRow());
    await cache.loadWatchlist();
    expect(cache.watchlistReady.value, true);
    expect(cache.watchlistError.value, isEmpty);
    expect(cache.movie(movie.id).title, 'Snapshot ${movie.id}');
    expect(cache.movie(movie.id).posterUrl, endsWith('/w500/poster.jpg'));
  });
  test('Failed add and delete do not mutate cache or claim success', () async {
    await cache.loadWatchlist();
    backend.writeFailure = const ReviewFailure('Offline');
    await cache.addToWatchlist(movie);
    expect(cache.watchlist, isEmpty);
    expect(cache.notice.value, isEmpty);
    backend.watches.add(watchRow());
    await cache.loadWatchlist();
    await cache.removeFromWatchlist(movie.id);
    expect(cache.watchlist, [movie.id]);
    expect(cache.notice.value, isEmpty);
    expect(cache.watchlistError.value, 'Offline');
  });
  test(
    'Fresh cache/relogin restores backend watches; B never sees A',
    () async {
      await cache.loadWatchlist();
      await cache.addToWatchlist(movie);
      cache.clearForAccount();
      expect(cache.watchlist, isEmpty);
      final reopened = fresh()..clearForAccount(userId: testOwnerA);
      await reopened.loadPersonalData();
      expect(reopened.watchlist, [movie.id]);
      reopened.clearForAccount(userId: testOwnerB);
      await reopened.loadPersonalData();
      expect(reopened.watchlist, isEmpty);
      expect(reopened.reviews, isEmpty);
      expect(reopened.favoriteGenre, 'Not available');
    },
  );
  test('Late A read/add cannot enter B cache', () async {
    backend.pendingRead = Completer();
    final reading = cache.loadWatchlist();
    cache.clearForAccount(userId: testOwnerB);
    backend.pendingRead!.complete([watchRow()]);
    await reading;
    expect(cache.watchlist, isEmpty);
    expect(cache.watchlistReady.value, false);
    backend.pendingRead = null;
    cache.clearForAccount(userId: testOwnerA);
    await cache.loadWatchlist();
    backend.pendingAdd = Completer();
    final adding = cache.addToWatchlist(movie);
    cache.clearForAccount(userId: testOwnerB);
    backend.pendingAdd!.complete(watchRow());
    await adding;
    expect(cache.watchlist, isEmpty);
    expect(cache.notice.value, isEmpty);
  });
  test('Old read cannot overwrite a confirmed add', () async {
    await cache.loadWatchlist();
    backend.pendingRead = Completer();
    final old = cache.loadWatchlist();
    await cache.addToWatchlist(movie);
    backend.pendingRead!.complete([]);
    await old;
    expect(cache.watchlist, [movie.id]);
  });
  test(
    'Successful review reloads atomic trigger result, no app watchlist DELETE',
    () async {
      backend.watches.addAll([watchRow(), watchRow(owner: testOwnerB)]);
      await cache.loadPersonalData();
      expect(
        await cache.persistReview(
          DemoReview(
            movieId: movie.id,
            rating: 5,
            watchedDate: cache.today,
            text: '',
          ),
          movie,
          editing: false,
        ),
        true,
      );
      expect(cache.watchlist, isEmpty);
      expect(cache.reviews.length, 1);
      expect(cache.average(cache.reviews), 5);
      expect(cache.favoriteGenre, 'Drama');
      expect(backend.deletes, 0);
      expect(backend.watches.single.userId, testOwnerB);
    },
  );
  test(
    'Review failure leaves watchlist intact; reload failure preserves review success with warning',
    () async {
      backend.watches.add(watchRow());
      await cache.loadPersonalData();
      final draft = DemoReview(
        movieId: movie.id,
        rating: 5,
        watchedDate: cache.today,
        text: '',
      );
      backend.reviewFailure = const ReviewFailure('Offline');
      await expectLater(
        cache.persistReview(draft, movie, editing: false),
        throwsA(isA<ReviewFailure>()),
      );
      expect(cache.watchlist, [movie.id]);
      expect(backend.deletes, 0);
      backend.reviewFailure = null;
      backend.readFailure = const ReviewFailure(
        'Watchlist perlu sinkron ulang',
      );
      expect(await cache.persistReview(draft, movie, editing: false), true);
      expect(cache.reviews.length, 1);
      expect(cache.notice.value, contains('saved'));
      expect(cache.watchlistError.value, isNotEmpty);
      backend.readFailure = null;
      await cache.loadWatchlist();
      expect(cache.watchlist, isEmpty);
    },
  );
  test(
    'Statistics use all reviews, rating threshold, month boundaries and stored genre snapshot',
    () async {
      backend.entries.addAll(
        List.generate(
          451,
          (i) => reviewRow(
            movie: i + 1,
            rating: i < 450 ? 4 : 5,
            genres: ['Drama'],
            watched: i < 450 ? DateTime(2026, 10, 31) : DateTime(2026, 11, 1),
          ),
        ),
      );
      backend.entries.add(
        reviewRow(
          movie: 9001,
          rating: 3,
          genres: ['Horror'],
          watched: DateTime(2026, 11, 14),
        ),
      );
      await cache.loadPersonalData();
      expect(cache.reviews.length, 452);
      expect(cache.monthlyReviews.length, 2);
      expect(cache.average(cache.reviews), closeTo(4, 0.0001));
      cache.remember(
        const Movie(
          id: 1,
          title: 'Changed TMDB',
          year: 2026,
          genres: 'Horror',
          duration: 0,
          synopsis: '',
          tmdbRating: 0,
        ),
      );
      expect(cache.favoriteGenre, 'Drama');
    },
  );
  test(
    'Favorite genre ties resolve by latest watched date then alphabetically; empty/low ratings excluded',
    () async {
      backend.entries.addAll([
        reviewRow(movie: 1, genres: ['Drama'], watched: DateTime(2026, 11, 1)),
        reviewRow(movie: 2, genres: ['Comedy'], watched: DateTime(2026, 11, 2)),
        reviewRow(
          movie: 3,
          rating: 3,
          genres: ['Drama'],
          watched: DateTime(2026, 11, 3),
        ),
      ]);
      await cache.loadReviews();
      expect(cache.favoriteGenre, 'Comedy');
      backend.entries.add(
        reviewRow(movie: 4, genres: ['Action'], watched: DateTime(2026, 11, 2)),
      );
      await cache.loadReviews();
      expect(cache.favoriteGenre, 'Action');
      backend.entries.clear();
      await cache.loadReviews();
      expect(cache.favoriteGenre, 'Not available');
      expect(cache.average(cache.reviews), 0);
    },
  );

  test(
    'A read preceding review save cannot restore a trigger-deleted film',
    () async {
      backend.watches.add(watchRow());
      await cache.loadPersonalData();
      final oldResult = Completer<List<WatchlistRecord>>();
      backend.pendingRead = oldResult;
      final oldLoad = cache.loadWatchlist();
      backend.pendingRead = null;
      await cache.persistReview(
        DemoReview(
          movieId: movie.id,
          rating: 5,
          watchedDate: cache.today,
          text: '',
        ),
        movie,
        editing: false,
      );
      oldResult.complete([watchRow()]);
      await oldLoad;
      expect(cache.watchlist, isEmpty);
      expect(backend.deletes, 0);
    },
  );

  test('REST watchlist reads every page with JWT and owner filter', () async {
    var calls = 0;
    final sdk = await watchSdk((request) async {
      calls++;
      expect(request.url.path, '/rest/v1/watchlist');
      expect(request.url.queryParameters['user_id'], 'eq.$testOwnerA');
      expect(request.url.queryParameters['offset'], calls == 1 ? '0' : '200');
      expect(request.headers['authorization'], startsWith('Bearer '));
      return jsonResponse(
        calls == 1
            ? List.generate(200, (i) => watchRow(movie: i + 1).toJson())
            : [watchRow(movie: 201).toJson()],
      );
    });
    addTearDown(sdk.dispose);
    expect(
      (await SupabasePersonalDataRepository(sdk).watchlist(testOwnerA)).length,
      201,
    );
    expect(calls, 2);
  });
  test(
    'REST insert is not upsert, stores snapshot; delete filters owner and row ID',
    () async {
      final methods = <String>[];
      final sdk = await watchSdk((r) async {
        methods.add(r.method);
        if (r.method == 'POST') {
          final input = jsonDecode(r.body) as Map;
          expect(input['movie_id'], 157336);
          expect(input['genres'], ['Drama']);
          expect(input['release_year'], 2014);
          expect(input.containsKey('created_at'), false);
          expect(input.containsKey('id'), false);
          expect(
            r.headers['prefer'] ?? '',
            isNot(contains('resolution=merge')),
          );
          return jsonResponse(watchRow().toJson());
        }
        expect(r.url.queryParameters['user_id'], 'eq.$testOwnerA');
        expect(r.url.queryParameters['id'], 'eq.watch-157336');
        return jsonResponse([
          {'id': 'watch-157336'},
        ]);
      });
      addTearDown(sdk.dispose);
      final repo = SupabasePersonalDataRepository(sdk);
      await repo.addWatchlist(watchRow());
      await repo.removeWatchlist(testOwnerA, 'watch-157336');
      expect(methods, ['POST', 'DELETE']);
    },
  );
  test(
    'Duplicate REST error is safe and zero deleted rows is not success',
    () async {
      final sdk = await watchSdk(
        (r) async => r.method == 'POST'
            ? jsonResponse({
                'code': '23505',
                'message': 'private database detail',
              }, 409)
            : jsonResponse([]),
      );
      addTearDown(sdk.dispose);
      final repo = SupabasePersonalDataRepository(sdk);
      await expectLater(
        repo.addWatchlist(watchRow()),
        throwsA(
          isA<ReviewFailure>().having(
            (e) => e.message,
            'message',
            contains('already in your watchlist'),
          ),
        ),
      );
      await expectLater(
        repo.removeWatchlist(testOwnerA, 'missing'),
        throwsA(isA<ReviewFailure>()),
      );
    },
  );
  test(
    'REST refuses wrong owner without request and sanitizes network failure',
    () async {
      var calls = 0;
      final sdk = await watchSdk((r) async {
        calls++;
        throw http.ClientException('private request URL and token');
      });
      addTearDown(sdk.dispose);
      final repo = SupabasePersonalDataRepository(sdk);
      await expectLater(
        repo.watchlist(testOwnerB),
        throwsA(isA<ReviewFailure>()),
      );
      await expectLater(
        repo.addWatchlist(watchRow(owner: testOwnerB)),
        throwsA(isA<ReviewFailure>()),
      );
      await expectLater(
        repo.removeWatchlist(testOwnerB, 'id'),
        throwsA(isA<ReviewFailure>()),
      );
      expect(calls, 0);
      await expectLater(
        repo.addWatchlist(watchRow()),
        throwsA(
          isA<ReviewFailure>().having(
            (e) => e.message,
            'message',
            isNot(contains('private')),
          ),
        ),
      );
    },
  );
}
