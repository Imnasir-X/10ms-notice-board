import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:notice_board/features/notices/presentation/formatting/relative_time.dart';

void main() {
  final now = DateTime(2026, 12, 11, 16, 30); // a Friday

  test('just now, minutes and hours today', () {
    expect(
      relativeTimeOf(now.subtract(const Duration(seconds: 20)), now),
      isA<JustNow>(),
    );
    expect(
      (relativeTimeOf(
        now.subtract(const Duration(minutes: 5)),
        now,
      ) as MinutesAgo).minutes,
      5,
    );
    expect(
      (relativeTimeOf(DateTime(2026, 12, 11, 14, 10), now) as HoursAgo).hours,
      2,
    );
  });

  test('yesterday, then weekday within a week, then a date', () {
    expect(relativeTimeOf(DateTime(2026, 12, 10, 23), now), isA<Yesterday>());
    final monday = relativeTimeOf(DateTime(2026, 12, 7, 9), now);
    expect(monday, isA<OnWeekday>());
    expect(relativeTimeOf(DateTime(2026, 12, 2, 9), now), isA<OnDate>());
  });

  test('a time in the future (clock skew) reads as just now', () {
    expect(
      relativeTimeOf(now.add(const Duration(minutes: 3)), now),
      isA<JustNow>(),
    );
  });

  group('Bangla wording', () {
    setUpAll(initializeDateFormatting);

    test('weekdays and dates use full Bangla words and digits', () {
      // 9 Dec 2026 is a Wednesday.
      expect(
        formatRelativeTime(OnWeekday(DateTime(2026, 12, 9)), 'bn'),
        'বুধবার',
      );
      expect(
        formatRelativeTime(OnDate(DateTime(2026, 12, 2)), 'bn'),
        '২ ডিসেম্বর',
      );
    });

    test('English keeps the short forms', () {
      expect(formatRelativeTime(OnWeekday(DateTime(2026, 12, 9)), 'en'), 'Wed');
      expect(formatRelativeTime(OnDate(DateTime(2026, 12, 2)), 'en'), 'Dec 2');
    });
  });
}
