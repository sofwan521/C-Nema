import 'dart:convert';
import 'dart:io';
import 'package:c_nema/app/services/tmdb_config.dart';
import 'package:c_nema/app/services/tmdb_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  test(
    'Optional live TMDB smoke test (credentials never printed)',
    () async {
      String token;
      try {
        final json =
            jsonDecode(await File('config/tmdb.json').readAsString())
                as Map<String, dynamic>;
        token = json['TMDB_READ_ACCESS_TOKEN'] as String;
        if (token.trim().isEmpty) throw const FormatException();
      } catch (_) {
        fail('Konfigurasi lokal TMDB tidak tersedia atau tidak valid.');
      }
      final service = TmdbService(
        config: TmdbConfig(readAccessToken: token),
        client: http.Client(),
      );
      addTearDown(service.onClose);
      try {
        final images = await service.imageConfiguration();
        expect(images.baseUrl.startsWith('https://image.tmdb.org/'), isTrue);
        for (var category = 0; category < 3; category++) {
          final result = await service.fetchMovies(category: category, page: 1);
          expect(result.movies.isNotEmpty, isTrue);
        }
        final search = await service.fetchMovies(
          category: 0,
          page: 1,
          query: 'Interstellar',
        );
        expect(search.movies.any((movie) => movie.id == 157336), isTrue);
        final detail = await service.detail(157336);
        expect(detail.id, 157336);
        expect(detail.duration > 0, isTrue);
        expect(detail.posterUrl != null, isTrue);
        final secondPage = await service.fetchMovies(category: 0, page: 2);
        expect(secondPage.page, 2);
      } on TmdbException catch (error) {
        fail(
          'Uji TMDB langsung gagal: ${error.kind.name}. Detail respons disembunyikan.',
        );
      } catch (_) {
        fail('Uji TMDB langsung gagal. Detail privat disembunyikan.');
      }
    },
    skip: !const bool.fromEnvironment('RUN_TMDB_SMOKE'),
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
