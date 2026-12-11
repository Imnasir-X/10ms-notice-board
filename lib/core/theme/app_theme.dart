import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'app_tokens.dart';

abstract final class AppTheme {
  static const AppSpacing _spacing = AppSpacing();

  /// Bundled font for both scripts (Hind Siliguri, weights 400/500/700).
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
          error: AppPalette.coral,
          inverseSurface: AppPalette.ink,
          onInverseSurface: AppPalette.mist,
        );
    return _build(
      scheme,
      NoticeColors(
        unreadAccent: AppPalette.teal,
        iconBackground: AppPalette.mist,
        cardBorder: AppPalette.ink.withValues(alpha: 0.12),
        skeleton: AppPalette.ink.withValues(alpha: 0.08),
        errorTint: AppPalette.coral.withValues(alpha: 0.14),
        readOpacity: 0.55,
      ),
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
          primaryContainer: AppPalette.teal.withValues(alpha: 0.25),
          onPrimaryContainer: AppPalette.mist,
          surface: AppPalette.ink,
          onSurface: AppPalette.mist,
          error: AppPalette.coral,
          inverseSurface: AppPalette.mist,
          onInverseSurface: AppPalette.ink,
        );
    return _build(
      scheme,
      NoticeColors(
        unreadAccent: primary,
        iconBackground: AppPalette.teal.withValues(alpha: 0.22),
        cardBorder: AppPalette.mist.withValues(alpha: 0.14),
        skeleton: AppPalette.mist.withValues(alpha: 0.10),
        errorTint: AppPalette.coral.withValues(alpha: 0.22),
        readOpacity: 0.5,
      ),
      snackAction: AppPalette.teal,
    );
  }

  static ThemeData _build(
    ColorScheme scheme,
    NoticeColors noticeColors, {
    required Color snackAction,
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
      scaffoldBackgroundColor: scheme.surface,
      extensions: [_spacing, noticeColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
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
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: shape.copyWith(side: BorderSide(color: noticeColors.cardBorder)),
      ),
      chipTheme: ChipThemeData(
        shape: stadium.copyWith(
          side: BorderSide(color: scheme.onSurface.withValues(alpha: 0.35)),
        ),
        showCheckmark: false,
        selectedColor: scheme.primary,
        backgroundColor: scheme.surface,
        labelStyle: textTheme.labelLarge?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onPrimary,
        ),
        padding: EdgeInsets.symmetric(horizontal: _spacing.xs),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: snackAction,
        shape: shape,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(shape: stadium),
      ),
    );
  }

  /// Slightly larger titles, and bold headings so Bangla reads clearly.
  /// Only the bundled weights (400/500/700) are used.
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
    labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w500),
  );
}
