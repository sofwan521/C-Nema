import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../models/movie.dart';
import '../models/movie_page.dart';
import 'tmdb_config.dart';
import 'tmdb_image_configuration.dart';

enum TmdbFailure {
  credentials,
  network,
  timeout,
  notFound,
  rateLimit,
  server,
  invalidData,
}

class TmdbException implements Exception {
  const TmdbException(this.kind, this.message, {this.statusCode});
  final TmdbFailure kind;
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class TmdbService extends GetxService {
  TmdbService({
    required this.config,
    required this.client,
    this.timeout = const Duration(seconds: 12),
  });
  final TmdbConfig config;
  final http.Client client;
  final Duration timeout;
  Future<TmdbImageConfiguration>? _imageConfiguration;
  bool usedFallbackImageConfiguration = false;

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, String> query = const {},
  }) async {
    if (!config.isConfigured) {
      throw const TmdbException(
        TmdbFailure.credentials,
        'The movie catalog is not configured.',
      );
    }
    try {
      final response = await client
          .get(
            Uri.https('api.themoviedb.org', '/3/$path', query),
            headers: {
              'Authorization': 'Bearer ${config.readAccessToken.trim()}',
              'Accept': 'application/json',
            },
          )
          .timeout(timeout);
      if (response.statusCode != 200) {
        final code = response.statusCode;
        if (code == 401 || code == 403) {
          throw TmdbException(
            TmdbFailure.credentials,
            'Movie catalog access denied. Please contact support.',
            statusCode: code,
          );
        }
        if (code == 404) {
          throw TmdbException(
            TmdbFailure.notFound,
            'Movie not found.',
            statusCode: code,
          );
        }
        if (code == 429) {
          throw TmdbException(
            TmdbFailure.rateLimit,
            'Too many movie requests. Please try again shortly.',
            statusCode: code,
          );
        }
        throw TmdbException(
          TmdbFailure.server,
          'The movie catalog is unavailable. Please retry.',
          statusCode: code,
        );
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map<String, dynamic>) throw const FormatException();
      return data;
    } on TmdbException {
      rethrow;
    } on TimeoutException {
      throw const TmdbException(
        TmdbFailure.timeout,
        'The movie request timed out. Please retry.',
      );
    } on FormatException {
      throw const TmdbException(
        TmdbFailure.invalidData,
        'Unable to read movie data. Please retry.',
      );
    } catch (_) {
      throw const TmdbException(
        TmdbFailure.network,
        'Unable to connect to the movie catalog. Check your internet connection.',
      );
    }
  }

  Future<TmdbImageConfiguration> imageConfiguration() =>
      _imageConfiguration ??= _loadImages();
  Future<TmdbImageConfiguration> _loadImages() async {
    try {
      return TmdbImageConfiguration.fromJson(await _get('configuration'));
    } catch (_) {
      usedFallbackImageConfiguration = true;
      return TmdbImageConfiguration.fallback;
    }
  }

  Future<MoviePage> fetchMovies({
    required int category,
    required int page,
    String query = '',
  }) async {
    final images = await imageConfiguration();
    final search = query.trim();
    final path = search.isNotEmpty
        ? 'search/movie'
        : ['trending/movie/week', 'movie/popular', 'movie/top_rated'][category];
    final data = await _get(
      path,
      query: {
        'language': 'en-US',
        'page': '$page',
        if (search.isNotEmpty) ...{'query': search, 'include_adult': 'false'},
      },
    );
    try {
      if (data['results'] is! List ||
          data['page'] is! num ||
          data['total_pages'] is! num ||
          (data['page'] as num) < 1 ||
          (data['total_pages'] as num) < 0) {
        throw const FormatException();
      }
      return MoviePage(
        movies: (data['results'] as List).map((entry) {
          if (entry is! Map<String, dynamic>) throw const FormatException();
          return Movie.fromJson(
            entry,
            posterUrl: images.posterUrl(
              entry['poster_path'] is String
                  ? entry['poster_path'] as String
                  : null,
            ),
          );
        }).toList(),
        page: (data['page'] as num).toInt(),
        totalPages: (data['total_pages'] as num).toInt(),
      );
    } catch (_) {
      throw const TmdbException(
        TmdbFailure.invalidData,
        'Unable to read the movie list. Please retry.',
      );
    }
  }

  Future<Movie> detail(int id) async {
    final images = await imageConfiguration();
    final primary = await _get('movie/$id', query: {'language': 'en-US'});
    if (primary['id'] != id) {
      throw const TmdbException(
        TmdbFailure.invalidData,
        'Movie details do not match your selection. Please retry.',
      );
    }
    final data = Map<String, dynamic>.from(primary);
    try {
      return Movie.fromJson(
        data,
        posterUrl: images.posterUrl(
          data['poster_path'] is String ? data['poster_path'] as String : null,
        ),
      );
    } catch (_) {
      throw const TmdbException(
        TmdbFailure.invalidData,
        'Unable to read movie details. Please retry.',
      );
    }
  }

  @override
  void onClose() {
    client.close();
    super.onClose();
  }
}
