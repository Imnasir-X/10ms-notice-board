import 'dart:async';

import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notice_category.dart';
import 'package:notice_board/features/notices/domain/notice_failure.dart';
import 'package:notice_board/features/notices/domain/notice_repository.dart';

final testNow = DateTime(2026, 12, 11, 16, 30);

Notice testNotice(
  String id, {
  bool isRead = false,
  NoticeCategory category = NoticeCategory.general,
  Duration age = const Duration(hours: 2),
}) => Notice(
  id: id,
  category: category,
  titleEn: 'Title $id',
  titleBn: 'শিরোনাম $id',
  bodyEn: 'Body of $id',
  bodyBn: 'বিস্তারিত $id',
  publishedAt: testNow.subtract(age),
  isRead: isRead,
);

/// A hand-driven repository: tests decide when each call finishes and
/// whether it fails.
class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository(this.notices);

  List<Notice> notices;

  int fetchCalls = 0;
  final List<String> markReadCalls = [];
  int markAllCalls = 0;

  /// When set, the next call of that kind throws it (once).
  NoticeFailure? failNextFetch;
  NoticeFailure? failNextSave;

  /// When set, saves wait for this before answering.
  Completer<void>? saveGate;

  /// When set, fetches wait for this before answering.
  Completer<void>? fetchGate;

  @override
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false}) async {
    fetchCalls++;
    await fetchGate?.future;
    final failure = failNextFetch;
    if (failure != null) {
      failNextFetch = null;
      throw failure;
    }
    return NoticeFeed(
      serverTime: testNow,
      notices: [
        for (final n in notices)
          if (!unreadOnly || !n.isRead) n,
      ],
    );
  }

  @override
  Future<void> markRead(String id) async {
    markReadCalls.add(id);
    await saveGate?.future;
    _maybeFail();
    notices = [
      for (final n in notices) n.id == id ? n.copyWith(isRead: true) : n,
    ];
  }

  @override
  Future<int> markAllRead() async {
    markAllCalls++;
    await saveGate?.future;
    _maybeFail();
    final updated = notices.where((n) => !n.isRead).length;
    notices = [for (final n in notices) n.copyWith(isRead: true)];
    return updated;
  }

  void _maybeFail() {
    final failure = failNextSave;
    if (failure != null) {
      failNextSave = null;
      throw failure;
    }
  }
}
