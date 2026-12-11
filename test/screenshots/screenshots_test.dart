// Renders every screen and state to docs/screenshots/ with real fonts.
//
// Not part of the normal test run (pixels differ between machines). To
// regenerate:
//   SCREENSHOTS=1 TZ=Asia/Dhaka FLUTTER_ROOT=<flutter sdk> \
//   flutter test test/screenshots --update-goldens
@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/core/debug/demo_failures.dart';
import 'package:notice_board/core/network/connectivity_checker.dart';
import 'package:notice_board/core/settings/theme_mode_controller.dart';
import 'package:notice_board/features/notices/data/notice_data_module.dart';
import 'package:notice_board/features/notices/domain/notice_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_connectivity.dart';
import '../helpers/pump_app.dart';

final _enabled = Platform.environment['SCREENSHOTS'] == '1';

Future<void> _loadFonts() async {
  final sdk = Platform.environment['FLUTTER_ROOT']!;
  final material = '$sdk/bin/cache/artifacts/material_fonts';
  Future<ByteData> read(String path) async =>
      ByteData.sublistView(await File(path).readAsBytes());

  final roboto = FontLoader('Roboto');
  for (final weight in ['Light', 'Regular', 'Medium', 'Bold', 'Black']) {
    roboto.addFont(read('$material/Roboto-$weight.ttf'));
  }
  final hind = FontLoader('HindSiliguri');
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    hind.addFont(read('assets/fonts/HindSiliguri-$weight.ttf'));
  }
  await hind.load();
  await roboto.load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(read('$material/MaterialIcons-Regular.otf'))).load();
}

void main() {
  if (!_enabled) {
    test('screenshots (set SCREENSHOTS=1 to render)', () {}, skip: true);
    return;
  }

  setUpAll(_loadFonts);

  late FakeConnectivity connectivity;
  setUp(() {
    // Each screenshot starts from a fresh install.
    SharedPreferences.setMockInitialValues({});
    connectivity = FakeConnectivity();
  });

  Future<void> wait(WidgetTester tester, [int ms = 1200]) async {
    for (var i = 0; i < ms ~/ 50; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> pumpReal(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    double textScale = 1,
    ThemeMode themeMode = ThemeMode.light,
    String? seed,
  }) {
    // Tests draw shadows as hard black outlines unless this is off.
    debugDisableShadows = false;
    return pumpNoticeApp(
      tester,
      locale: locale,
      textScale: textScale,
      overrides: [
        connectivityCheckerProvider.overrideWithValue(connectivity),
        themeModeControllerProvider.overrideWith(() => _FixedTheme(themeMode)),
        noticeRepositoryProvider.overrideWith(
          (ref) => createMockNoticeRepository(
            ref,
            loadSeed: () async =>
                seed ?? File(mockNoticesAsset).readAsStringSync(),
            loadDelay: const Duration(milliseconds: 600),
            saveDelay: const Duration(milliseconds: 300),
          ),
        ),
      ],
    );
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../docs/screenshots/$name.png'),
    );
    debugDisableShadows = true;
  }

  testWidgets('01 notices', (tester) async {
    await pumpReal(tester);
    await wait(tester);
    await shoot(tester, '01_notices');
  });

  testWidgets('02 notice opened in place', (tester) async {
    await pumpReal(tester);
    await wait(tester);
    await tester.tap(find.text('Exam reminder'));
    await wait(tester, 800);
    await shoot(tester, '02_notice_opened');
  });

  testWidgets('03 save failed (rollback)', (tester) async {
    await pumpReal(tester);
    await wait(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    container.read(demoFailuresProvider.notifier).setFailNextSave(true);
    await tester.tap(find.text('Exam reminder'));
    await wait(tester, 900);
    await shoot(tester, '03_save_failed_rollback');
  });

  testWidgets('04 loading', (tester) async {
    await pumpReal(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await shoot(tester, '04_loading');
    await wait(tester);
  });

  testWidgets('05 empty', (tester) async {
    await pumpReal(tester, seed: '{"notices": []}');
    await wait(tester);
    await shoot(tester, '05_empty');
  });

  testWidgets('06 error (offline)', (tester) async {
    connectivity.online = false;
    await pumpReal(tester);
    await wait(tester);
    await shoot(tester, '06_error_offline');
  });

  testWidgets('07 unread filter, all caught up', (tester) async {
    await pumpReal(tester);
    await wait(tester);
    await tester.tap(find.text('Unread'));
    await tester.tap(find.text('Mark all read'));
    await wait(tester, 900);
    await shoot(tester, '07_unread_all_caught_up');
  });

  testWidgets('08 Bangla', (tester) async {
    await pumpReal(tester, locale: const Locale('bn'));
    await wait(tester);
    await shoot(tester, '08_bangla');
  });

  testWidgets('09 dark mode', (tester) async {
    await pumpReal(tester, themeMode: ThemeMode.dark);
    await wait(tester);
    await tester.tap(find.text('Exam reminder'));
    await wait(tester, 800);
    await shoot(tester, '09_dark');
  });

  testWidgets('10 settings and demo tools', (tester) async {
    await pumpReal(tester);
    await wait(tester);
    await tester.tap(find.byTooltip('Settings'));
    await wait(tester, 800);
    await shoot(tester, '10_settings');
  });

  testWidgets('12 loading, dark', (tester) async {
    await pumpReal(tester, themeMode: ThemeMode.dark);
    await tester.pump(const Duration(milliseconds: 450));
    await shoot(tester, '12_loading_dark');
    await wait(tester);
  });

  testWidgets('11 large text', (tester) async {
    await pumpReal(tester, textScale: 1.6);
    await wait(tester);
    await shoot(tester, '11_large_text');
  });
}

class _FixedTheme extends ThemeModeController {
  _FixedTheme(this.mode);
  final ThemeMode mode;

  @override
  ThemeMode build() => mode;
}
