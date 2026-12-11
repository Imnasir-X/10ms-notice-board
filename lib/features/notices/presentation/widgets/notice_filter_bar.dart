import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/notice_category.dart';
import '../controllers/notice_view_controllers.dart';
import 'category_style.dart';

/// All / Unread plus one chip per category.
class NoticeFilterBar extends StatelessWidget {
  const NoticeFilterBar({
    super.key,
    required this.filter,
    required this.onReadFilter,
    required this.onCategory,
  });

  final NoticeFilter filter;
  final ValueChanged<ReadFilter> onReadFilter;
  final ValueChanged<NoticeCategory> onCategory;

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
        color: selected ? scheme.onPrimary : scheme.onSurface,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
    );

    return Semantics(
      container: true,
      label: 'filter.label'.tr(),
      child: Wrap(
        spacing: spacing.sm,
        runSpacing: spacing.sm,
        children: [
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
        ],
      ),
    );
  }
}
