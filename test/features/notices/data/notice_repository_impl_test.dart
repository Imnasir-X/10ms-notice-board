import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/local/read_flags_store.dart';
import 'package:notice_board/features/notices/data/mock/mock_notice_api.dart';
import 'package:notice_board/features/notices/data/notice_data_module.dart';
import 'package:notice_board/features/notices/data/notice_repository_impl.dart';
import 'package:notice_board/features/notices/domain/notice_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_connectivity.dart';

void main() {
  late FakeConnectivity connectivity;
  var failSave = false;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    connectivity = FakeConnectivity();
    failSave = false;
  });

  /// A fresh "app start": new mock server memory, same device storage.
  Future<NoticeRepositoryImpl> start() async {
    final dio = Dio(BaseOptions(baseUrl: 'https://mock.test'))
      ..interceptors.add(
        MockNoticeApi(
          loadSeed: () async => File(mockNoticesAsset).readAsStringSync(),
          connectivity: connectivity,
          loadDelay: Duration.zero,
          saveDelay: Duration.zero,
          failures: FailureGate(
            takeLoadFailure: () => false,
            takeSaveFailure: () {
              final fail = failSave;
              failSave = false;
              return fail;
            },
          ),
        ),
      );
    return NoticeRepositoryImpl(
      dio: dio,
      readFlags: ReadFlagsStore(await SharedPreferences.getInstance()),
    );
  }

  test('notices come back newest first', () async {
    final feed = await (await start()).fetchNotices();
    final times = feed.notices.map((n) => n.publishedAt).toList();
    expect(times, [...times]..sort((a, b) => b.compareTo(a)));
  });

  test('a read survives a restart even though the server forgot it', () async {
    final first = await start();
    await first.fetchNotices();
    await first.markRead('n_003');

    final restarted = await start();
    final feed = await restarted.fetchNotices();
    expect(feed.notices.firstWhere((n) => n.id == 'n_003').isRead, isTrue);

    final unread = await restarted.fetchNotices(unreadOnly: true);
    expect(unread.notices.map((n) => n.id), isNot(contains('n_003')));
  });

  test('read all survives a restart', () async {
    final first = await start();
    await first.fetchNotices();
    expect(await first.markAllRead(), 6);

    final feed = await (await start()).fetchNotices();
    expect(feed.notices.where((n) => !n.isRead), isEmpty);
  });

  test('a failed save is not stored on the device', () async {
    final repository = await start();
    failSave = true;
    await expectLater(
      repository.markRead('n_001'),
      throwsA(isA<NoticeServerFailure>()),
    );
    final prefs = await SharedPreferences.getInstance();
    expect(ReadFlagsStore(prefs).readIds(), isEmpty);
  });

  test('offline becomes NoticeOfflineFailure', () async {
    connectivity.online = false;
    await expectLater(
      (await start()).fetchNotices(),
      throwsA(isA<NoticeOfflineFailure>()),
    );
  });
}
