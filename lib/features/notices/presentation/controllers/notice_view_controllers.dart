import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/time/clock_provider.dart';
import '../../domain/notice.dart';
import '../../domain/notice_category.dart';

part 'notice_view_controllers.freezed.dart';
part 'notice_view_controllers.g.dart';

enum ReadFilter { all, unread }

@freezed
abstract class NoticeFilter with _$NoticeFilter {
  const factory NoticeFilter({
    @Default(ReadFilter.all) ReadFilter read,

    /// `null` means every category.
    NoticeCategory? category,
  }) = _NoticeFilter;
}

@riverpod
class NoticeFilterController extends _$NoticeFilterController {
  @override
  NoticeFilter build() => const NoticeFilter();

  void setRead(ReadFilter read) => state = state.copyWith(read: read);

  /// Tapping the selected category again clears it.
  void toggleCategory(NoticeCategory category) => state = state.copyWith(
    category: state.category == category ? null : category,
  );
}

/// Which notice is open in place (at most one).
@riverpod
class ExpandedNotice extends _$ExpandedNotice {
  /// Taps on the same card closer together than this are one tap, so a
  /// double tap cannot open and immediately close a notice.
  static const doubleTapWindow = Duration(milliseconds: 400);

  DateTime? _lastToggle;
  String? _lastId;

  @override
  String? build() => null;

  /// Opens [id] (closing any other) or closes it if it is open. Returns
  /// `true` if this tap opened the notice.
  bool toggle(String id) {
    final now = ref.read(clockProvider)();
    final last = _lastToggle;
    if (_lastId == id &&
        last != null &&
        now.difference(last) < doubleTapWindow) {
      return false;
    }
    _lastToggle = now;
    _lastId = id;
    final opening = state != id;
    state = opening ? id : null;
    return opening;
  }
}

/// The notices to show for [filter]. The open notice stays visible under
/// "Unread" even after it becomes read, so it does not vanish while the
/// student is reading it.
List<Notice> applyNoticeFilter(
  List<Notice> notices,
  NoticeFilter filter, {
  String? keepVisibleId,
}) => [
  for (final notice in notices)
    if ((filter.category == null || notice.category == filter.category) &&
        (filter.read == ReadFilter.all ||
            !notice.isRead ||
            notice.id == keepVisibleId))
      notice,
];
