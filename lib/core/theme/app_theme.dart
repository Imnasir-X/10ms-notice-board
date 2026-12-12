import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'app_tokens.dart';

abstract final class AppTheme {
  static const AppSpacing _spacing = AppSpacing();

  /// Light page background: cards sit on it as soft white blocks.
  static const Color lightPage = Color(0xFFF6F7F9);

  /// Dark cards: a lighter tone of the ink page, mixed only from the palette.
  static final Color darkCard = Color.lerp(
    AppPalette.ink,
    AppPalette.mist,
    0.08,
  )!;

  /// Bundled font for both scripts (Hind Siliguri, weights 400 and 700).
  /// Medium (500) is left out on purpose: its Bangla digit ১ is drawn as a
  /// broken stroke, so any w500 text falls back to Regular.
  static const fontFamily = 'HindSiliguri';

  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppPalette.teal,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppPalette.teal,
          onPrimary: Colors.white,
          primaryContainer: AppPalette.mist,
          onPrimaryContainer: AppPalette.ink,
          surface: Colors.white,
          onSurface: AppPalette.ink,
          // Meta lines ("Yesterday · General") and secondary text: ~6:1
          // on white cards, well above 4.5:1 (checked by a test).
          onSurfaceVariant: Color.lerp(AppPalette.ink, Colors.white, 0.3),
          error: AppPalette.coral,
          inverseSurface: AppPalette.ink,
          onInverseSurface: AppPalette.mist,
        );
    return _build(
      scheme,
      NoticeColors(
        unreadAccent: AppPalette.teal,
        iconBackground: AppPalette.mist,
        cardSurface: Colors.white,
        cardShadows: [
          BoxShadow(
            color: AppPalette.ink.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
        readTitle: Color.lerp(AppPalette.ink, Colors.white, 0.3)!,
        skeleton: AppPalette.ink.withValues(alpha: 0.14),
        errorTint: AppPalette.coral.withValues(alpha: 0.14),
        // Classes: cyan on mist. Exams: deep teal on a stronger cyan tint.
        // General: navy ink on a cool grey made from ink.
        classesTone: const CategoryTone(
          background: AppPalette.mist,
          foreground: AppPalette.teal,
        ),
        examsTone: CategoryTone(
          background: Color.lerp(Colors.white, AppPalette.teal, 0.2)!,
          foreground: Color.lerp(AppPalette.teal, AppPalette.ink, 0.5)!,
        ),
        generalTone: CategoryTone(
          background: Color.lerp(Colors.white, AppPalette.ink, 0.07)!,
          foreground: AppPalette.ink,
        ),
      ),
      page: lightPage,
      snackAction: Color.lerp(AppPalette.teal, Colors.white, 0.45)!,
    );
  }

  static ThemeData dark() {
    // A lighter teal keeps text contrast on the dark ink surface.
    final primary = Color.lerp(AppPalette.teal, Colors.white, 0.3)!;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppPalette.teal,
          brightness: Brightness.dark,
        ).copyWith(
          primary: primary,
          onPrimary: AppPalette.ink,
          primaryContainer: Color.lerp(AppPalette.ink, AppPalette.teal, 0.3),
          onPrimaryContainer: AppPalette.mist,
          surface: AppPalette.ink,
          onSurface: AppPalette.mist,
          // Meta and secondary text on dark cards: ~7.9:1, so it never
          // looks faint (checked by a test).
          onSurfaceVariant: Color.lerp(AppPalette.mist, darkCard, 0.2),
          error: AppPalette.coral,
          inverseSurface: AppPalette.mist,
          onInverseSurface: AppPalette.ink,
        );
    return _build(
      scheme,
      NoticeColors(
        unreadAccent: primary,
        iconBackground: AppPalette.teal.withValues(alpha: 0.22),
        cardSurface: darkCard,
        cardShadows: const [],
        readTitle: Color.lerp(AppPalette.mist, darkCard, 0.25)!,
        skeleton: AppPalette.mist.withValues(alpha: 0.16),
        errorTint: AppPalette.coral.withValues(alpha: 0.22),
        classesTone: CategoryTone(
          background: Color.lerp(darkCard, AppPalette.teal, 0.25)!,
          foreground: primary,
        ),
        examsTone: CategoryTone(
          background: Color.lerp(darkCard, AppPalette.teal, 0.55)!,
          foreground: AppPalette.mist,
        ),
        generalTone: CategoryTone(
          background: Color.lerp(darkCard, AppPalette.mist, 0.1)!,
          foreground: Color.lerp(AppPalette.mist, darkCard, 0.15)!,
        ),
      ),
      page: AppPalette.ink,
      snackAction: AppPalette.teal,
    );
  }

  static ThemeData _build(
    ColorScheme scheme,
    NoticeColors noticeColors, {
    required Color snackAction,
    required Color page,
  }) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_spacing.radius),
    );
    final stadium = const StadiumBorder();
    // Start from the platform typography so every custom style below keeps
    // the real font family instead of a bare TextStyle.
    final textTheme = _sized(
      ThemeData(colorScheme: scheme, fontFamily: fontFamily).textTheme,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: page,
      extensions: [_spacing, noticeColors],
      appBarTheme: AppBarTheme(
        backgroundColor: page,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: noticeColors.cardSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: shape,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: noticeColors.cardSurface,
        surfaceTintColor: Colors.transparent,
      ),
      // Filled chips: a soft tint when off, solid teal when on, no outline.
      chipTheme: ChipThemeData(
        shape: stadium,
        side: BorderSide.none,
        showCheckmark: false,
        selectedColor: scheme.primary,
        backgroundColor: scheme.primaryContainer,
        labelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onPrimaryContainer,
        ),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onPrimary,
        ),
        padding: EdgeInsets.symmetric(horizontal: _spacing.sm),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: snackAction,
        shape: shape,
        elevation: 2,
        insetPadding: EdgeInsets.fromLTRB(
          _spacing.lg,
          0,
          _spacing.lg,
          _spacing.lg,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(shape: stadium),
      ),
    );
  }

  /// Slightly larger titles, and bold headings so Bangla reads clearly.
  /// Body and meta are a step above Material's defaults (15 and 13) with
  /// more line height, so Bangla digits (১০, ১১:৫৯) stay clear at small
  /// sizes. Only the bundled weights (400 and 700) are used.
  static TextTheme _sized(TextTheme base) => base.copyWith(
    titleLarge: base.titleLarge?.copyWith(
      fontSize: 24,
      fontWeight: FontWeight.w700,
    ),
    titleMedium: base.titleMedium?.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.w700,
    ),
    titleSmall: base.titleSmall?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w700,
    ),
    bodyMedium: base.bodyMedium?.copyWith(fontSize: 15, height: 1.5),
    bodySmall: base.bodySmall?.copyWith(fontSize: 13, height: 1.4),
    labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w400),
    labelMedium: base.labelMedium?.copyWith(fontWeight: FontWeight.w400),
    labelSmall: base.labelSmall?.copyWith(fontWeight: FontWeight.w400),
  );
}
