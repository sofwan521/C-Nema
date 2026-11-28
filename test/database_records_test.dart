import 'package:c_nema/app/models/database_records.dart';
import 'package:c_nema/app/services/supabase_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Supabase config accepts only HTTPS and a client publishable key', () {
    const valid = SupabaseConfig(
      url: 'https://example.supabase.co',
      publishableKey: 'sb_publishable_unit_test_only',
    );
    expect(valid.isConfigured, isTrue);
    expect(valid.toString(), isNot(contains(valid.publishableKey)));
    expect(
      const SupabaseConfig(url: '', publishableKey: '').isConfigured,
      isFalse,
    );
    expect(
      const SupabaseConfig(
        url: 'https://example.supabase.co',
        publishableKey: 'sb_secret_never_use_in_app',
      ).isConfigured,
      isFalse,
    );
    expect(
      const SupabaseConfig(
        url: 'http://example.supabase.co',
        publishableKey: 'sb_publishable_unit_test_only',
      ).isConfigured,
      isFalse,
    );
  });
  test('Review and watchlist row models round trip without API calls', () {
    final review = ReviewRecord(
      userId: 'user-a',
      movieId: 157336,
      title: 'Interstellar',
      genres: ['Drama', 'Sci-Fi'],
      releaseYear: 2014,
      rating: 5,
      reviewText: 'Bagus',
      watchedDate: DateTime(2026, 11, 1),
    );
    final json = review.toJson();
    expect(json.containsKey('id'), isFalse);
    expect(json.containsKey('created_at'), isFalse);
    expect(json['watched_date'], '2026-11-01');
    final parsed = ReviewRecord.fromJson(json);
    expect(parsed.rating, 5);
    expect(parsed.genres, ['Drama', 'Sci-Fi']);
    final watchlist = WatchlistRecord.fromJson({...json, 'id': 'uuid-row'});
    expect(watchlist.toJson()['id'], 'uuid-row');
    expect(watchlist.movieId, review.movieId);
  });
}
