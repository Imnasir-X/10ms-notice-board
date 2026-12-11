import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/notice.dart';
import '../../domain/notice_failure.dart';
import '../../domain/notice_repository.dart';

part 'notices_controller.freezed.dart';
part 'notices_controller.g.dart';

/// What happened to a save the UI asked for.
enum SaveOutcome {
  /// The server confirmed it.
  saved,

  /// The server refused; the affected notices were rolled back.
  failed,

  /// Nothing to do: already read, or the same save is still in flight
  /// (double tap).
  ignored,
}

@freezed
abstract class NoticesState with _$NoticesState {
  const NoticesState._();

  const factory NoticesState({
    required List<Notice> notices,
    required DateTime serverTime,

    /// Notices shown as read while their save is still in flight.
    @Default(<String>{}) Set<String> pendingIds,

    /// True while "Mark all read" is in flight.
    @Default(false) bool markingAll,
  }) = _NoticesState;

  int get unreadCount => notices.where((notice) => !notice.isRead).length;
}

/// Owns the list and every change to read state.
///
/// Rules:
/// * Opening a notice and "Mark all read" are optimistic: the UI changes at
///   once and the save runs behind it.
/// * A failed save rolls back only the notices that save touched.
/// * A save already in flight is never sent twice (double-tap guard).
/// * Pull to refresh keeps the optimistic value of pending notices, so a
///   refresh that lands mid-save cannot flip them back to unread.
@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  /// Bumped by every load so a slow, older response can never overwrite a
  /// newer one.
  int _generation = 0;

  NoticeRepository get _repository => ref.read(noticeRepositoryProvider);

  @override
  Future<NoticesState> build() async {
    _generation++;
    final feed = await ref.watch(noticeRepositoryProvider).fetchNotices();
    return NoticesState(notices: feed.notices, serverTime: feed.serverTime);
  }

  /// Full reload behind skeletons: used by Retry on the error view.
  Future<void> reload() async {
    final generation = ++_generation;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(_repository.fetchNotices);
    if (!ref.mounted || generation != _generation) return;
    state = switch (result) {
      AsyncData(:final value) => AsyncData(
        NoticesState(notices: value.notices, serverTime: value.serverTime),
      ),
      AsyncError(:final error, :final stackTrace) => AsyncError(
        error,
        stackTrace,
      ),
      _ => state,
    };
  }

  /// Pull to refresh: the list stays on screen; on failure it is kept and
  /// `false` is returned so the UI can say so.
  Future<bool> refresh() async {
    final generation = ++_generation;
    try {
      final feed = await _repository.fetchNotices();
      if (!ref.mounted || generation != _generation) return true;
      // Read the state *now*, after the await: saves may have started or
      // finished while the request was in flight.
      final current = state.value;
      final pending = current?.pendingIds ?? const <String>{};
      final merged = [
        for (final notice in feed.notices)
          pending.contains(notice.id) ? notice.copyWith(isRead: true) : notice,
      ];
      state = AsyncData(
        current == null
            ? NoticesState(notices: merged, serverTime: feed.serverTime)
            : current.copyWith(notices: merged, serverTime: feed.serverTime),
      );
      return true;
    } on NoticeFailure {
      return false;
    }
  }

  /// Optimistically marks one notice read (called when it is opened).
  Future<SaveOutcome> markRead(String id) async {
    final current = state.value;
    if (current == null || current.markingAll) return SaveOutcome.ignored;
    final notice = current.notices.where((n) => n.id == id).firstOrNull;
    if (notice == null || notice.isRead || current.pendingIds.contains(id)) {
      return SaveOutcome.ignored;
    }

    _update(
      (s) => s.copyWith(
        notices: _setRead(s.notices, {id}, isRead: true),
        pendingIds: {...s.pendingIds, id},
      ),
    );

    try {
      await _repository.markRead(id);
      _update((s) => s.copyWith(pendingIds: s.pendingIds.difference({id})));
      return SaveOutcome.saved;
    } on NoticeFailure {
      _rollback({id});
      return SaveOutcome.failed;
    }
  }

  /// Optimistically marks every unread notice read.
  Future<SaveOutcome> markAllRead() async {
    final current = state.value;
    if (current == null || current.markingAll) return SaveOutcome.ignored;
    final ids = {
      for (final n in current.notices)
        if (!n.isRead && !current.pendingIds.contains(n.id)) n.id,
    };
    if (ids.isEmpty) return SaveOutcome.ignored;

    _update(
      (s) => s.copyWith(
        notices: _setRead(s.notices, ids, isRead: true),
        pendingIds: {...s.pendingIds, ...ids},
        markingAll: true,
      ),
    );

    try {
      await _repository.markAllRead();
      _update(
        (s) => s.copyWith(
          pendingIds: s.pendingIds.difference(ids),
          markingAll: false,
        ),
      );
      return SaveOutcome.saved;
    } on NoticeFailure {
      _rollback(ids, endMarkAll: true);
      return SaveOutcome.failed;
    }
  }

  /// Puts exactly [ids] back to unread; nothing else is touched.
  void _rollback(Set<String> ids, {bool endMarkAll = false}) {
    _update(
      (s) => s.copyWith(
        notices: _setRead(s.notices, ids, isRead: false),
        pendingIds: s.pendingIds.difference(ids),
        markingAll: endMarkAll ? false : s.markingAll,
      ),
    );
  }

  void _update(NoticesState Function(NoticesState current) change) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) return;
    state = AsyncData(change(current));
  }

  static List<Notice> _setRead(
    List<Notice> notices,
    Set<String> ids, {
    required bool isRead,
  }) => [
    for (final notice in notices)
      ids.contains(notice.id) ? notice.copyWith(isRead: isRead) : notice,
  ];
}
