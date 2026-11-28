import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  test(
    'Optional read-only Supabase configuration and anonymous-grant check',
    () async {
      final client = http.Client();
      addTearDown(client.close);
      try {
        final config =
            jsonDecode(await File('config/supabase.json').readAsString())
                as Map<String, dynamic>;
        final base = Uri.parse(config['SUPABASE_URL'] as String);
        final key = config['SUPABASE_PUBLISHABLE_KEY'] as String;
        final settings = await client
            .get(base.resolve('/auth/v1/settings'), headers: {'apikey': key})
            .timeout(const Duration(seconds: 12));
        if (settings.statusCode != 200) {
          fail(
            'Supabase Auth belum dapat dihubungi; respons privat tidak dicetak.',
          );
        }
        final body = jsonDecode(settings.body) as Map<String, dynamic>;
        // Only public configuration booleans and table state are reported.
        // ignore: avoid_print
        print(
          'Supabase Auth reachable; email verification ${body['mailer_autoconfirm'] == false ? 'required' : 'check project settings'}.',
        );
        for (final table in ['reviews', 'watchlist']) {
          final response = await client
              .get(
                base.resolve('/rest/v1/$table?select=id&limit=0'),
                headers: {'apikey': key},
              )
              .timeout(const Duration(seconds: 12));
          if (response.statusCode == 200) {
            fail(
              'Akses anonim $table belum ditolak oleh grants. Tinjau migration sebelum dipakai.',
            );
          }
          if (response.statusCode != 401 &&
              response.statusCode != 403 &&
              response.statusCode != 404) {
            fail('Status schema $table belum dapat diverifikasi.');
          }
          // ignore: avoid_print
          print(
            '$table: ${response.statusCode == 404 ? 'not available; migration still needs manual application' : 'anonymous access denied; ownership tests still require SQL execution'}.',
          );
        }
      } catch (_) {
        fail(
          'Pemeriksaan Supabase belum berhasil. Detail koneksi dan kredensial disembunyikan.',
        );
      }
    },
    skip: !const bool.fromEnvironment('RUN_SUPABASE_CHECK'),
    timeout: const Timeout(Duration(minutes: 1)),
  );
}
