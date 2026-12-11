import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/dto/notice_dtos.dart';
import 'package:notice_board/features/notices/data/dto/notice_mapper.dart';
import 'package:notice_board/features/notices/domain/notice_category.dart';

void main() {
  group('parsePublishedAt', () {
    final server = DateTime(2026, 12, 11, 16, 30);

    test('time-only earlier than server time is today', () {
      expect(
        parsePublishedAt('09:45:00', server),
        DateTime(2026, 12, 11, 9, 45),
      );
    });

    test('time-only later than server time was yesterday', () {
      expect(
        parsePublishedAt('19:00:00', server),
        DateTime(2026, 12, 10, 19, 0),
      );
    });

    test('yesterday across a month boundary', () {
      expect(
        parsePublishedAt('23:00:00', DateTime(2026, 12, 1, 8)),
        DateTime(2026, 11, 30, 23),
      );
    });

    test('full ISO-8601 dates are used as they are', () {
      expect(
        parsePublishedAt('2026-12-10T18:20:00+06:00', server),
        DateTime.utc(2026, 12, 10, 12, 20).toLocal(),
      );
    });
  });

  test('DTO decodes the brief shape and maps to domain', () {
    final dto = NoticesResponseDto.fromJson({
      'server_time': '2026-12-11T10:30:00Z',
      'notices': [
        {
          'id': 'n_003',
          'category': 'exams',
          'title_en': 'Exam reminder',
          'title_bn': 'পরীক্ষার অনুস্মারক',
          'body_en': 'Model Test 2 starts tomorrow at 10 AM.',
          'body_bn': 'মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে।',
          'published_at': '16:00:01',
          'is_read': false,
        },
      ],
    });
    final notice = dto.notices.single.toDomain(DateTime.parse(dto.serverTime));
    expect(notice.category, NoticeCategory.exams);
    expect(notice.title('bn'), 'পরীক্ষার অনুস্মারক');
    expect(notice.title('en'), 'Exam reminder');
    expect(notice.isRead, isFalse);
  });

  test('a response without notices decodes to an empty list', () {
    final dto = NoticesResponseDto.fromJson({
      'server_time': '2026-12-11T10:30:00Z',
    });
    expect(dto.notices, isEmpty);
  });

  test('unknown categories fall back to general', () {
    expect(parseCategory('sports'), NoticeCategory.general);
    expect(parseCategory('Classes'), NoticeCategory.classes);
  });
}
