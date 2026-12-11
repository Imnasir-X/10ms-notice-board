import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/core/network/connectivity_checker.dart';
import 'package:notice_board/features/notices/data/local/read_flags_store.dart';
import 'package:notice_board/features/notices/data/notice_data_module.dart';
import 'package:notice_board/features/notices/domain/notice_repository.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_connectivity.dart';
import 'helpers/pump_app.dart';

/// End to end through the real data layer: Dio + mock API interceptor +
/// shared_preferences, with the delays shortened.
void main() {
  late FakeConnectivity connectivity;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    connectivity = FakeConnectivity();
  });

  Future<void> pumpRealApp(WidgetTester tester) => pumpNoticeApp(
    tester,
    overrides: [
      connectivityCheckerProvider.overrideWithValue(connectivity),
      noticeRepositoryProvider.overrideWith(
        (ref) => createMockNoticeRepository(
          ref,
          loadSeed: () async => File(mockNoticesAsset).readAsStringSync(),
          loadDelay: const Duration(milliseconds: 300),
          saveDelay: const Duration(milliseconds: 100),
        ),
      ),
    ],
  );

  Future<void> wait(WidgetTester tester, [int ms = 800]) async {
    for (var i = 0; i < ms ~/ 50; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  String badge(WidgetTester tester) => tester
      .widget<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('unread-badge')),
          matching: find.byType(Text),
        ),
      )
      .data!;

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Settings'));
    await wait(tester, 400);
  }

  Future<void> closeSettings(WidgetTester tester) async {
    await tester.tapAt(const Offset(20, 20));
    await wait(tester, 400);
  }

  testWidgets('loads the 12 mock notices with 6 unread', (tester) async {
    await pumpRealApp(tester);
    await wait(tester);

    expect(badge(tester), '6');
    expect(find.text('Class rescheduled'), findsOneWidget);
  });

  testWidgets('debug switch fails the next save once; Retry recovers', (
    tester,
  ) async {
    await pumpRealApp(tester);
    await wait(tester);

    await openSettings(tester);
    await tester.tap(find.text('Make the next save fail'));
    await wait(tester, 200);
    await closeSettings(tester);

    await tester.tap(find.text('Class rescheduled'));
    await wait(tester, 500);
    expect(
      find.text("Couldn't save that, so it's unread again."),
      findsOneWidget,
    );
    expect(
      tester
          .widget<NoticeCard>(find.byKey(const ValueKey('n_001')))
          .notice
          .isRead,
      isFalse,
    );

    await tester.tap(find.text('Retry'));
    await wait(tester, 500);
    expect(
      tester
          .widget<NoticeCard>(find.byKey(const ValueKey('n_001')))
          .notice
          .isRead,
      isTrue,
    );
  });

  testWidgets('offline shows the error state; Retry works after reconnecting', (
    tester,
  ) async {
    connectivity.online = false;
    await pumpRealApp(tester);
    await wait(tester);

    expect(find.text("We couldn't load your notices"), findsOneWidget);

    connectivity.online = true;
    await tester.tap(find.text('Try again'));
    await wait(tester);
    expect(find.text('Class rescheduled'), findsOneWidget);
  });

  testWidgets('debug switch fails the next load once', (tester) async {
    await pumpRealApp(tester);
    await wait(tester);

    await openSettings(tester);
    await tester.tap(find.text('Make the next load fail'));
    await wait(tester, 200);
    await tester.tap(find.text('Reload now'));
    await wait(tester);
    expect(find.text("We couldn't load your notices"), findsOneWidget);
    expect(
      find.text('Something went wrong on our side. Give it another try.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Try again'));
    await wait(tester);
    expect(find.text('Class rescheduled'), findsOneWidget);
  });

  testWidgets('read state survives an app restart', (tester) async {
    await pumpRealApp(tester);
    await wait(tester);
    await tester.tap(find.text('Class rescheduled'));
    await wait(tester, 500);
    expect(badge(tester), '5');

    // "Restart": a brand-new app and mock server; only the device storage
    // (shared_preferences) is kept.
    await tester.pumpWidget(const SizedBox());
    await pumpRealApp(tester);
    await wait(tester);

    expect(
      tester
          .widget<NoticeCard>(find.byKey(const ValueKey('n_001')))
          .notice
          .isRead,
      isTrue,
    );
    expect(badge(tester), '5');
    final prefs = await SharedPreferences.getInstance();
    expect(ReadFlagsStore(prefs).readIds(), {'n_001'});
  });

  testWidgets('language and theme switches', (tester) async {
    await pumpRealApp(tester);
    await wait(tester);

    await openSettings(tester);
    await tester.tap(find.text('বাংলা'));
    await wait(tester, 400);
    await tester.tap(find.text('ডার্ক'));
    await wait(tester, 400);
    await closeSettings(tester);

    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('ক্লাসের সময় পরিবর্তন'), findsOneWidget);
    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
