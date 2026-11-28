import 'dart:async';
import 'dart:convert';
import 'package:c_nema/app/models/database_records.dart';
import 'package:c_nema/app/repositories/personal_data_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const testOwnerA = 'a0000000-0000-4000-8000-000000000001';
const testOwnerB = 'b0000000-0000-4000-8000-000000000002';
WatchlistRecord watchRow({String owner = testOwnerA, int movie = 157336}) =>
    WatchlistRecord(
      id: 'watch-$movie',
      userId: owner,
      movieId: movie,
      title: 'Snapshot $movie',
      posterPath: '/poster.jpg',
      genres: const ['Drama'],
      releaseYear: 2014,
      createdAt: DateTime(2026),
    );
ReviewRecord reviewRow({
  String owner = testOwnerA,
  int movie = 157336,
  int rating = 5,
  List<String> genres = const ['Drama'],
  DateTime? watched,
}) => ReviewRecord(
  id: 'review-$movie',
  userId: owner,
  movieId: movie,
  title: 'Film $movie',
  rating: rating,
  reviewText: '',
  watchedDate: watched ?? DateTime(2026, 11, 1),
  genres: genres,
  createdAt: DateTime(2026, 11, 1),
);

/// Persistent fake backend used only by tests, including simulated atomic trigger.
class WatchlistFake implements PersonalDataRepository {
  @override
  bool get onlineCrudEnabled => true;
  @override
  String? currentUserId = testOwnerA;
  final watches = <WatchlistRecord>[];
  final entries = <ReviewRecord>[];
  Object? readFailure, writeFailure, reviewFailure;
  Completer<List<WatchlistRecord>>? pendingRead;
  Completer<WatchlistRecord>? pendingAdd;
  int adds = 0, deletes = 0, watchReads = 0;
  @override
  Future<List<WatchlistRecord>> watchlist(String userId) async {
    watchReads++;
    if (readFailure != null) throw readFailure!;
    return pendingRead?.future ??
        watches.where((r) => r.userId == userId).toList();
  }

  @override
  Future<WatchlistRecord> addWatchlist(WatchlistRecord movie) async {
    adds++;
    if (writeFailure != null) throw writeFailure!;
    if (pendingAdd != null) return pendingAdd!.future;
    if (watches.any(
      (r) => r.userId == movie.userId && r.movieId == movie.movieId,
    )) {
      throw const ReviewFailure('Duplikat');
    }
    final row = WatchlistRecord(
      id: 'watch-${movie.movieId}',
      userId: movie.userId,
      movieId: movie.movieId,
      title: movie.title,
      posterPath: movie.posterPath,
      genres: movie.genres,
      releaseYear: movie.releaseYear,
      createdAt: DateTime.now(),
    );
    watches.insert(0, row);
    return row;
  }

  @override
  Future<void> removeWatchlist(String userId, String id) async {
    deletes++;
    if (writeFailure != null) throw writeFailure!;
    if (!watches.any((r) => r.userId == userId && r.id == id)) {
      throw const ReviewFailure('Tidak ditemukan');
    }
    watches.removeWhere((r) => r.userId == userId && r.id == id);
  }

  @override
  Future<List<ReviewRecord>> reviews(String userId) async =>
      entries.where((r) => r.userId == userId).toList();
  @override
  Future<ReviewRecord> create(ReviewRecord input) async {
    if (reviewFailure != null) throw reviewFailure!;
    final row = ReviewRecord(
      id: 'review-${input.movieId}',
      userId: input.userId,
      movieId: input.movieId,
      title: input.title,
      rating: input.rating,
      reviewText: input.reviewText,
      watchedDate: input.watchedDate,
      genres: input.genres,
      createdAt: DateTime.now(),
    );
    entries.removeWhere(
      (r) => r.userId == input.userId && r.movieId == input.movieId,
    );
    entries.add(row);
    watches.removeWhere(
      (r) => r.userId == input.userId && r.movieId == input.movieId,
    );
    return row;
  }

  @override
  Future<ReviewRecord> update(ReviewRecord row) => create(row);
  @override
  Future<void> delete(String userId, String id) async {
    entries.removeWhere((r) => r.userId == userId && r.id == id);
  }
}

Future<SupabaseClient> watchSdk(
  Future<http.Response> Function(http.Request) handler,
) async {
  final sdk = SupabaseClient(
    'https://example.supabase.co',
    'sb_publishable_unit_test_only',
    httpClient: MockClient((request) async {
      if (request.url.path.contains('/auth/')) {
        String part(Object data) =>
            base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '');
        final expiry = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600;
        return jsonResponse({
          'access_token':
              '${part({'alg': 'HS256'})}.${part({'sub': testOwnerA, 'exp': expiry, 'role': 'authenticated'})}.test-signature',
          'refresh_token': 'unit-test-only',
          'token_type': 'bearer',
          'expires_in': 3600,
          'user': {
            'id': testOwnerA,
            'aud': 'authenticated',
            'email': 'test@example.invalid',
            'app_metadata': {},
            'user_metadata': {},
            'created_at': '2026-01-01T00:00:00Z',
          },
        });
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
  await sdk.auth.signInWithPassword(
    email: 'test@example.invalid',
    password: 'unit-test-only',
  );
  return sdk;
}

http.Response jsonResponse(Object? body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);
