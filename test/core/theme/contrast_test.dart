import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/core/theme/app_theme.dart';
import 'package:notice_board/core/theme/app_tokens.dart';

/// WCAG contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    group('$name theme', () {
      final colors = theme.extension<NoticeColors>()!;
      final scheme = theme.colorScheme;
      final card = colors.cardSurface;

      test('read title keeps at least 4.5:1 on its card', () {
        final fg = Color.alphaBlend(colors.readTitle, card);
        expect(contrast(fg, card), greaterThanOrEqualTo(4.5));
      });

      test('unread title and meta text are readable on the card', () {
        expect(contrast(scheme.onSurface, card), greaterThanOrEqualTo(7));
        expect(
          contrast(scheme.onSurfaceVariant, card),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('category icons stand out from their tiles (3:1)', () {
        for (final tone in [
          colors.classesTone,
          colors.examsTone,
          colors.generalTone,
        ]) {
          expect(
            contrast(tone.foreground, tone.background),
            greaterThanOrEqualTo(3),
          );
        }
      });

      test('read title is quieter than unread', () {
        expect(
          contrast(colors.readTitle, card),
          lessThan(contrast(scheme.onSurface, card)),
        );
      });
    });
  }
}
