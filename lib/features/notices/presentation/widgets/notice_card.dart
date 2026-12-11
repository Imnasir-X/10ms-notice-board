import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/notice.dart';
import '../formatting/relative_time.dart';
import 'category_style.dart';

/// One notice. Tapping it opens it in place to show the full text.
///
/// Unread is shown three ways besides colour: a bold title, a dot on the
/// icon and a "New" label. Read notices fade back unless they are open.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.expanded,
    required this.now,
    required this.onTap,
  });

  final Notice notice;
  final bool expanded;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.noticeColors;
    final theme = Theme.of(context);
    final language = context.locale.languageCode;
    final unread = !notice.isRead;

    final title = notice.title(language);
    final time = formatRelativeTime(
      relativeTimeOf(notice.publishedAt, now),
      context.locale.toLanguageTag(),
    );
    final meta = '$time · ${notice.category.label}';
    final status = unread ? 'a11y.unreadNotice'.tr() : 'a11y.readNotice'.tr();

    return MergeSemantics(
      child: Semantics(
        button: true,
        expanded: expanded,
        label: '$status. $title. $meta',
        onTap: onTap,
        onTapHint: expanded ? 'a11y.closeHint'.tr() : 'a11y.openHint'.tr(),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: unread || expanded ? 1 : colors.readOpacity,
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              excludeFromSemantics: true,
              onTap: onTap,
              child: Padding(
                padding: EdgeInsets.all(spacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _CategoryIcon(notice: notice),
                          SizedBox(width: spacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: unread
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: spacing.xxs),
                                Text(
                                  meta,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (unread) ...[
                            SizedBox(width: spacing.sm),
                            Text(
                              'notices.new'.tr(),
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colors.unreadAccent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                          SizedBox(width: spacing.xs),
                          AnimatedRotation(
                            turns: expanded ? 0.5 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              Icons.expand_more,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      alignment: Alignment.topCenter,
                      child: expanded
                          ? Padding(
                              padding: EdgeInsets.only(top: spacing.md),
                              child: SizedBox(
                                width: double.infinity,
                                child: Text(
                                  notice.body(language),
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({required this.notice});

  final Notice notice;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.noticeColors;
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: spacing.iconBox,
          height: spacing.iconBox,
          decoration: BoxDecoration(
            color: colors.iconBackground,
            borderRadius: BorderRadius.circular(spacing.sm),
          ),
          child: Icon(notice.category.icon, color: scheme.primary),
        ),
        if (!notice.isRead)
          Positioned(
            top: -spacing.xxs,
            right: -spacing.xxs,
            child: Container(
              width: spacing.dot + spacing.xs,
              height: spacing.dot + spacing.xs,
              decoration: BoxDecoration(
                color: colors.unreadAccent,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.surface, width: spacing.xxs),
              ),
            ),
          ),
      ],
    );
  }
}
