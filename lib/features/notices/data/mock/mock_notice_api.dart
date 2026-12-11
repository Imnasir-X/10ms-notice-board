import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/network/connectivity_checker.dart';

/// Decides, per request, whether the debug switch wants it to fail.
class FailureGate {
  const FailureGate({
    required this.takeLoadFailure,
    required this.takeSaveFailure,
  });

  /// A gate that never fails.
  FailureGate.none() : takeLoadFailure = _never, takeSaveFailure = _never;

  final bool Function() takeLoadFailure;
  final bool Function() takeSaveFailure;

  static bool _never() => false;
}

/// A fake backend living inside Dio as an interceptor (a "mock adapter").
///
/// | Call                          | Returns                                 |
/// |-------------------------------|-----------------------------------------|
/// | GET  /notices                 | 200 `{ server_time, notices: [...] }`   |
/// | GET  /notices?filter=unread   | 200, same shape, only `is_read: false`  |
/// | POST /notices/{id}/read       | 200 `{ id, is_read: true }`             |
/// | POST /notices/read-all        | 200 `{ updated: <count> }`              |
///
/// Read flags live in memory here, so after a successful save the next GET
/// returns the new state. The device copy (for restarts) is kept by the
/// repository.
class MockNoticeApi extends Interceptor {
  MockNoticeApi({
    required this._loadSeed,
    required this._connectivity,
    FailureGate? failures,
    this._clock = DateTime.now,
    // The brief asks for both "about half a second" and a 5-second delay.
    // Loads use 5 s so the skeleton is easy to verify; saves use 0.5 s so
    // the optimistic update and rollback feel realistic. See README.
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 500),
  }) : _failures = failures ?? FailureGate.none();

  final Future<String> Function() _loadSeed;
  final ConnectivityChecker _connectivity;
  final FailureGate _failures;
  final DateTime Function() _clock;
  final Duration loadDelay;
  final Duration saveDelay;

  List<Map<String, dynamic>>? _notices;

  static final _readOne = RegExp(r'^/notices/([^/]+)/read$');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    unawaited(_answer(options, handler));
  }

  Future<void> _answer(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final isLoad = options.method.toUpperCase() == 'GET';
    await Future<void>.delayed(isLoad ? loadDelay : saveDelay);

    if (!await _connectivity.isOnline()) {
      handler.reject(
        DioException.connectionError(
          requestOptions: options,
          reason: 'The device is offline.',
        ),
      );
      return;
    }

    final failOnce = isLoad
        ? _failures.takeLoadFailure()
        : _failures.takeSaveFailure();
    if (failOnce) {
      handler.reject(_errorResponse(options, 500, 'Simulated failure'));
      return;
    }

    try {
      handler.resolve(
        Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: 200,
          data: await _route(options),
        ),
      );
    } on _MockHttpError catch (error) {
      handler.reject(_errorResponse(options, error.status, error.message));
    }
  }

  Future<Map<String, dynamic>> _route(RequestOptions options) async {
    final notices = await _store();
    final path = options.uri.path;
    final method = options.method.toUpperCase();

    if (method == 'GET' && path == '/notices') {
      final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
      final selected = notices
          .where((notice) => !unreadOnly || notice['is_read'] == false)
          .map((notice) => Map<String, dynamic>.of(notice))
          .toList();
      return {
        'server_time': _clock().toUtc().toIso8601String(),
        // EMPTY STATE: comment out the next line and hot restart to see
        // "No notices yet".
        'notices': selected,
      };
    }

    if (method == 'POST' && path == '/notices/read-all') {
      var updated = 0;
      for (final notice in notices) {
        if (notice['is_read'] == false) {
          notice['is_read'] = true;
          updated++;
        }
      }
      return {'updated': updated};
    }

    final readOne = _readOne.firstMatch(path);
    if (method == 'POST' && readOne != null) {
      final id = readOne.group(1)!;
      final notice = notices.where((n) => n['id'] == id).firstOrNull;
      if (notice == null) throw const _MockHttpError(404, 'Notice not found');
      notice['is_read'] = true;
      return {'id': id, 'is_read': true};
    }

    throw const _MockHttpError(404, 'No such endpoint');
  }

  Future<List<Map<String, dynamic>>> _store() async {
    if (_notices case final notices?) return notices;
    final decoded = jsonDecode(await _loadSeed()) as Map<String, dynamic>;
    final list = (decoded['notices'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
        .map((notice) => Map<String, dynamic>.of(notice))
        .toList();
    return _notices = list;
  }

  DioException _errorResponse(RequestOptions options, int status, String msg) {
    return DioException.badResponse(
      statusCode: status,
      requestOptions: options,
      response: Response<Map<String, dynamic>>(
        requestOptions: options,
        statusCode: status,
        data: {'message': msg},
      ),
    );
  }
}

class _MockHttpError implements Exception {
  const _MockHttpError(this.status, this.message);

  final int status;
  final String message;
}
