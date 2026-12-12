import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/features/notices/domain/notice_category.dart';
import 'package:notice_board/features/notices/domain/notice_failure.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_filter_bar.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_skeleton_list.dart';
import 'package:notice_board/features/notices/presentation/widgets/soft_card.dart';

import '../../../helpers/fake_notice_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeNoticeRepository repository;

  setUp(() {
    repository = FakeNoticeRepository([
      testNotice('n1', category: NoticeCategory.exams),
      testNotice(
        'n2',
        category: NoticeCategory.classes,
        age: const Duration(days: 1),
      ),
      testNotice('n3', isRead: true, age: const Duration(days: 4)),
    ]);
  });

  String badge(WidgetTester tester) => tester
      .widget<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('unread-badge')),
          matching: find.byType(Text),
        ),
      )
      .data!;

  Finder card(String id) => find.byKey(ValueKey(id));

  NoticeCard cardWidget(WidgetTester tester, String id) =>
      tester.widget<NoticeCard>(card(id));

  testWidgets('shows skeletons while loading, then the list with a badge', (
    tester,
  ) async {
    repository.fetchGate = Completer();
    await pumpNoticeApp(tester, repository: repository);

    expect(find.byType(NoticeSkeletonList), findsOneWidget);
    expect(find.text('Notices'), findsOneWidget);
    // The header keeps its final shape while loading.
    expect(
      find.byKey(const ValueKey('unread-badge-placeholder')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Mark all read'))
          .onPressed,
      isNull,
    );
    final chipRow = tester.getTopLeft(find.byType(ChoiceChip).first);
    final skeletonCard = tester.getRect(find.byType(SoftCard).first);

    repository.fetchGate!.complete();
    await settle(tester);

    expect(find.byType(NoticeSkeletonList), findsNothing);
    expect(
      tester.getTopLeft(find.byType(ChoiceChip).first),
      chipRow,
      reason: 'no layout jump when data arrives',
    );
    // The first card starts exactly where its placeholder did. Heights
    // match too wherever title and meta are one line each, as on n3 (the
    // test font is wide enough that the first card's meta wraps).
    final firstCard = tester.getRect(find.byType(SoftCard).first);
    expect(firstCard.topLeft, skeletonCard.topLeft);
    expect(firstCard.width, skeletonCard.width);
    expect(tester.getSize(card('n3')).height, skeletonCard.height);
    expect(find.text('Title n1'), findsOneWidget);
    expect(find.text('2 h ago · Exams'), findsOneWidget);
    expect(find.text('Yesterday · Classes'), findsOneWidget);
    expect(find.text('New'), findsNWidgets(2));
    expect(badge(tester), '2');
  });

  testWidgets('tapping opens in place, marks read and counts the badge down '
      'before the save answers', (tester) async {
    await pumpNoticeApp(tester, repository: repository);
    await settle(tester);

    repository.saveGate = Completer();
    await tester.tap(card('n1'));
    await tester.pump();

    expect(find.text('Body of n1'), findsOneWidget);
    expect(cardWidget(tester, 'n1').notice.isRead, isTrue);
    expect(badge(tester), '1');

    repository.saveGate!.complete();
    await settle(tester);
    expect(repository.markReadCalls, ['n1']);
    expect(cardWidget(tester, 'n1').notice.isRead, isTrue);
  });

  testWidgets('a failed save rolls back kindly and Retry saves it', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repository: repository);
    await settle(tester);

    repository.failNextSave = const NoticeServerFailure('boom');
    await tester.tap(card('n1'));
    await settle(tester);

    expect(cardWidget(tester, 'n1').notice.isRead, isFalse);
    expect(cardWidget(tester, 'n2').notice.isRead, isFalse);
    expect(badge(tester), '2');
    expect(
      find.text("Couldn't save that, so it's unread again."),
      findsOneWidget,
    );
    expect(find.textContaining('boom'), findsNothing, reason: 'no raw error');
    // The notice stays open so the student keeps reading.
    expect(find.text('Body of n1'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await settle(tester);

    expect(cardWidget(tester, 'n1').notice.isRead, isTrue);
    expect(badge(tester), '1');
    expect(repository.markReadCalls, ['n1', 'n1']);
  });

  testWidgets('a double tap sends one save and leaves the notice open', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repository: repository);
    await settle(tester);

    repository.saveGate = Completer();
    await tester.tap(card('n1'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(card('n1'));
    await tester.pump();
    repository.saveGate!.complete();
    await settle(tester);

    expect(repository.markReadCalls, ['n1']);
    expect(find.text('Body of n1'), findsOneWidget);
  });

  testWidgets('Mark all read is optimistic and rolls back on failure', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repository: repository);
    await settle(tester);

    repository
      ..saveGate = Completer()
      ..failNextSave = const NoticeOfflineFailure();
    await tester.tap(find.text('Mark all read'));
    await tester.pump();

    expect(find.byKey(const ValueKey('unread-badge')), findsNothing);
    expect(find.text('New'), findsNothing);

    repository.saveGate!.complete();
    await settle(tester);

    expect(badge(tester), '2');
    expect(
      find.text("Couldn't mark them all as read. Nothing was changed."),
      findsOneWidget,
    );
    expect(cardWidget(tester, 'n3').notice.isRead, isTrue);

    await tester.tap(find.text('Retry'));
    await settle(tester);
    expect(find.byKey(const ValueKey('unread-badge')), findsNothing);
    expect(repository.markAllCalls, 2);
  });

  testWidgets('error state offers Retry, which loads the notices', (
    tester,
  ) async {
    repository.failNextFetch = const NoticeOfflineFailure();
    await pumpNoticeApp(tester, repository: repository);
    await settle(tester);

    expect(find.text("We couldn't load your notices"), findsOneWidget);
    expect(
      find.text(
        'You seem to be offline. Connect to the internet, then tap Try again.',
      ),
      findsOneWidget,
    );

    repository.fetchGate = Completer();
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.byType(NoticeSkeletonList), findsOneWidget);
    repository.fetchGate!.complete();
    await settle(tester);

    expect(find.text('Title n1'), findsOneWidget);
  });

  testWidgets('empty list shows "No notices yet"', (tester) async {
    repository.notices = [];
    await pumpNoticeApp(tester, repository: repository);
    await settle(tester);

    expect(find.text('Nothing on the board yet'), findsOneWidget);
    expect(
      find.text(
        'When your teachers post an update, it will show up right here.',
      ),
      findsOne,
    );
  });

  testWidgets('Unread filter hides read notices and shows the caught-up view', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repository: repository);
    await settle(tester);

    await tester.tap(find.text('Unread'));
    await settle(tester);
    expect(card('n3'), findsNothing);
    expect(card('n1'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await settle(tester);
    expect(find.text("You're all caught up!"), findsOneWidget);
  });

  testWidgets('Show and Category are two visibly different chip groups', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repository: repository);
    await settle(tester);

    final all = find.byKey(const ValueKey('filter-read-all'));
    final exams = find.byKey(const ValueKey('filter-category-exams'));
    final divider = find.byKey(NoticeFilterBar.dividerKey);
    await tester.tap(exams);
    await settle(tester);

    // Both groups have one choice on at the same time.
    expect(tester.widget<ChoiceChip>(all).selected, isTrue);
    expect(tester.widget<FilterChip>(exams).selected, isTrue);

    // A divider sits between the groups.
    expect(divider, findsOneWidget);
    final unread = find.byKey(const ValueKey('filter-read-unread'));
    expect(
      tester.getRect(divider).left,
      greaterThan(tester.getRect(unread).right),
    );
    expect(tester.getRect(divider).right, lessThan(tester.getRect(exams).left));

    // Show chips are solid; category chips are outlined with an icon, and
    // even when on they never take the solid fill.
    final scheme = Theme.of(tester.element(all)).colorScheme;
    final status = tester.widget<ChoiceChip>(all);
    final category = tester.widget<FilterChip>(exams);
    expect(status.side, isNull, reason: 'theme: no outline');
    expect(category.side?.style, BorderStyle.solid);
    expect(category.side?.color, scheme.primary);
    expect(category.avatar, isA<Icon>());
    expect(category.selectedColor, isNot(scheme.primary));
    expect(category.selectedColor, scheme.primaryContainer);
  });

  testWidgets('screen readers hear the two groups by name', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpNoticeApp(tester, repository: repository);
    await settle(tester);

    expect(find.bySemanticsLabel('Show'), findsOneWidget);
    expect(find.bySemanticsLabel('Category'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('caught-up view offers a real button back to All', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repository: repository);
    await settle(tester);

    await tester.tap(find.text('Unread'));
    await tester.tap(find.text('Mark all read'));
    await settle(tester);
    expect(find.text("You're all caught up!"), findsOneWidget);
    expect(find.text('Check back after class'), findsNothing);

    final showAll = find.byKey(const ValueKey('caught-up-show-all'));
    expect(
      find.descendant(of: showAll, matching: find.text('Show all notices')),
      findsOneWidget,
    );
    await tester.tap(showAll);
    await settle(tester);

    expect(find.text("You're all caught up!"), findsNothing);
    expect(card('n1'), findsOneWidget);
    expect(card('n3'), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const ValueKey('filter-read-all')))
          .selected,
      isTrue,
    );
  });

  testWidgets('category chips filter the list', (tester) async {
    await pumpNoticeApp(tester, repository: repository);
    await settle(tester);

    final classes = find.widgetWithText(FilterChip, 'Classes');
    await tester.ensureVisible(classes);
    await settle(tester);
    await tester.tap(classes);
    await settle(tester);
    expect(card('n2'), findsOneWidget);
    expect(card('n1'), findsNothing);

    // Tapping again clears the category.
    await tester.tap(classes);
    await settle(tester);
    expect(card('n1'), findsOneWidget);
  });

  testWidgets('filter chips stay on one line and scroll sideways', (
    tester,
  ) async {
    await pumpNoticeApp(
      tester,
      repository: repository,
      locale: const Locale('bn'),
      textScale: 1.6,
    );
    await settle(tester);

    expect(find.byType(ChoiceChip), findsNWidgets(2));
    expect(find.byType(FilterChip), findsNWidgets(3));
    final tops = {
      for (final element in [
        ...find.byType(ChoiceChip).evaluate(),
        ...find.byType(FilterChip).evaluate(),
      ])
        tester.getCenter(find.byWidget(element.widget)).dy,
    };
    expect(tops, hasLength(1), reason: 'no chip wraps to a second row');

    await tester.drag(
      find.byKey(const ValueKey('filter-chips')),
      const Offset(-300, 0),
    );
    await settle(tester);
    final general = find.widgetWithText(FilterChip, 'সাধারণ');
    await tester.ensureVisible(general);
    await settle(tester);
    await tester.tap(general);
    await settle(tester);
    expect(card('n3'), findsOneWidget);
    expect(card('n1'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pull to refresh keeps a pending save', (tester) async {
    await pumpNoticeApp(tester, repository: repository);
    await settle(tester);

    repository.saveGate = Completer();
    await tester.tap(card('n1'));
    await tester.pump();

    await tester.fling(card('n2'), const Offset(0, 400), 1000);
    await settle(tester);
    expect(repository.fetchCalls, 2);
    expect(cardWidget(tester, 'n1').notice.isRead, isTrue);

    repository.saveGate!.complete();
    await settle(tester);
    expect(cardWidget(tester, 'n1').notice.isRead, isTrue);
  });

  testWidgets('Bangla and large text render without overflow', (tester) async {
    await pumpNoticeApp(
      tester,
      repository: repository,
      locale: const Locale('bn'),
      textScale: 2,
    );
    await settle(tester);

    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('শিরোনাম n1'), findsOneWidget);
    expect(find.text('২ ঘণ্টা আগে · পরীক্ষা'), findsOneWidget);
    await tester.tap(card('n1'));
    await settle(tester);
    expect(find.text('বিস্তারিত n1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cards expose state to screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpNoticeApp(tester, repository: repository);
    await settle(tester);

    expect(
      tester.getSemantics(card('n1')),
      isSemantics(
        label: 'Unread notice. Title n1. 2 h ago · Exams',
        isButton: true,
        hasExpandedState: true,
        isExpanded: false,
        hasTapAction: true,
        onTapHint: 'open notice',
      ),
    );
    handle.dispose();
  });
}
