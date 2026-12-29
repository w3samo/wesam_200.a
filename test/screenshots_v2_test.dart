// Temporary screenshot harness (not part of the app test suite).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tenders_platform/app_router.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/main.dart';

class _RealHttp extends HttpOverrides {}

String? _token;

Future<void> _loadFont(String family, String path) async {
  final bytes = await File(path).readAsBytes();
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.view(bytes.buffer)));
  await loader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    HttpOverrides.global = _RealHttp();
    ApiClient().init();
    await _loadFont('Cairo', 'assets/fonts/Cairo-Regular.ttf');
    await _loadFont('Cairo', 'assets/fonts/Cairo-Bold.ttf');
    // Device fallback fonts would render Arabic; map them to Cairo in tests.
    await _loadFont('Ahem', 'assets/fonts/Cairo-Regular.ttf');
    await _loadFont('Ahem', 'assets/fonts/Cairo-Bold.ttf');
    await _loadFont('Roboto', 'assets/fonts/Cairo-Regular.ttf');
    await _loadFont('Roboto', 'assets/fonts/Cairo-Bold.ttf');
    await _loadFont(
      'MaterialIcons',
      '/home/hatch/workspace/tools/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async {
        switch (call.method) {
          case 'read':
            return _token;
          case 'write':
            _token = (call.arguments as Map)['value'] as String?;
            return null;
          case 'delete':
            _token = null;
            return null;
          case 'readAll':
            return <String, String>{};
          case 'containsKey':
            return _token != null;
          default:
            return null;
        }
      },
    );
    SharedPreferences.setMockInitialValues({
      'user_type': 'company',
      'app_locale': 'ar',
      'user_id': '11',
      'user_data': jsonEncode({
        'id': 11,
        'name': 'شركة الأفق للطاقة',
        'email': 'company@demo.test',
        'type': 'company',
        'business_name': 'شركة الأفق للطاقة',
        'is_verified': true,
      }),
    });
  });

  testWidgets('capture v2 screenshots', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Future<void> settle([int ms = 2500]) async {
      final rounds = (ms / 250).ceil();
      for (var i = 0; i < rounds; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 250)));
        await tester.pump(const Duration(milliseconds: 60));
      }
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
    }

    Future<void> shot(String name) async {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens_v2/$name.png'),
      );
    }

    _token = null;
    await tester.pumpWidget(const MyApp());
    await settle(1500);
    await shot('01-landing');

    AppRouter.router.go('/forgot-password');
    await settle(1200);
    await shot('05-forgot-password');

    _token = 'demo-token-company';
    AppRouter.router.go('/company/dashboard');
    await settle(3500);
    await shot('06-company-dashboard');

    AppRouter.router.go('/company/chats');
    await settle(3000);
    await shot('02-conversations');

    AppRouter.router.go('/chat/1',
        extra: {'title': 'وسام عوكل'});
    await settle(3000);
    await shot('03-chat');

    AppRouter.router.go('/company/tenders/1/upload-proof',
        extra: {'tenderTitle': 'توريد وتركيب منظومة طاقة شمسية لمبنى إداري'});
    await settle(2000);
    await shot('04-payment-proof');

    AppRouter.router.go('/company/tenders/1/edit');
    await settle(3000);
    await shot('07-edit-tender');

    AppRouter.router.go('/company/tenders/1/attachments',
        extra: {'tenderTitle': 'توريد وتركيب منظومة طاقة شمسية لمبنى إداري'});
    await settle(3000);
    await shot('08-manage-attachments');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
