import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/notice_category.dart';
import '../controllers/notice_view_controllers.dart';
import 'category_style.dart';

/// Two filter groups in one row that scrolls sideways, so a chip never
/// wraps onto a second line (long Bangla labels, large text):
///
/// * **Show** (All / Unread): solid chips, exactly one is always on.
/// * **Category** (Exams / Classes / General): outlined chips with the
///   category's icon, at most one on, tap again to clear.
///
/// A thin divider sits between the groups. Because the two groups look
/// different, "All" and "Exams" both being on reads as two separate choices,
/// not as a bug.
class NoticeFilterBar extends StatelessWidget {
  const NoticeFilterBar({
    super.key,
    required this.filter,
    required this.onReadFilter,
    required this.onCategory,
    this.padding = EdgeInsets.zero,
  }) : placeholderColor = null;

  /// The same row with every label hidden and every chip filled with
  /// [color], for the loading skeleton. Same widgets, so the same size.
  const NoticeFilterBar.placeholder({
    super.key,
    required Color color,
    this.padding = EdgeInsets.zero,
  }) : placeholderColor = color,
       filter = const NoticeFilter(),
       onReadFilter = null,
       onCategory = null;

  final NoticeFilter filter;
  final ValueChanged<ReadFilter>? onReadFilter;
  final ValueChanged<NoticeCategory>? onCategory;
  final Color? placeholderColor;

  /// Inside the scroll view, so chips scroll all the way to the screen edge.
  final EdgeInsetsGeometry padding;

  /// Order from the wireframe: Exams, then Classes, then General.
  static const chipOrder = [
    NoticeCategory.exams,
    NoticeCategory.classes,
    NoticeCategory.general,
  ];

  static const dividerKey = ValueKey('filter-divider');

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final placeholder = placeholderColor;
    final hidden = placeholder != null;

    TextStyle? labelStyle(Color color, bool bold) =>
        theme.textTheme.labelLarge?.copyWith(
          color: hidden ? Colors.transparent : color,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        );

    // Show group: filled. Solid teal when on, a soft tint when off.
    Widget statusChip(ReadFilter read) {
      final selected = !hidden && filter.read == read;
      return ChoiceChip(
        key: ValueKey('filter-read-${read.name}'),
        label: Text('filter.${read.name}'.tr()),
        selected: selected,
        onSelected: hidden ? null : (_) => onReadFilter?.call(read),
        disabledColor: placeholder,
        labelStyle: labelStyle(
          selected ? scheme.onPrimary : scheme.onPrimaryContainer,
          selected,
        ),
      );
    }

    // Category group: outlined, with the category icon. When on, a soft
    // tint and a stronger teal outline, never the solid fill of the
    // Show group.
    Widget categoryChip(NoticeCategory category) {
      final selected = !hidden && filter.category == category;
      final outline = selected
          ? BorderSide(color: scheme.primary, width: 1.5)
          : BorderSide(color: scheme.primary.withValues(alpha: 0.45));
      return FilterChip(
        key: ValueKey('filter-category-${category.name}'),
        avatar: Icon(
          category.icon,
          size: 18,
          color: hidden
              ? Colors.transparent
              : selected
              ? scheme.primary
              : scheme.onSurfaceVariant,
        ),
        label: Text(category.label),
        // Keep the icon close to its label.
        labelPadding: EdgeInsetsDirectional.only(
          start: spacing.xs,
          end: spacing.xs,
        ),
        selected: selected,
        showCheckmark: false,
        onSelected: hidden ? null : (_) => onCategory?.call(category),
        backgroundColor: Colors.transparent,
        selectedColor: scheme.primaryContainer,
        disabledColor: placeholder,
        side: hidden ? BorderSide(color: placeholder) : outline,
        labelStyle: labelStyle(scheme.onSurface, selected),
      );
    }

    Widget group(String label, List<Widget> chips) => Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, chip) in chips.indexed) ...[
            if (index > 0) SizedBox(width: spacing.sm),
            chip,
          ],
        ],
      ),
    );

    return Semantics(
      container: true,
      label: 'filter.label'.tr(),
      child: SingleChildScrollView(
        key: const ValueKey('filter-chips'),
        scrollDirection: Axis.horizontal,
        physics: hidden ? const NeverScrollableScrollPhysics() : null,
        padding: padding,
        child: Row(
          children: [
            group('filter.showGroup'.tr(), [
              for (final read in ReadFilter.values) statusChip(read),
            ]),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing.md),
              child: Container(
                key: dividerKey,
                width: 1,
                height: spacing.xl,
                color: hidden
                    ? placeholder
                    : scheme.onSurfaceVariant.withValues(alpha: 0.4),
              ),
            ),
            group('filter.categoryGroup'.tr(), [
              for (final category in chipOrder) categoryChip(category),
            ]),
          ],
        ),
      ),
    );
  }
}
