import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';

/// Five placeholder rows shown while notices load (5 s in the mock).
class NoticeSkeletonList extends StatefulWidget {
  const NoticeSkeletonList({super.key});

  static const rows = 5;

  @override
  State<NoticeSkeletonList> createState() => _NoticeSkeletonListState();
}

class _NoticeSkeletonListState extends State<NoticeSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect "remove animations" in system accessibility settings.
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 1;
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // rebuild the label on language change
    final spacing = context.spacing;
    final color = context.noticeColors.skeleton;
    Widget bar(double widthFactor) => FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: spacing.md,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(spacing.xs),
        ),
      ),
    );

    return Semantics(
      label: 'a11y.loading'.tr(),
      liveRegion: true,
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: _pulse,
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.all(spacing.lg),
            itemCount: NoticeSkeletonList.rows,
            separatorBuilder: (_, _) => SizedBox(height: spacing.lg),
            itemBuilder: (context, _) => Row(
              children: [
                Container(
                  width: spacing.iconBox + spacing.sm,
                  height: spacing.iconBox + spacing.sm,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(spacing.md),
                  ),
                ),
                SizedBox(width: spacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      bar(1),
                      SizedBox(height: spacing.sm),
                      bar(0.55),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
