import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';

/// The unread count next to the title. Hidden at zero.
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    final spacing = context.spacing;
    final scheme = Theme.of(context).colorScheme;
    final locale = context.locale.toLanguageTag();
    final number = NumberFormat.decimalPattern(locale).format(count);
    return Semantics(
      label: 'a11y.unreadCount'.tr(namedArgs: {'count': number}),
      liveRegion: true,
      child: ExcludeSemantics(
        child: Container(
          key: const ValueKey('unread-badge'),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.sm,
            vertical: spacing.xxs,
          ),
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(spacing.md),
          ),
          child: Text(
            number,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: scheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
