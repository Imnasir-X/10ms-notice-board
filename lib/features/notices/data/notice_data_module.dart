import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/debug/demo_failures.dart';
import '../../../core/network/connectivity_checker.dart';
import '../../../core/storage/shared_preferences_provider.dart';
import '../../../core/time/clock_provider.dart';
import '../domain/notice_repository.dart';
import 'local/read_flags_store.dart';
import 'mock/mock_notice_api.dart';
import 'notice_repository_impl.dart';

/// Where the mock JSON lives (the brief's "local JSON file").
const mockNoticesAsset = 'assets/mock/notices.json';

/// Builds the repository the app uses: Dio + the mock API interceptor +
/// device storage. Bound to `noticeRepositoryProvider` in `main`.
NoticeRepository createMockNoticeRepository(
  Ref ref, {
  Future<String> Function()? loadSeed,
  Duration loadDelay = const Duration(seconds: 5),
  Duration saveDelay = const Duration(milliseconds: 500),
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://mock.notice101.local'))
    ..interceptors.add(
      MockNoticeApi(
        loadSeed: loadSeed ?? () => rootBundle.loadString(mockNoticesAsset),
        connectivity: ref.watch(connectivityCheckerProvider),
        clock: ref.watch(clockProvider),
        failures: FailureGate(
          takeLoadFailure: () =>
              ref.read(demoFailuresProvider.notifier).takeLoadFailure(),
          takeSaveFailure: () =>
              ref.read(demoFailuresProvider.notifier).takeSaveFailure(),
        ),
        loadDelay: loadDelay,
        saveDelay: saveDelay,
      ),
    );
  return NoticeRepositoryImpl(
    dio: dio,
    readFlags: ReadFlagsStore(ref.watch(sharedPreferencesProvider)),
  );
}
