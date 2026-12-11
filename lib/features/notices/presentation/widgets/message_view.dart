import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';

/// Centered icon + title + text (+ optional button). Used for the empty,
/// all-caught-up and error states.
///
/// By default it scrolls itself, so pull to refresh works and large text
/// never overflows. Inside a sliver list (which already scrolls) pass
/// `scrollable: false`.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.tone = MessageTone.calm,
    this.action,
    this.scrollable = true,
  });

  final IconData icon;
  final String title;
  final String body;
  final MessageTone tone;
  final Widget? action;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final content = _content(context);
    if (!scrollable) {
      return Padding(
        padding: EdgeInsets.all(spacing.xl),
        child: Center(child: content),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(spacing.xl),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - spacing.xl * 2).clamp(
              0,
              double.infinity,
            ),
          ),
          child: Center(child: content),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final spacing = context.spacing;
    final theme = Theme.of(context);
    final colors = context.noticeColors;
    final circle = spacing.iconBox * 2;
    return Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: circle,
            height: circle,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tone == MessageTone.error
                  ? colors.errorTint
                  : colors.iconBackground,
            ),
            child: ExcludeSemantics(
              child: Icon(
                icon,
                size: spacing.iconBox,
                color: tone == MessageTone.error
                    ? theme.colorScheme.onSurfaceVariant
                    : theme.colorScheme.primary,
              ),
            ),
          ),
          SizedBox(height: spacing.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: spacing.xs),
          Text(
            body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (action case final action?) ...[
            SizedBox(height: spacing.lg),
            action,
          ],
        ],
      ),
    );
  }
}

enum MessageTone { calm, error }

/// Error state: friendly copy and Retry. No raw error text.
class NoticesErrorView extends StatelessWidget {
  const NoticesErrorView({
    super.key,
    required this.offline,
    required this.onRetry,
  });

  final bool offline;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => MessageView(
    icon: Icons.warning_amber_rounded,
    tone: MessageTone.error,
    title: 'error.title'.tr(),
    body: offline ? 'error.offlineBody'.tr() : 'error.body'.tr(),
    action: FilledButton(onPressed: onRetry, child: Text('error.retry'.tr())),
  );
}
