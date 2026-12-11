import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import 'category_style.dart';
import 'notice_filter_bar.dart';
import 'soft_card.dart';

/// Placeholders shown while notices load (5 s in the mock).
///
/// It is built from the same pieces as the real screen: the chip row uses
/// real chips with hidden labels, and each card uses [SoftCard] with bars as
/// tall as the real title and meta lines. So nothing moves when the data
/// arrives, at any text size.
class NoticeSkeletonList extends StatefulWidget {
  const NoticeSkeletonList({super.key});

  static const rows = 8;

  @override
  State<NoticeSkeletonList> createState() => _NoticeSkeletonListState();
}

class _NoticeSkeletonListState extends State<NoticeSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.55,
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
    final base = context.noticeColors.skeleton;
    final chipLabels = [
      'filter.all'.tr(),
      'filter.unread'.tr(),
      for (final category in NoticeFilterBar.chipOrder) category.label,
    ];

    return Semantics(
      label: 'a11y.loading'.tr(),
      liveRegion: true,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, _) {
            final color = base.withValues(alpha: base.a * _pulse.value);
            return CustomScrollView(
              physics: const NeverScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.only(top: spacing.xs, bottom: spacing.md),
                  sliver: SliverToBoxAdapter(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: spacing.lg),
                      child: Row(
                        children: [
                          for (final (i, label) in chipLabels.indexed) ...[
                            if (i > 0) SizedBox(width: spacing.sm),
                            _SkeletonChip(label: label, color: color),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: spacing.lg),
                  sliver: SliverList.separated(
                    itemCount: NoticeSkeletonList.rows,
                    separatorBuilder: (_, _) => SizedBox(height: spacing.md),
                    itemBuilder: (context, index) => _SkeletonCard(
                      color: color,
                      titleWidth: const [0.75, 0.55, 0.85, 0.6][index % 4],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A real chip with its label hidden, so it has exactly the real size.
class _SkeletonChip extends StatelessWidget {
  const _SkeletonChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label, style: const TextStyle(color: Colors.transparent)),
    selected: false,
    onSelected: null,
    disabledColor: color,
  );
}

/// Same padding, icon tile and line heights as a closed notice card.
class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.color, required this.titleWidth});

  final Color color;
  final double titleWidth;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final text = Theme.of(context).textTheme;
    return SoftCard(
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: spacing.iconBox,
              height: spacing.iconBox,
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
                  _LineBar(
                    style: text.titleMedium,
                    width: titleWidth,
                    color: color,
                  ),
                  SizedBox(height: spacing.xxs),
                  _LineBar(style: text.bodySmall, width: 0.4, color: color),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A rounded bar as tall as one line of [style] (measured with an invisible
/// line of text), drawn at about 60% of the line height.
class _LineBar extends StatelessWidget {
  const _LineBar({
    required this.style,
    required this.width,
    required this.color,
  });

  final TextStyle? style;
  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      SizedBox(
        width: double.infinity,
        child: Text(
          '\u00A0',
          style: style?.copyWith(color: Colors.transparent),
          maxLines: 1,
        ),
      ),
      Positioned.fill(
        child: FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: width,
          heightFactor: 0.6,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(context.spacing.xs),
            ),
          ),
        ),
      ),
    ],
  );
}
