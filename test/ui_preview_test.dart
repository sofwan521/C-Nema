import 'dart:io';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:c_nema/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'widget_test.dart' show tapVisible;

/// Optional visual QA artifacts, generated only when explicitly requested.
void main() {
  const capture = bool.fromEnvironment('CAPTURE_UI');
  testWidgets('Capture eight UI previews with the SDK Roboto font', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final configFile = File('.dart_tool/package_config.json').absolute;
      final config =
          jsonDecode(await configFile.readAsString()) as Map<String, dynamic>;
      final packages = config['packages'] as List<dynamic>;
      final flutter = packages.cast<Map<String, dynamic>>().firstWhere(
        (package) => package['name'] == 'flutter',
      );
      final sdk = Directory.fromUri(
        configFile.uri.resolve(flutter['rootUri'] as String),
      ).parent.parent.path;
      final loader = FontLoader('Roboto')
        ..addFont(
          File(
            '$sdk/bin/cache/artifacts/material_fonts/roboto-regular.ttf',
          ).readAsBytes().then(ByteData.sublistView),
        );
      loader.addFont(
        File(
          '$sdk/bin/cache/artifacts/material_fonts/roboto-bold.ttf',
        ).readAsBytes().then(ByteData.sublistView),
      );
      await loader.load();
      final icons = FontLoader('MaterialIcons')
        ..addFont(
          File(
            '$sdk/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
          ).readAsBytes().then(ByteData.sublistView),
        );
      await icons.load();
    });
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() async => Get.reset());
    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: const CNemaApp()));
    await tester.pumpAndSettle();
    Future<void> capturePage(String name) async {
      await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()
                    as RenderRepaintBoundary)
                .toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await Directory('build/ui_preview').create(recursive: true);
        await File(
          'build/ui_preview/$name.png',
        ).writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
      expect(tester.takeException(), isNull);
    }

    await capturePage('01-login');
    await tapVisible(tester, find.byKey(const Key('toggle-register')));
    await capturePage('02-register');
    await tapVisible(tester, find.byKey(const Key('enter-demo')));
    await capturePage('03-home');
    await tapVisible(tester, find.byKey(const Key('movie-157336')));
    await capturePage('04-detail');
    await tapVisible(tester, find.byKey(const Key('write-review')));
    await capturePage('05-review');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    for (final entry in {
      1: '06-history',
      2: '07-watchlist',
      3: '08-account',
    }.entries) {
      await tapVisible(tester, find.byKey(Key('tab-${entry.key}')));
      await capturePage(entry.value);
    }
  }, skip: !capture);
}
