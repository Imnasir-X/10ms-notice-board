import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/mock/mock_notice_api.dart';
import 'package:notice_board/features/notices/data/notice_data_module.dart';

import '../../../helpers/fake_connectivity.dart';

void main() {
  late FakeConnectivity connectivity;
  late bool failLoad;
  late bool failSave;
  late Dio dio;

  setUp(() {
    connectivity = FakeConnectivity();
    failLoad = false;
    failSave = false;
    dio = Dio(BaseOptions(baseUrl: 'https://mock.test'))
      ..interceptors.add(
        MockNoticeApi(
          loadSeed: () async => File(mockNoticesAsset).readAsStringSync(),
          connectivity: connectivity,
          clock: () => DateTime.utc(2026, 12, 11, 10, 30),
          loadDelay: Duration.zero,
          saveDelay: Duration.zero,
          failures: FailureGate(
            takeLoadFailure: () {
              final fail = failLoad;
              failLoad = false;
              return fail;
            },
            takeSaveFailure: () {
              final fail = failSave;
              failSave = false;
              return fail;
            },
          ),
        ),
      );
  });

  Future<Map<String, dynamic>> get(String path) async =>
      (await dio.get<Map<String, dynamic>>(path)).data!;
  Future<Map<String, dynamic>> post(String path) async =>
      (await dio.post<Map<String, dynamic>>(path)).data!;

  List<dynamic> notices(Map<String, dynamic> body) =>
      body['notices'] as List<dynamic>;

  test('GET /notices returns server_time and all 12 notices', () async {
    final body = await get('/notices');
    expect(body['server_time'], '2026-12-11T10:30:00.000Z');
    expect(notices(body), hasLength(12));
  });

  test('GET /notices?filter=unread returns only is_read: false', () async {
    final body = await get('/notices?filter=unread');
    expect(notices(body), hasLength(6));
    expect(
      notices(body)
          .every((n) => (n as Map<String, dynamic>)['is_read'] == false),
      isTrue,
    );
  });

  test(
    'POST /notices/{id}/read answers { id, is_read } and is remembered',
    () async {
      expect(await post('/notices/n_001/read'), {
        'id': 'n_001',
        'is_read': true,
      });
      final unread = notices(await get('/notices?filter=unread'));
      expect(
        unread.map((n) => (n as Map<String, dynamic>)['id']),
        isNot(contains('n_001')),
      );
      expect(unread, hasLength(5));
    },
  );

  test(
    'POST /notices/read-all answers { updated } with the count changed',
    () async {
      expect(await post('/notices/read-all'), {'updated': 6});
      expect(await post('/notices/read-all'), {'updated': 0});
      expect(notices(await get('/notices?filter=unread')), isEmpty);
    },
  );

  test('unknown notice is a 404', () async {
    await expectLater(
      post('/notices/nope/read'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          404,
        ),
      ),
    );
  });

  test('offline is a connection error', () async {
    connectivity.online = false;
    await expectLater(
      get('/notices'),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.connectionError,
        ),
      ),
    );
  });

  test('debug switch fails exactly one load and one save', () async {
    failLoad = true;
    failSave = true;
    await expectLater(get('/notices'), throwsA(isA<DioException>()));
    expect(notices(await get('/notices')), hasLength(12));

    await expectLater(
      post('/notices/n_001/read'),
      throwsA(isA<DioException>()),
    );
    expect(
      notices(await get('/notices?filter=unread')),
      hasLength(6),
      reason: 'a failed save changes nothing',
    );
    expect((await post('/notices/n_001/read'))['is_read'], isTrue);
  });
}
