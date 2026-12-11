import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'app_tokens.dart';

abstract final class AppTheme {
  static const AppSpacing _spacing = AppSpacing();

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
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [_spacing, noticeColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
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
        labelStyle: TextStyle(color: scheme.onSurface),
        secondaryLabelStyle: TextStyle(color: scheme.onPrimary),
        padding: EdgeInsets.symmetric(horizontal: _spacing.xs),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        actionTextColor: snackAction,
        shape: shape,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(shape: stadium),
      ),
    );
  }
}
