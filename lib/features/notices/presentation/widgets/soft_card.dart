import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';

/// The card look used by notices and their skeletons: rounded, no border,
/// a very light shadow in light mode and a lighter surface in dark mode.
class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.noticeColors;
    final radius = BorderRadius.circular(context.spacing.radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: colors.cardShadows,
      ),
      child: Material(
        color: colors.cardSurface,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? child
            : InkWell(excludeFromSemantics: true, onTap: onTap, child: child),
      ),
    );
  }
}
