import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/notice_category.dart';
import '../controllers/notice_view_controllers.dart';
import 'category_style.dart';

/// All / Unread plus one chip per category, in one row that scrolls
/// sideways so a chip never wraps onto a second line (long Bangla labels,
/// large text).
class NoticeFilterBar extends StatelessWidget {
  const NoticeFilterBar({
    super.key,
    required this.filter,
    required this.onReadFilter,
    required this.onCategory,
    this.padding = EdgeInsets.zero,
  });

  final NoticeFilter filter;
  final ValueChanged<ReadFilter> onReadFilter;
  final ValueChanged<NoticeCategory> onCategory;

  /// Inside the scroll view, so chips scroll all the way to the screen edge.
  final EdgeInsetsGeometry padding;

  /// Order from the wireframe: Exams, then Classes, then General.
  static const chipOrder = [
    NoticeCategory.exams,
    NoticeCategory.classes,
    NoticeCategory.general,
  ];

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget chip({
      required String label,
      required bool selected,
      required VoidCallback onTap,
    }) => ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: selected ? scheme.onPrimary : scheme.onPrimaryContainer,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
    );

    final chips = [
      for (final read in ReadFilter.values)
        chip(
          label: 'filter.${read.name}'.tr(),
          selected: filter.read == read,
          onTap: () => onReadFilter(read),
        ),
      for (final category in chipOrder)
        chip(
          label: category.label,
          selected: filter.category == category,
          onTap: () => onCategory(category),
        ),
    ];

    return Semantics(
      container: true,
      label: 'filter.label'.tr(),
      child: SingleChildScrollView(
        key: const ValueKey('filter-chips'),
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: Row(
          children: [
            for (final (index, chip) in chips.indexed) ...[
              if (index > 0) SizedBox(width: spacing.sm),
              chip,
            ],
          ],
        ),
      ),
    );
  }
}
