import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/core/settings/theme_mode_controller.dart';
import 'package:notice_board/core/theme/app_theme.dart';
import 'package:notice_board/core/theme/app_tokens.dart';

import '../../helpers/fake_notice_repository.dart';
import '../../helpers/pump_app.dart';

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

      test('meta and secondary text keep 4.5:1 on cards and on the page', () {
        expect(
          contrast(scheme.onSurfaceVariant, card),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(scheme.onSurfaceVariant, theme.scaffoldBackgroundColor),
          greaterThanOrEqualTo(4.5),
        );
      });

      testWidgets('meta line on a real card ("2 h ago · General") >= 4.5:1', (
        tester,
      ) async {
        await pumpNoticeApp(
          tester,
          repository: FakeNoticeRepository([
            testNotice('n1'),
            testNotice('n2', isRead: true),
          ]),
          overrides: [
            themeModeControllerProvider.overrideWith(
              () => _FixedTheme(
                name == 'dark' ? ThemeMode.dark : ThemeMode.light,
              ),
            ),
          ],
        );
        await settle(tester);

        final metas = find.text('2 h ago · General');
        expect(metas, findsNWidgets(2), reason: 'one unread, one read card');
        for (final element in metas.evaluate()) {
          final style = (element.widget as Text).style!;
          final shown = Theme.of(element).extension<NoticeColors>()!;
          expect(shown.cardSurface, card);
          expect(
            contrast(Color.alphaBlend(style.color!, card), card),
            greaterThanOrEqualTo(4.5),
          );
        }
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

class _FixedTheme extends ThemeModeController {
  _FixedTheme(this.mode);
  final ThemeMode mode;

  @override
  ThemeMode build() => mode;
}
