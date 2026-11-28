import 'dart:async';
import 'package:c_nema/app/models/movie.dart';
import 'package:c_nema/app/services/tmdb_config.dart';
import 'package:c_nema/app/services/tmdb_service.dart';
import 'package:c_nema/app/services/tmdb_image_configuration.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'tmdb_test_support.dart';

void main() {
  const config = TmdbConfig(readAccessToken: 'unit-test-placeholder');
  test(
    'Movie JSON handles numerical types and missing translated metadata',
    () {
      final movie = Movie.fromJson(movieJson(42));
      expect(movie.id, 42);
      expect(movie.duration, 120);
      expect(movie.tmdbRating, 8.25);
      expect(movie.genreList, ['Drama']);
      expect(movie.popularity, 10.5);
      final fallback = Movie.fromJson({
        'id': 7,
        'title': '',
        'original_title': 'Original',
        'runtime': null,
        'release_date': null,
        'overview': null,
        'vote_average': null,
      });
      expect(fallback.title, 'Original');
      expect(fallback.yearLabel, 'Year unavailable');
      expect(fallback.durationLabel, 'Runtime unavailable');
      expect(fallback.genreLabel, 'Genre unavailable');
      expect(fallback.synopsis, 'No synopsis available.');
      expect(fallback.tmdbRating, 0);
      expect(() => Movie.fromJson({'id': null}), throwsFormatException);
    },
  );
  test('Poster URL uses configuration sizes, HTTPS, and null placeholders', () {
    final images = TmdbImageConfiguration.fromJson(imageJson);
    expect(
      images.posterUrl('/test.jpg'),
      'https://image.tmdb.org/t/p/w500/test.jpg',
    );
    expect(images.posterUrl(null), isNull);
    expect(images.posterUrl(''), isNull);
    expect(images.posterUrl('https://elsewhere.invalid/a'), isNull);
    expect(images.posterUrl('/../../private'), isNull);
    final alternate = TmdbImageConfiguration.fromJson({
      'images': {
        'secure_base_url': 'https://image.tmdb.org/t/p/',
        'poster_sizes': ['w342'],
      },
    });
    expect(alternate.posterUrl('/a.jpg'), contains('/w342/'));
    expect(
      () => TmdbImageConfiguration.fromJson({
        'images': {
          'secure_base_url': 'http://untrusted.invalid/',
          'poster_sizes': ['w500'],
        },
      }),
      throwsFormatException,
    );
  });
  test(
    'Five v3 endpoints use Bearer headers, English, encoded queries and page parameters',
    () async {
      final paths = <String>[];
      final service = TmdbService(
        config: config,
        client: MockClient((request) async {
          expect(
            request.headers['Authorization'],
            'Bearer unit-test-placeholder',
          );
          expect(request.url.queryParameters.containsKey('api_key'), isFalse);
          paths.add(request.url.path);
          if (request.url.path.endsWith('configuration')) {
            return jsonResponse(imageJson);
          }
          expect(request.url.queryParameters['language'], 'en-US');
          if (request.url.path == '/3/movie/42') {
            return jsonResponse(movieJson(42));
          }
          if (request.url.path.endsWith('search/movie')) {
            expect(request.url.queryParameters['query'], 'a & b');
          }
          return jsonResponse(
            pageJson(
              [42],
              page: int.parse(request.url.queryParameters['page']!),
              total: 3,
            ),
          );
        }),
      );
      addTearDown(service.onClose);
      for (var category = 0; category < 3; category++) {
        final page = await service.fetchMovies(category: category, page: 2);
        expect(page.page, 2);
        expect(page.hasMore, isTrue);
        expect(page.movies.single.posterUrl, contains('/w500/'));
      }
      await service.fetchMovies(category: 0, page: 1, query: 'a & b');
      expect((await service.detail(42)).id, 42);
      expect(paths.where((path) => path == '/3/configuration').length, 1);
      expect(
        paths,
        containsAll([
          '/3/trending/movie/week',
          '/3/movie/popular',
          '/3/movie/top_rated',
          '/3/search/movie',
          '/3/movie/42',
        ]),
      );
    },
  );
  test(
    'Detail requests English and preserves the returned movie title',
    () async {
      final languages = <String>[];
      final service = TmdbService(
        config: config,
        client: MockClient((request) async {
          if (request.url.path.endsWith('configuration')) {
            return jsonResponse(imageJson);
          }
          languages.add(request.url.queryParameters['language']!);
          return jsonResponse(
            movieJson(
              42,
              title: 'Original title: \u5343\u3068\u5343\u5c0b',
              overview: 'English synopsis',
            ),
          );
        }),
      );
      addTearDown(service.onClose);
      final movie = await service.detail(42);
      expect(movie.title, 'Original title: \u5343\u3068\u5343\u5c0b');
      expect(movie.synopsis, 'English synopsis');
      expect(languages, ['en-US']);
    },
  );
  test(
    'Missing English metadata uses original title and safe empty labels',
    () async {
      final service = TmdbService(
        config: config,
        client: MockClient((request) async {
          if (request.url.path.endsWith('configuration')) {
            return jsonResponse(imageJson);
          }
          expect(request.url.queryParameters['language'], 'en-US');
          return jsonResponse({
            ...movieJson(42, title: '', overview: ''),
            'original_title': 'Original title',
            'genres': [],
          });
        }),
      );
      addTearDown(service.onClose);
      final movie = await service.detail(42);
      expect(movie.title, 'Original title');
      expect(movie.synopsis, 'No synopsis available.');
      expect(movie.genreLabel, 'Genre unavailable');
    },
  );
  for (final entry in {
    401: TmdbFailure.credentials,
    403: TmdbFailure.credentials,
    404: TmdbFailure.notFound,
    429: TmdbFailure.rateLimit,
    503: TmdbFailure.server,
  }.entries) {
    test(
      'HTTP ${entry.key} is sanitized without response body or credentials',
      () async {
        final service = TmdbService(
          config: config,
          client: MockClient(
            (request) async => request.url.path.endsWith('configuration')
                ? jsonResponse(imageJson)
                : http.Response('private-response-body', entry.key),
          ),
        );
        addTearDown(service.onClose);
        await expectLater(
          service.fetchMovies(category: 0, page: 1),
          throwsA(
            isA<TmdbException>()
                .having((e) => e.kind, 'kind', entry.value)
                .having(
                  (e) =>
                      e.toString().contains('private-response-body') ||
                      e.toString().contains(config.readAccessToken),
                  'leaks private values',
                  false,
                ),
          ),
        );
      },
    );
  }
  test('Malformed JSON and page schema produce typed errors', () async {
    for (final response in [
      http.Response('not json', 200),
      jsonResponse([]),
      jsonResponse({'page': 0, 'total_pages': 2, 'results': []}),
      jsonResponse({
        'page': 1,
        'total_pages': 1,
        'results': [
          {'id': null},
        ],
      }),
    ]) {
      final service = TmdbService(
        config: config,
        client: MockClient(
          (request) async => request.url.path.endsWith('configuration')
              ? jsonResponse(imageJson)
              : response,
        ),
      );
      await expectLater(
        service.fetchMovies(category: 0, page: 1),
        throwsA(
          isA<TmdbException>().having(
            (e) => e.kind,
            'kind',
            TmdbFailure.invalidData,
          ),
        ),
      );
      service.onClose();
    }
  });
  test(
    'Timeout, network failure and missing token never surface raw exceptions',
    () async {
      final timeout = TmdbService(
        config: config,
        timeout: const Duration(milliseconds: 5),
        client: MockClient((_) => Completer<http.Response>().future),
      );
      await expectLater(
        timeout.fetchMovies(category: 0, page: 1),
        throwsA(
          isA<TmdbException>().having(
            (e) => e.kind,
            'kind',
            TmdbFailure.timeout,
          ),
        ),
      );
      timeout.onClose();
      final network = TmdbService(
        config: config,
        client: MockClient(
          (_) async => throw http.ClientException('private-error'),
        ),
      );
      await expectLater(
        network.fetchMovies(category: 0, page: 1),
        throwsA(
          isA<TmdbException>().having(
            (e) => e.kind,
            'kind',
            TmdbFailure.network,
          ),
        ),
      );
      network.onClose();
      final absent = TmdbService(
        config: const TmdbConfig(readAccessToken: ''),
        client: MockClient((_) async => throw StateError('HTTP must not run')),
      );
      await expectLater(
        absent.fetchMovies(category: 0, page: 1),
        throwsA(
          isA<TmdbException>().having(
            (e) => e.kind,
            'kind',
            TmdbFailure.credentials,
          ),
        ),
      );
      expect(config.toString(), isNot(contains(config.readAccessToken)));
      absent.onClose();
    },
  );
  test(
    'Image configuration failure uses the documented CDN fallback',
    () async {
      final service = TmdbService(
        config: config,
        client: MockClient(
          (request) async => request.url.path.endsWith('configuration')
              ? http.Response('', 503)
              : jsonResponse(pageJson([42])),
        ),
      );
      addTearDown(service.onClose);
      expect(
        (await service.fetchMovies(
          category: 0,
          page: 1,
        )).movies.single.posterUrl,
        'https://image.tmdb.org/t/p/w500/poster.jpg',
      );
    },
  );
  test('Mismatched detail ID is rejected', () async {
    final service = TmdbService(
      config: config,
      client: MockClient(
        (request) async => request.url.path.endsWith('configuration')
            ? jsonResponse(imageJson)
            : jsonResponse(movieJson(99)),
      ),
    );
    addTearDown(service.onClose);
    await expectLater(
      service.detail(42),
      throwsA(
        isA<TmdbException>().having(
          (e) => e.kind,
          'kind',
          TmdbFailure.invalidData,
        ),
      ),
    );
  });
}
