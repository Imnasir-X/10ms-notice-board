import '../../domain/notice.dart';
import '../../domain/notice_category.dart';
import 'notice_dtos.dart';

final _timeOnly = RegExp(r'^(\d{2}):(\d{2})(?::(\d{2}))?$');

/// Turns the wire `published_at` into a real [DateTime] in local time.
///
/// The brief's sample notices carry only a time of day ("09:45:00"). Such a
/// value is read as "today at that time" on the server's clock; if that would
/// be later than the server time it must have been yesterday. Full ISO-8601
/// values are used as they are.
DateTime parsePublishedAt(String raw, DateTime serverTime) {
  final match = _timeOnly.firstMatch(raw.trim());
  if (match == null) return DateTime.parse(raw).toLocal();

  final server = serverTime.toLocal();
  var candidate = DateTime(
    server.year,
    server.month,
    server.day,
    int.parse(match.group(1)!),
    int.parse(match.group(2)!),
    int.parse(match.group(3) ?? '0'),
  );
  if (candidate.isAfter(server)) {
    candidate = DateTime(
      server.year,
      server.month,
      server.day - 1,
      candidate.hour,
      candidate.minute,
      candidate.second,
    );
  }
  return candidate;
}

NoticeCategory parseCategory(String raw) => NoticeCategory.values.firstWhere(
  (category) => category.name == raw.toLowerCase(),
  orElse: () => NoticeCategory.general,
);

extension NoticeDtoMapper on NoticeDto {
  Notice toDomain(DateTime serverTime) => Notice(
    id: id,
    category: parseCategory(category),
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: parsePublishedAt(publishedAt, serverTime),
    isRead: isRead,
  );
}
