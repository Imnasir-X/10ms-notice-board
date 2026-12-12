import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/time/clock_provider.dart';
import '../domain/notice.dart';
import '../domain/notice_failure.dart';
import 'controllers/notice_view_controllers.dart';
import 'controllers/notices_controller.dart';
import 'widgets/message_view.dart';
import 'widgets/notice_card.dart';
import 'widgets/notice_filter_bar.dart';
import 'widgets/notice_illustration.dart';
import 'widgets/notice_skeleton_list.dart';
import 'widgets/settings_sheet.dart';
import 'widgets/unread_badge.dart';

/// The single screen: notices, filters, and every loading/empty/error state.
class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  static const routeName = 'notices';

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  final _refreshKey = GlobalKey<RefreshIndicatorState>();

  NoticesController get _controller =>
      ref.read(noticesControllerProvider.notifier);

  @override
  Widget build(BuildContext context) {
    // `.tr()` alone does not subscribe to language changes; reading the
    // locale here rebuilds the screen when the student switches language.
    context.locale;
    final notices = ref.watch(noticesControllerProvider);
    final data = notices is AsyncData<NoticesState> ? notices.value : null;
    final hasList = data != null && data.notices.isNotEmpty;
    // While loading, the header keeps its final shape: a placeholder badge
    // and a disabled "Mark all read", so nothing jumps when data arrives.
    final loading = notices is AsyncLoading;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Flexible(
              child: Text(
                'notices.title'.tr(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (hasList) ...[
              SizedBox(width: context.spacing.sm),
              UnreadBadge(count: data.unreadCount),
            ] else if (loading) ...[
              SizedBox(width: context.spacing.sm),
              const UnreadBadge.placeholder(),
            ],
          ],
        ),
        actions: [
          if (hasList)
            _MarkAllReadButton(
              onPressed: data.unreadCount == 0 || data.markingAll
                  ? null
                  : _markAllRead,
            )
          else if (loading)
            const _MarkAllReadButton(onPressed: null),
          IconButton(
            tooltip: 'a11y.settings'.tr(),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => showSettingsSheet(context),
          ),
        ],
      ),
      body: SafeArea(
        child: switch (notices) {
          AsyncLoading() => const NoticeSkeletonList(),
          AsyncError(:final error) => NoticesErrorView(
            offline: error is NoticeOfflineFailure,
            onRetry: _controller.reload,
          ),
          AsyncData(:final value) => RefreshIndicator(
            key: _refreshKey,
            onRefresh: _refresh,
            child: value.notices.isEmpty
                ? MessageView(
                    illustration: IllustrationKind.emptyBoard,
                    title: 'empty.noNotices.title'.tr(),
                    body: 'empty.noNotices.body'.tr(),
                    hint: 'empty.hint'.tr(),
                  )
                : _NoticeList(state: value, onOpen: _open),
          ),
        },
      ),
    );
  }

  void _open(Notice notice) {
    final opened = ref.read(expandedNoticeProvider.notifier).toggle(notice.id);
    if (opened && !notice.isRead) _markRead(notice.id);
  }

  Future<void> _markRead(String id) async {
    final outcome = await _controller.markRead(id);
    if (outcome == SaveOutcome.failed) {
      _showSnack('snack.markReadFailed'.tr(), onRetry: () => _markRead(id));
    }
  }

  Future<void> _markAllRead() async {
    final outcome = await _controller.markAllRead();
    if (outcome == SaveOutcome.failed) {
      _showSnack('snack.markAllFailed'.tr(), onRetry: _markAllRead);
    }
  }

  Future<void> _refresh() async {
    final ok = await _controller.refresh();
    if (!ok) {
      _showSnack(
        'snack.refreshFailed'.tr(),
        onRetry: () => _refreshKey.currentState?.show(),
      );
    }
  }

  void _showSnack(String message, {required VoidCallback onRetry}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(label: 'snack.retry'.tr(), onPressed: onRetry),
        ),
      );
  }
}

/// "Mark all read" as text, or as an icon with the same label when large
/// text would not fit in the app bar.
class _MarkAllReadButton extends StatelessWidget {
  const _MarkAllReadButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final label = 'notices.markAllRead'.tr();
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 13;
    if (largeText) {
      return IconButton(
        onPressed: onPressed,
        tooltip: label,
        icon: const Icon(Icons.done_all),
      );
    }
    return TextButton(onPressed: onPressed, child: Text(label));
  }
}

class _NoticeList extends ConsumerWidget {
  const _NoticeList({required this.state, required this.onOpen});

  final NoticesState state;
  final ValueChanged<Notice> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final filter = ref.watch(noticeFilterControllerProvider);
    final expandedId = ref.watch(expandedNoticeProvider);
    final now = ref.watch(clockProvider)();
    final visible = applyNoticeFilter(
      state.notices,
      filter,
      keepVisibleId: expandedId,
    );
    final filterController = ref.read(noticeFilterControllerProvider.notifier);

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(top: spacing.xs, bottom: spacing.md),
          sliver: SliverToBoxAdapter(
            child: NoticeFilterBar(
              filter: filter,
              onReadFilter: filterController.setRead,
              onCategory: filterController.toggleCategory,
              padding: EdgeInsets.symmetric(horizontal: spacing.lg),
            ),
          ),
        ),
        if (visible.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: filter.read == ReadFilter.unread
                ? MessageView(
                    illustration: IllustrationKind.caughtUp,
                    title: 'empty.caughtUp.title'.tr(),
                    body: 'empty.caughtUp.body'.tr(),
                    scrollable: false,
                    // A real action, so the teal text is a button.
                    action: TextButton.icon(
                      key: const ValueKey('caught-up-show-all'),
                      onPressed: () => filterController.setRead(ReadFilter.all),
                      icon: const Icon(Icons.list_alt),
                      label: Text('empty.caughtUp.showAll'.tr()),
                    ),
                  )
                : MessageView(
                    icon: Icons.inbox_outlined,
                    title: 'empty.category.title'.tr(),
                    body: 'empty.category.body'.tr(),
                    scrollable: false,
                  ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              spacing.lg,
              0,
              spacing.lg,
              spacing.listEnd,
            ),
            sliver: SliverList.separated(
              itemCount: visible.length,
              separatorBuilder: (_, _) => SizedBox(height: spacing.md),
              itemBuilder: (context, index) {
                final notice = visible[index];
                return NoticeCard(
                  key: ValueKey(notice.id),
                  notice: notice,
                  expanded: notice.id == expandedId,
                  now: now,
                  onTap: () => onOpen(notice),
                );
              },
            ),
          ),
      ],
    );
  }
}
