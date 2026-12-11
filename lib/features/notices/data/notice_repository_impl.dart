import 'package:dio/dio.dart';

import '../domain/notice.dart';
import '../domain/notice_failure.dart';
import '../domain/notice_repository.dart';
import 'dto/notice_dtos.dart';
import 'dto/notice_mapper.dart';
import 'local/read_flags_store.dart';

/// Talks to the (mock) API with Dio, maps wire data to domain models, keeps
/// the device copy of read flags, and turns every error into a
/// [NoticeFailure].
class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({required this._dio, required this._readFlags});

  final Dio _dio;
  final ReadFlagsStore _readFlags;

  /// Ids from the last successful fetch, so a successful "read all" can be
  /// remembered on the device too.
  Set<String> _knownIds = {};

  @override
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false}) {
    return _guard(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/notices',
        queryParameters: unreadOnly ? const {'filter': 'unread'} : null,
      );
      final dto = NoticesResponseDto.fromJson(response.data ?? const {});
      final serverTime = DateTime.parse(dto.serverTime).toLocal();

      // The mock server forgets everything on restart; the device does not.
      final readOnDevice = _readFlags.readIds();
      final notices =
          dto.notices
              .map((n) => n.toDomain(serverTime))
              .map(
                (n) => !n.isRead && readOnDevice.contains(n.id)
                    ? n.copyWith(isRead: true)
                    : n,
              )
              .where((n) => !unreadOnly || !n.isRead)
              .toList()
            ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

      if (!unreadOnly) _knownIds = {for (final n in notices) n.id};
      return NoticeFeed(serverTime: serverTime, notices: notices);
    });
  }

  @override
  Future<void> markRead(String id) {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/notices/${Uri.encodeComponent(id)}/read',
      );
      final dto = MarkReadResponseDto.fromJson(response.data ?? const {});
      if (dto.id != id || !dto.isRead) {
        throw NoticeServerFailure('Unexpected read response for $id');
      }
      await _readFlags.markRead([id]);
    });
  }

  @override
  Future<int> markAllRead() {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/notices/read-all',
      );
      final dto = ReadAllResponseDto.fromJson(response.data ?? const {});
      await _readFlags.markRead(_knownIds);
      return dto.updated;
    });
  }

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on NoticeFailure {
      rethrow;
    } on DioException catch (error) {
      throw switch (error.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => const NoticeOfflineFailure(),
        _ => NoticeServerFailure(
          'HTTP ${error.response?.statusCode}: ${error.message}',
        ),
      };
    } on Object catch (error) {
      // Malformed JSON and the like: never leak it to the UI.
      throw NoticeServerFailure(error.toString());
    }
  }
}
