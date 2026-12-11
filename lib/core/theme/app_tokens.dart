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
    this.radius = 16,
    this.iconBox = 40,
    this.dot = 8,
    this.listEnd = 96,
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

  /// Empty space under the last card so a snackbar never covers it.
  final double listEnd;

  @override
  AppSpacing copyWith({double? radius}) =>
      AppSpacing(radius: radius ?? this.radius);

  @override
  AppSpacing lerp(AppSpacing? other, double t) => this;
}

/// Icon tile colours for one notice category.
@immutable
class CategoryTone {
  const CategoryTone({required this.background, required this.foreground});

  final Color background;
  final Color foreground;

  static CategoryTone lerp(CategoryTone a, CategoryTone b, double t) =>
      CategoryTone(
        background: Color.lerp(a.background, b.background, t)!,
        foreground: Color.lerp(a.foreground, b.foreground, t)!,
      );
}

/// Notice-specific colours that do not map cleanly onto [ColorScheme].
@immutable
class NoticeColors extends ThemeExtension<NoticeColors> {
  const NoticeColors({
    required this.unreadAccent,
    required this.iconBackground,
    required this.cardSurface,
    required this.cardShadows,
    required this.readTitle,
    required this.skeleton,
    required this.errorTint,
    required this.classesTone,
    required this.examsTone,
    required this.generalTone,
  });

  /// Colour of the unread dot and the "New" label.
  final Color unreadAccent;

  /// Soft circle behind the icon of the empty and caught-up views.
  final Color iconBackground;

  /// Card fill. In dark mode it is a lighter tone than the page, which is
  /// what separates the cards (there is no shadow to do it).
  final Color cardSurface;

  /// Very light shadow under cards in light mode; empty in dark mode.
  final List<BoxShadow> cardShadows;

  /// Title colour of a read notice. Quieter than unread, but still at least
  /// 4.5:1 against [cardSurface] (checked by a test).
  final Color readTitle;
  final Color skeleton;

  /// Soft background behind the error icon.
  final Color errorTint;

  /// Icon tiles per category. Only tints and shades of the brief's palette,
  /// so categories differ by tone and by icon, never by a new hue.
  final CategoryTone classesTone;
  final CategoryTone examsTone;
  final CategoryTone generalTone;

  @override
  NoticeColors copyWith({Color? cardSurface}) => NoticeColors(
    unreadAccent: unreadAccent,
    iconBackground: iconBackground,
    cardSurface: cardSurface ?? this.cardSurface,
    cardShadows: cardShadows,
    readTitle: readTitle,
    skeleton: skeleton,
    errorTint: errorTint,
    classesTone: classesTone,
    examsTone: examsTone,
    generalTone: generalTone,
  );

  @override
  NoticeColors lerp(NoticeColors? other, double t) {
    if (other == null) return this;
    return NoticeColors(
      unreadAccent: Color.lerp(unreadAccent, other.unreadAccent, t)!,
      iconBackground: Color.lerp(iconBackground, other.iconBackground, t)!,
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      cardShadows: BoxShadow.lerpList(cardShadows, other.cardShadows, t)!,
      readTitle: Color.lerp(readTitle, other.readTitle, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      errorTint: Color.lerp(errorTint, other.errorTint, t)!,
      classesTone: CategoryTone.lerp(classesTone, other.classesTone, t),
      examsTone: CategoryTone.lerp(examsTone, other.examsTone, t),
      generalTone: CategoryTone.lerp(generalTone, other.generalTone, t),
    );
  }
}

extension ThemeTokens on BuildContext {
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  NoticeColors get noticeColors => Theme.of(this).extension<NoticeColors>()!;
}
