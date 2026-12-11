import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/domain/notice_failure.dart';
import 'package:notice_board/features/notices/domain/notice_repository.dart';
import 'package:notice_board/features/notices/presentation/controllers/notices_controller.dart';

import '../../../helpers/fake_notice_repository.dart';

void main() {
  late FakeNoticeRepository repository;
  late ProviderContainer container;

  NoticesState current() =>
      container.read(noticesControllerProvider).requireValue;
  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);
  bool isRead(String id) =>
      current().notices.firstWhere((n) => n.id == id).isRead;

  setUp(() async {
    repository = FakeNoticeRepository([
      testNotice('a'),
      testNotice('b'),
      testNotice('c', isRead: true),
    ]);
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
    );
    await container.read(noticesControllerProvider.future);
  });

  test('loads notices and counts unread', () {
    expect(current().notices, hasLength(3));
    expect(current().unreadCount, 2);
  });

  group('markRead', () {
    test(
      'is optimistic: read and badge change before the save answers',
      () async {
        repository.saveGate = Completer();
        final save = controller().markRead('a');

        expect(isRead('a'), isTrue);
        expect(current().unreadCount, 1);
        expect(current().pendingIds, {'a'});

        repository.saveGate!.complete();
        expect(await save, SaveOutcome.saved);
        expect(current().pendingIds, isEmpty);
        expect(isRead('a'), isTrue);
      },
    );

    test('rolls back only the failed notice', () async {
      repository.saveGate = Completer();
      final first = controller().markRead('a');
      final second = controller().markRead('b');

      repository.failNextSave = const NoticeServerFailure();
      repository.saveGate!.complete();

      expect(await first, SaveOutcome.failed);
      expect(await second, SaveOutcome.saved);
      expect(isRead('a'), isFalse, reason: 'failed save rolls back');
      expect(isRead('b'), isTrue, reason: 'other saves are untouched');
      expect(isRead('c'), isTrue);
      expect(current().unreadCount, 1);
    });

    test('a double tap sends one save', () async {
      repository.saveGate = Completer();
      final first = controller().markRead('a');
      final second = controller().markRead('a');
      repository.saveGate!.complete();

      expect(await first, SaveOutcome.saved);
      expect(await second, SaveOutcome.ignored);
      expect(repository.markReadCalls, ['a']);
    });

    test('retry after a failure saves the notice', () async {
      repository.failNextSave = const NoticeOfflineFailure();
      expect(await controller().markRead('a'), SaveOutcome.failed);
      expect(isRead('a'), isFalse);

      expect(await controller().markRead('a'), SaveOutcome.saved);
      expect(isRead('a'), isTrue);
      expect(repository.markReadCalls, ['a', 'a']);
    });

    test('an already read notice is not saved again', () async {
      expect(await controller().markRead('c'), SaveOutcome.ignored);
      expect(repository.markReadCalls, isEmpty);
    });
  });

  group('markAllRead', () {
    test('is optimistic and clears the badge at once', () async {
      repository.saveGate = Completer();
      final save = controller().markAllRead();

      expect(current().unreadCount, 0);
      expect(current().markingAll, isTrue);

      repository.saveGate!.complete();
      expect(await save, SaveOutcome.saved);
      expect(current().markingAll, isFalse);
      expect(current().pendingIds, isEmpty);
    });

    test('rolls back exactly the notices it changed', () async {
      repository.failNextSave = const NoticeServerFailure();
      expect(await controller().markAllRead(), SaveOutcome.failed);

      expect(isRead('a'), isFalse);
      expect(isRead('b'), isFalse);
      expect(isRead('c'), isTrue, reason: 'was read before; stays read');
      expect(current().markingAll, isFalse);
    });

    test('double tap sends one request', () async {
      repository.saveGate = Completer();
      final first = controller().markAllRead();
      final second = controller().markAllRead();
      repository.saveGate!.complete();

      expect(await first, SaveOutcome.saved);
      expect(await second, SaveOutcome.ignored);
      expect(repository.markAllCalls, 1);
    });

    test('does nothing when everything is read', () async {
      await controller().markAllRead();
      expect(await controller().markAllRead(), SaveOutcome.ignored);
      expect(repository.markAllCalls, 1);
    });
  });

  group('refresh', () {
    test('does not overwrite a pending save', () async {
      repository.saveGate = Completer();
      final save = controller().markRead('a');

      // The server has not saved 'a' yet, so a refresh now says unread.
      expect(await controller().refresh(), isTrue);
      expect(isRead('a'), isTrue, reason: 'pending optimistic value wins');

      repository.saveGate!.complete();
      await save;
      expect(isRead('a'), isTrue);
    });

    test('a failed refresh keeps the list and reports false', () async {
      repository.failNextFetch = const NoticeOfflineFailure();
      expect(await controller().refresh(), isFalse);
      expect(current().notices, hasLength(3));
    });

    test('an older refresh cannot overwrite a newer reload', () async {
      final slowGate = repository.fetchGate = Completer();
      final slow = controller().refresh();

      repository.fetchGate = null;
      repository.notices = [testNotice('newer')];
      await controller().reload();
      expect(current().notices.single.id, 'newer');

      // The slow refresh now answers with different data; it is stale.
      repository.notices = [testNotice('stale')];
      slowGate.complete();
      await slow;
      expect(current().notices.single.id, 'newer');
    });
  });

  group('reload (Retry)', () {
    test('shows the error, then recovers on Retry', () async {
      repository.failNextFetch = const NoticeOfflineFailure();
      await controller().reload();
      expect(
        container.read(noticesControllerProvider),
        isA<AsyncError<NoticesState>>(),
      );
      expect(
        container.read(noticesControllerProvider).error,
        isA<NoticeOfflineFailure>(),
      );

      await controller().reload();
      expect(
        container.read(noticesControllerProvider),
        isA<AsyncData<NoticesState>>(),
      );
      expect(current().notices, hasLength(3));
    });

    test('Riverpod does not retry a failed first load by itself', () async {
      final failing = FakeNoticeRepository([])
        ..failNextFetch = const NoticeServerFailure();
      final c = ProviderContainer.test(
        retry: (_, _) => null,
        overrides: [noticeRepositoryProvider.overrideWithValue(failing)],
      );
      await expectLater(
        c.read(noticesControllerProvider.future),
        throwsA(isA<NoticeServerFailure>()),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(failing.fetchCalls, 1);
    });
  });
}
