import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notice.dart';

part 'notice_repository.g.dart';

/// What the presentation layer may ask of notices. It throws only
/// [NoticeFailure]s.
abstract interface class NoticeRepository {
  /// All notices, newest first. With [unreadOnly] the server filters to
  /// `is_read: false`.
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false});

  /// Marks one notice read on the server and remembers it on the device.
  Future<void> markRead(String id);

  /// Marks every notice read; returns how many changed on the server.
  Future<int> markAllRead();
}

/// Declared here (domain) and bound to the mock implementation in `main`,
/// so screens depend on the contract and never import the data layer.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) => throw UnimplementedError(
  'Override noticeRepositoryProvider with a data-layer implementation.',
);
