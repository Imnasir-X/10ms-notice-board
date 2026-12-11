import 'package:easy_localization/easy_localization.dart';

/// How long ago something happened, before it is put into words.
sealed class RelativeTime {
  const RelativeTime();
}

final class JustNow extends RelativeTime {
  const JustNow();
}

final class MinutesAgo extends RelativeTime {
  const MinutesAgo(this.minutes);
  final int minutes;
}

final class HoursAgo extends RelativeTime {
  const HoursAgo(this.hours);
  final int hours;
}

final class Yesterday extends RelativeTime {
  const Yesterday();
}

/// Within the last week: shown as the weekday ("Mon").
final class OnWeekday extends RelativeTime {
  const OnWeekday(this.date);
  final DateTime date;
}

/// Older: shown as a short date ("2 Dec").
final class OnDate extends RelativeTime {
  const OnDate(this.date);
  final DateTime date;
}

RelativeTime relativeTimeOf(DateTime moment, DateTime now) {
  final local = moment.toLocal();
  final nowLocal = now.toLocal();
  final diff = nowLocal.difference(local);
  if (diff < const Duration(minutes: 1)) return const JustNow();
  if (diff < const Duration(hours: 1)) return MinutesAgo(diff.inMinutes);

  final today = DateTime(nowLocal.year, nowLocal.month, nowLocal.day);
  final day = DateTime(local.year, local.month, local.day);
  final daysAgo = (today.difference(day).inHours / 24).round();
  if (daysAgo <= 0) return HoursAgo(diff.inHours);
  if (daysAgo == 1) return const Yesterday();
  if (daysAgo < 7) return OnWeekday(local);
  return OnDate(local);
}

/// Puts a [RelativeTime] into words for [locale] ("2 h ago", "২ ঘণ্টা আগে").
///
/// Bangla uses Bangla digits and the full words people say: "বুধবার"
/// rather than the abbreviation "বুধ", and "২ ডিসেম্বর" for older dates.
String formatRelativeTime(RelativeTime time, String locale) {
  String number(int n) => NumberFormat.decimalPattern(locale).format(n);
  final bangla = locale.startsWith('bn');
  return switch (time) {
    JustNow() => 'time.justNow'.tr(),
    MinutesAgo(:final minutes) => 'time.minutesAgo'.tr(
      namedArgs: {'n': number(minutes)},
    ),
    HoursAgo(:final hours) => 'time.hoursAgo'.tr(
      namedArgs: {'n': number(hours)},
    ),
    Yesterday() => 'time.yesterday'.tr(),
    OnWeekday(:final date) =>
      (bangla ? DateFormat.EEEE(locale) : DateFormat.E(locale)).format(date),
    OnDate(:final date) =>
      (bangla ? DateFormat.MMMMd(locale) : DateFormat.MMMd(locale)).format(
        date,
      ),
  };
}
