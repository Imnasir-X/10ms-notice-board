import 'package:material_ui/material_ui.dart';

/// Spacing and shape tokens, exposed through the theme so that no widget
/// hard-codes a number.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xxs = 2,
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.xxl = 32,
    this.radius = 14,
    this.iconBox = 40,
    this.dot = 8,
  });

  final double xxs;
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double radius;
  final double iconBox;
  final double dot;

  @override
  AppSpacing copyWith({double? radius}) =>
      AppSpacing(radius: radius ?? this.radius);

  @override
  AppSpacing lerp(AppSpacing? other, double t) => this;
}

/// Notice-specific colours that do not map cleanly onto [ColorScheme].
@immutable
class NoticeColors extends ThemeExtension<NoticeColors> {
  const NoticeColors({
    required this.unreadAccent,
    required this.iconBackground,
    required this.cardBorder,
    required this.skeleton,
    required this.errorTint,
    required this.readOpacity,
  });

  /// Colour of the unread dot and the "New" label.
  final Color unreadAccent;

  /// Background behind a notice's category icon.
  final Color iconBackground;
  final Color cardBorder;
  final Color skeleton;

  /// Soft background behind the error icon.
  final Color errorTint;

  /// How much read notices fade back (1 = no fade).
  final double readOpacity;

  @override
  NoticeColors copyWith({double? readOpacity}) => NoticeColors(
    unreadAccent: unreadAccent,
    iconBackground: iconBackground,
    cardBorder: cardBorder,
    skeleton: skeleton,
    errorTint: errorTint,
    readOpacity: readOpacity ?? this.readOpacity,
  );

  @override
  NoticeColors lerp(NoticeColors? other, double t) {
    if (other == null) return this;
    return NoticeColors(
      unreadAccent: Color.lerp(unreadAccent, other.unreadAccent, t)!,
      iconBackground: Color.lerp(iconBackground, other.iconBackground, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      errorTint: Color.lerp(errorTint, other.errorTint, t)!,
      readOpacity: readOpacity + (other.readOpacity - readOpacity) * t,
    );
  }
}

extension ThemeTokens on BuildContext {
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  NoticeColors get noticeColors => Theme.of(this).extension<NoticeColors>()!;
}
