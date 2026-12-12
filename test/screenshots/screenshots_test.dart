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
  for (final weight in ['Regular', 'Bold']) {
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

  // Light is the hero (01). Every list shot keeps unread cards on screen
  // (bold title, dot, New), in light and in dark.
  testWidgets('01 notices, light', (tester) async {
    await pumpReal(tester);
    await wait(tester);
    await shoot(tester, '01_notices_light');
  });

  testWidgets('02 notices, dark', (tester) async {
    await pumpReal(tester, themeMode: ThemeMode.dark);
    await wait(tester);
    await shoot(tester, '02_notices_dark');
  });

  testWidgets('03 notice opened in place', (tester) async {
    await pumpReal(tester);
    await wait(tester);
    await tester.tap(find.text('Exam reminder'));
    await wait(tester, 800);
    await shoot(tester, '03_notice_opened');
  });

  testWidgets('04 save failed (rollback)', (tester) async {
    await pumpReal(tester);
    await wait(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    container.read(demoFailuresProvider.notifier).setFailNextSave(true);
    await tester.tap(find.text('Exam reminder'));
    await wait(tester, 900);
    await shoot(tester, '04_save_failed_rollback');
  });

  testWidgets('05 loading', (tester) async {
    await pumpReal(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await shoot(tester, '05_loading');
    await wait(tester);
  });

  testWidgets('06 loading, dark', (tester) async {
    await pumpReal(tester, themeMode: ThemeMode.dark);
    await tester.pump(const Duration(milliseconds: 450));
    await shoot(tester, '06_loading_dark');
    await wait(tester);
  });

  testWidgets('07 empty', (tester) async {
    await pumpReal(tester, seed: '{"notices": []}');
    await wait(tester);
    await shoot(tester, '07_empty');
  });

  testWidgets('08 error (offline)', (tester) async {
    connectivity.online = false;
    await pumpReal(tester);
    await wait(tester);
    await shoot(tester, '08_error_offline');
  });

  testWidgets('09 unread filter, all caught up', (tester) async {
    await pumpReal(tester);
    await wait(tester);
    await tester.tap(find.text('Unread'));
    await tester.tap(find.text('Mark all read'));
    await wait(tester, 900);
    await shoot(tester, '09_all_caught_up');
  });

  testWidgets('10 settings with demo tools', (tester) async {
    await pumpReal(tester);
    await wait(tester);
    await tester.tap(find.byTooltip('Settings'));
    await wait(tester, 800);
    await shoot(tester, '10_settings_demo_tools');
  });

  testWidgets('11 Bangla', (tester) async {
    await pumpReal(tester, locale: const Locale('bn'));
    await wait(tester);
    await shoot(tester, '11_bangla');
  });

  testWidgets('12 Bangla, notice opened, dark', (tester) async {
    await pumpReal(
      tester,
      locale: const Locale('bn'),
      themeMode: ThemeMode.dark,
    );
    await wait(tester);
    await tester.tap(find.text('পরীক্ষার অনুস্মারক'));
    await wait(tester, 800);
    await shoot(tester, '12_bangla_opened_dark');
  });

  testWidgets('13 large text', (tester) async {
    await pumpReal(tester, textScale: 1.6);
    await wait(tester);
    await shoot(tester, '13_large_text');
  });

  testWidgets('14 filter groups: All and Exams both on', (tester) async {
    await pumpReal(tester);
    await wait(tester);
    await tester.tap(find.text('Exams'));
    await wait(tester, 600);
    await shoot(tester, '14_filter_groups');
  });

  // Not for the README: Bangla digits up close (৬ vs ১ in Hind Siliguri).
  // Written to build/, which is git-ignored.
  testWidgets('digits check', (tester) async {
    await pumpReal(tester, locale: const Locale('bn'));
    await wait(tester);
    await tester.tap(find.text('পরীক্ষার অনুস্মারক'));
    await wait(tester, 800);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../build/digits/digits_bn_light.png'),
    );
    debugDisableShadows = true;
  });

  testWidgets('digits check, assignment', (tester) async {
    await pumpReal(tester, locale: const Locale('bn'));
    await wait(tester);
    final assignment = find.text('রবিবারের মধ্যে অ্যাসাইনমেন্ট জমা দাও');
    await tester.dragUntilVisible(
      assignment,
      find.byType(CustomScrollView),
      const Offset(0, -300),
    );
    await tester.tap(assignment);
    await wait(tester, 800);
    await tester.ensureVisible(assignment);
    await wait(tester, 400);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../build/digits/digits_bn_assignment.png'),
    );
    debugDisableShadows = true;
  });
}

class _FixedTheme extends ThemeModeController {
  _FixedTheme(this.mode);
  final ThemeMode mode;

  @override
  ThemeMode build() => mode;
}
