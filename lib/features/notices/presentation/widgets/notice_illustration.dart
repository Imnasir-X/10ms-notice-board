import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';

enum IllustrationKind {
  /// An empty pin board: no notices at all.
  emptyBoard,

  /// A stack of notices with a big tick: every notice is read.
  caughtUp,
}

/// Small hand-drawn illustrations for the friendly empty states. Drawn with
/// a [CustomPainter] from theme colours only, so they follow light/dark mode
/// and need no image assets or packages.
class NoticeIllustration extends StatelessWidget {
  const NoticeIllustration({super.key, required this.kind});

  final IllustrationKind kind;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.noticeColors;
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(spacing.iconBox * 4, spacing.iconBox * 3),
        painter: _IllustrationPainter(
          kind: kind,
          palette: _IllustrationPalette(
            blob: colors.iconBackground,
            paper: colors.cardSurface,
            line: colors.skeleton,
            accent: scheme.primary,
            onAccent: scheme.onPrimary,
            ink: scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

@immutable
class _IllustrationPalette {
  const _IllustrationPalette({
    required this.blob,
    required this.paper,
    required this.line,
    required this.accent,
    required this.onAccent,
    required this.ink,
  });

  final Color blob;
  final Color paper;
  final Color line;
  final Color accent;
  final Color onAccent;
  final Color ink;

  @override
  bool operator ==(Object other) =>
      other is _IllustrationPalette &&
      other.blob == blob &&
      other.paper == paper &&
      other.line == line &&
      other.accent == accent &&
      other.onAccent == onAccent &&
      other.ink == ink;

  @override
  int get hashCode => Object.hash(blob, paper, line, accent, onAccent, ink);
}

class _IllustrationPainter extends CustomPainter {
  _IllustrationPainter({required this.kind, required this.palette});

  final IllustrationKind kind;
  final _IllustrationPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    // Everything is laid out on a 160 x 120 grid and scaled to [size].
    canvas.save();
    canvas.scale(size.width / 160, size.height / 120);

    // Soft round blob behind the drawing.
    canvas.drawOval(
      const Rect.fromLTWH(22, 8, 116, 108),
      Paint()..color = palette.blob,
    );

    switch (kind) {
      case IllustrationKind.emptyBoard:
        _emptyBoard(canvas);
      case IllustrationKind.caughtUp:
        _caughtUp(canvas);
    }

    // Little sparkles and dots around the edges.
    _sparkle(canvas, const Offset(24, 26), 7, palette.accent);
    _sparkle(
      canvas,
      const Offset(140, 86),
      5,
      palette.ink.withValues(alpha: 0.35),
    );
    final dot = Paint()..color = palette.accent.withValues(alpha: 0.45);
    canvas.drawCircle(const Offset(138, 24), 3.5, dot);
    canvas.drawCircle(const Offset(18, 92), 2.5, dot);

    canvas.restore();
  }

  void _emptyBoard(Canvas canvas) {
    canvas.save();
    canvas.translate(80, 64);
    canvas.rotate(-4 * math.pi / 180);

    final board = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-42, -34, 84, 68),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      board.shift(const Offset(0, 3)),
      Paint()..color = palette.ink.withValues(alpha: 0.08),
    );
    canvas.drawRRect(board, Paint()..color = palette.paper);

    // Faint empty lines where notices would be.
    final line = Paint()
      ..color = palette.line
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-26, -10), const Offset(22, -10), line);
    canvas.drawLine(const Offset(-26, 4), const Offset(10, 4), line);
    canvas.drawLine(const Offset(-26, 18), const Offset(16, 18), line);

    // The pin.
    canvas.drawCircle(const Offset(0, -34), 7, Paint()..color = palette.accent);
    canvas.drawCircle(
      const Offset(-2, -36),
      2.2,
      Paint()..color = palette.onAccent.withValues(alpha: 0.7),
    );
    canvas.restore();
  }

  void _caughtUp(Canvas canvas) {
    // Two read notices stacked behind...
    for (final (dx, dy, angle) in [(-10.0, -6.0, -8.0), (8.0, -2.0, 6.0)]) {
      canvas.save();
      canvas.translate(80 + dx, 62 + dy);
      canvas.rotate(angle * math.pi / 180);
      final card = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-34, -26, 68, 52),
        const Radius.circular(9),
      );
      canvas.drawRRect(
        card.shift(const Offset(0, 2)),
        Paint()..color = palette.ink.withValues(alpha: 0.07),
      );
      canvas.drawRRect(card, Paint()..color = palette.paper);
      canvas.restore();
    }

    // ...and a front one with a big tick.
    final front = RRect.fromRectAndRadius(
      const Rect.fromLTWH(44, 40, 72, 54),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      front.shift(const Offset(0, 3)),
      Paint()..color = palette.ink.withValues(alpha: 0.08),
    );
    canvas.drawRRect(front, Paint()..color = palette.paper);
    final line = Paint()
      ..color = palette.line
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(84, 58), const Offset(104, 58), line);
    canvas.drawLine(const Offset(84, 70), const Offset(98, 70), line);

    canvas.drawCircle(
      const Offset(66, 64),
      13,
      Paint()..color = palette.accent,
    );
    final tick = Path()
      ..moveTo(59.5, 64)
      ..lineTo(64.5, 69)
      ..lineTo(73, 59.5);
    canvas.drawPath(
      tick,
      Paint()
        ..color = palette.onAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// A four-pointed star.
  void _sparkle(Canvas canvas, Offset c, double r, Color color) {
    final inner = r * 0.3;
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + inner, c.dy - inner, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + inner, c.dy + inner, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - inner, c.dy + inner, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - inner, c.dy - inner, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_IllustrationPainter old) =>
      old.kind != kind || old.palette != palette;
}
