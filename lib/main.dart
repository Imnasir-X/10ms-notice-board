import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/storage/shared_preferences_provider.dart';
import 'features/notices/data/notice_data_module.dart';
import 'features/notices/domain/notice_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  EasyLocalization.logger.enableBuildModes = [];
  await initializeDateFormatting();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      // Bangla first, as most students read it best; English is one tap
      // away in Settings, and the choice is remembered.
      startLocale: const Locale('bn'),
      fallbackLocale: const Locale('en'),
      child: ProviderScope(
        // Errors are shown to the student with a Retry button, so Riverpod's
        // automatic retry is switched off: a failed load stays failed until
        // the user asks again.
        retry: (retryCount, error) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          // Composition root: the only place that knows about the data layer.
          noticeRepositoryProvider.overrideWith(createMockNoticeRepository),
        ],
        child: const NoticeBoardApp(),
      ),
    ),
  );
}
