import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/app/app.dart';
import 'package:notice_board/core/storage/shared_preferences_provider.dart';
import 'package:notice_board/core/time/clock_provider.dart';
import 'package:notice_board/features/notices/domain/notice_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_notice_repository.dart';

bool _initialised = false;

Future<void> initTestEnvironment() async {
  if (_initialised) return;
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();
  EasyLocalization.logger.enableBuildModes = [];
  await initializeDateFormatting();
  _initialised = true;
}

/// Pumps the real app around [repository] (or the overrides' own one), in [locale], and waits for the
/// translations to load. The first notices load is left to the caller.
Future<void> pumpNoticeApp(
  WidgetTester tester, {
  NoticeRepository? repository,
  Locale locale = const Locale('en'),
  double textScale = 1,
  Size size = const Size(390, 844),
  List<Override> overrides = const [],
}) async {
  await initTestEnvironment();
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: locale,
      saveLocale: false,
      assetLoader: const _FileTranslationsLoader(),
      child: ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          if (repository != null)
            noticeRepositoryProvider.overrideWithValue(repository),
          clockProvider.overrideWithValue(() => testNow),
          ...overrides,
        ],
        child: const NoticeBoardApp(),
      ),
    ),
  );
  for (var i = 0; i < 5 && find.byType(Scaffold).evaluate().isEmpty; i++) {
    await tester.pump();
  }
}

/// Lets pending futures and short animations finish without waiting for
/// endless ones (the skeleton pulse).
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Reads the real translation files synchronously. Going through the asset
/// bundle works for the first test only: its cached futures belong to the
/// first test's fake-async zone and never complete in later tests.
class _FileTranslationsLoader extends AssetLoader {
  const _FileTranslationsLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    final file = File('$path/${locale.languageCode}.json');
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }
}
