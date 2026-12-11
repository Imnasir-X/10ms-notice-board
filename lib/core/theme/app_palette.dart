import 'dart:ui';

/// The four colours suggested by the brief. Widgets never use these
/// directly; they read the [ColorScheme] and [NoticeColors] built from them.
abstract final class AppPalette {
  static const Color teal = Color(0xFF0891B2);
  static const Color mist = Color(0xFFE6F6FA);
  static const Color ink = Color(0xFF0F2530);
  static const Color coral = Color(0xFFE5484D);
}
