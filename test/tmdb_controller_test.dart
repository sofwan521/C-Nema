import 'dart:async';
import 'package:c_nema/app/controllers/home_controller.dart';
import 'package:c_nema/app/repositories/tmdb_movie_repository.dart';
import 'package:c_nema/app/services/tmdb_config.dart';
import 'package:c_nema/app/services/tmdb_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'tmdb_test_support.dart';

void main() {
  tearDown(() async => Get.reset());
  HomeController setup(MockClient client) {
    final service = TmdbService(
      config: const TmdbConfig(readAccessToken: 'test-only'),
      client: client,
    );
    addTearDown(service.onClose);
    return Get.put(HomeController(TmdbMovieRepository(service)));
  }

  testWidgets(
    'Debounce is 400 ms and stale success or error cannot overwrite a newer search',
    (tester) async {
      final oldRequest = Completer<http.Response>();
      final newRequest = Completer<http.Response>();
      final searches = <String>[];
      final controller = setup(
        MockClient((request) async {
          if (request.url.path.endsWith('configuration')) {
            return jsonResponse(imageJson);
          }
          if (request.url.path.endsWith('search/movie')) {
            final query = request.url.queryParameters['query']!;
            searches.add(query);
            return query == 'inter' ? oldRequest.future : newRequest.future;
          }
          return jsonResponse(pageJson([101]));
        }),
      );
      await tester.pump();
      controller.query.value = 'i';
      await tester.pump(const Duration(milliseconds: 200));
      controller.query.value = 'inter';
      await tester.pump(const Duration(milliseconds: 399));
      expect(searches, isEmpty);
      await tester.pump(const Duration(milliseconds: 1));
      expect(searches, ['inter']);
      controller.query.value = 'parasite';
      await tester.pump(const Duration(milliseconds: 400));
      expect(searches, ['inter', 'parasite']);
      newRequest.complete(jsonResponse(pageJson([202])));
      await tester.pump();
      expect(controller.items.single.id, 202);
      oldRequest.complete(http.Response('private error', 503));
      await tester.pump();
      expect(controller.items.single.id, 202);
      expect(controller.error.value, isEmpty);
      controller.query.value = '';
      await tester.pump(const Duration(milliseconds: 400));
      expect(controller.items.single.id, 101);
    },
  );
  testWidgets('Old successful response is ignored after category change', (
    tester,
  ) async {
    final old = Completer<http.Response>();
    final controller = setup(
      MockClient((request) async {
        if (request.url.path.endsWith('configuration')) {
          return jsonResponse(imageJson);
        }
        if (request.url.path.endsWith('trending/movie/week')) return old.future;
        return jsonResponse(pageJson([202]));
      }),
    );
    await tester.pump();
    controller.category.value = 1;
    await tester.pump();
    expect(controller.items.single.id, 202);
    old.complete(jsonResponse(pageJson([101])));
    await tester.pump();
    expect(controller.items.single.id, 202);
  });
  testWidgets(
    'Pagination deduplicates, retries the failed page and blocks duplicate load more',
    (tester) async {
      var pageTwoCalls = 0;
      var pageThreeCalls = 0;
      final third = Completer<http.Response>();
      final controller = setup(
        MockClient((request) async {
          if (request.url.path.endsWith('configuration')) {
            return jsonResponse(imageJson);
          }
          switch (request.url.queryParameters['page']) {
            case '1':
              return jsonResponse(pageJson([101, 102], total: 3));
            case '2':
              pageTwoCalls++;
              return pageTwoCalls == 1
                  ? http.Response('', 503)
                  : jsonResponse(pageJson([102, 103], page: 2, total: 3));
            default:
              pageThreeCalls++;
              return third.future;
          }
        }),
      );
      await tester.pump();
      expect(controller.items.length, 2);
      await controller.loadMore();
      expect(controller.items.length, 2);
      expect(controller.moreError.value, isNotEmpty);
      await controller.loadMore();
      expect(pageTwoCalls, 2);
      expect(controller.items.map((movie) => movie.id), [101, 102, 103]);
      final loading = controller.loadMore();
      controller.loadMore();
      await tester.pump();
      expect(pageThreeCalls, 1);
      third.complete(jsonResponse(pageJson([104], page: 3, total: 3)));
      await loading;
      expect(controller.hasMore.value, isFalse);
      expect(controller.moreError.value, isEmpty);
    },
  );
  testWidgets(
    'Disposal cancels pending debounce and ignores responses after close',
    (tester) async {
      var searches = 0;
      final controller = setup(
        MockClient((request) async {
          if (request.url.path.endsWith('configuration')) {
            return jsonResponse(imageJson);
          }
          if (request.url.path.endsWith('search/movie')) searches++;
          return jsonResponse(pageJson([101]));
        }),
      );
      await tester.pump();
      controller.query.value = 'pending';
      await Get.delete<HomeController>();
      await tester.pump(const Duration(milliseconds: 500));
      expect(searches, 0);
    },
  );
}
