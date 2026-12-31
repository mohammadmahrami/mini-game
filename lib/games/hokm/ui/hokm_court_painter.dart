import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../engine/hokm_engine.dart';

/// Paints a razor-sharp geometric playing-card suit glyph centered at [center]
/// with approximate half-height [radius]. Zero font metrics or blurs.
void drawHokmSuitGlyph(
  Canvas canvas,
  HokmSuit suit,
  Offset center,
  double radius,
  Color color,
) {
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  switch (suit) {
    case HokmSuit.hearts:
      final path = Path()
        ..moveTo(center.dx, center.dy + radius * 0.92)
        ..cubicTo(
          center.dx - radius * 1.18,
          center.dy + radius * 0.22,
          center.dx - radius * 1.12,
          center.dy - radius * 0.92,
          center.dx,
          center.dy - radius * 0.34,
        )
        ..cubicTo(
          center.dx + radius * 1.12,
          center.dy - radius * 0.92,
          center.dx + radius * 1.18,
          center.dy + radius * 0.22,
          center.dx,
          center.dy + radius * 0.92,
        )
        ..close();
      canvas.drawPath(path, paint);

    case HokmSuit.diamonds:
      final path = Path()
        ..moveTo(center.dx, center.dy - radius)
        ..lineTo(center.dx + radius * 0.78, center.dy)
        ..lineTo(center.dx, center.dy + radius)
        ..lineTo(center.dx - radius * 0.78, center.dy)
        ..close();
      canvas.drawPath(path, paint);

    case HokmSuit.spades:
      final leaf = Path()
        ..moveTo(center.dx, center.dy - radius * 0.98)
        ..cubicTo(
          center.dx + radius * 0.42,
          center.dy - radius * 0.45,
          center.dx + radius * 1.08,
          center.dy - radius * 0.08,
          center.dx + radius * 0.90,
          center.dy + radius * 0.42,
        )
        ..cubicTo(
          center.dx + radius * 0.74,
          center.dy + radius * 0.76,
          center.dx + radius * 0.22,
          center.dy + radius * 0.68,
          center.dx + radius * 0.08,
          center.dy + radius * 0.36,
        )
        ..lineTo(center.dx, center.dy + radius * 0.22)
        ..lineTo(center.dx - radius * 0.08, center.dy + radius * 0.36)
        ..cubicTo(
          center.dx - radius * 0.22,
          center.dy + radius * 0.68,
          center.dx - radius * 0.74,
          center.dy + radius * 0.76,
          center.dx - radius * 0.90,
          center.dy + radius * 0.42,
        )
        ..cubicTo(
          center.dx - radius * 1.08,
          center.dy - radius * 0.08,
          center.dx - radius * 0.42,
          center.dy - radius * 0.45,
          center.dx,
          center.dy - radius * 0.98,
        )
        ..close();
      canvas.drawPath(leaf, paint);
      final stem = Path()
        ..moveTo(center.dx - radius * 0.08, center.dy + radius * 0.26)
        ..lineTo(center.dx + radius * 0.08, center.dy + radius * 0.26)
        ..lineTo(center.dx + radius * 0.34, center.dy + radius * 0.94)
        ..lineTo(center.dx - radius * 0.34, center.dy + radius * 0.94)
        ..close();
      canvas.drawPath(stem, paint);

    case HokmSuit.clubs:
      final r = radius * 0.43;
      canvas.drawCircle(Offset(center.dx, center.dy - radius * 0.42), r, paint);
      canvas.drawCircle(
        Offset(center.dx - radius * 0.44, center.dy + radius * 0.08),
        r,
        paint,
      );
      canvas.drawCircle(
        Offset(center.dx + radius * 0.44, center.dy + radius * 0.08),
        r,
        paint,
      );
      canvas.drawCircle(Offset(center.dx, center.dy - radius * 0.02), r * 0.55, paint);
      final stem = Path()
        ..moveTo(center.dx - radius * 0.08, center.dy + radius * 0.14)
        ..lineTo(center.dx + radius * 0.08, center.dy + radius * 0.14)
        ..lineTo(center.dx + radius * 0.33, center.dy + radius * 0.94)
        ..lineTo(center.dx - radius * 0.33, center.dy + radius * 0.94)
        ..close();
      canvas.drawPath(stem, paint);
  }
}

/// Tiny zero-jitter vector suit icon painter for card corners.
class HokmSuitIconPainter extends CustomPainter {
  const HokmSuitIconPainter({
    required this.suit,
    required this.color,
  });

  final HokmSuit suit;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) * 0.48;
    drawHokmSuitGlyph(
      canvas,
      suit,
      Offset(size.width / 2, size.height / 2),
      radius,
      color,
    );
  }

  @override
  bool shouldRepaint(covariant HokmSuitIconPainter oldDelegate) =>
      oldDelegate.suit != suit || oldDelegate.color != color;
}

/// Classic lightweight vector pip painter for Ace (`14`) and number cards (`2..10`).
class HokmPipLayoutPainter extends CustomPainter {
  const HokmPipLayoutPainter({
    required this.suit,
    required this.rank,
    required this.suitColor,
    required this.isTrump,
  });

  final HokmSuit suit;
  final int rank;
  final Color suitColor;
  final bool isTrump;

  /// Normalized `(x, y, inverted)` pip coordinates inside `[-1, 1]` box.
  static List<(double, double, bool)> _positionsForRank(int rank) {
    const l = -0.58;
    const r = 0.58;
    const t = -0.78;
    const mt = -0.28;
    const mb = 0.28;
    const b = 0.78;

    switch (rank) {
      case 2:
        return const [(0, t, false), (0, b, true)];
      case 3:
        return const [(0, t, false), (0, 0, false), (0, b, true)];
      case 4:
        return const [
          (l, t, false),
          (r, t, false),
          (l, b, true),
          (r, b, true),
        ];
      case 5:
        return const [
          (l, t, false),
          (r, t, false),
          (0, 0, false),
          (l, b, true),
          (r, b, true),
        ];
      case 6:
        return const [
          (l, t, false),
          (r, t, false),
          (l, 0, false),
          (r, 0, false),
          (l, b, true),
          (r, b, true),
        ];
      case 7:
        return const [
          (l, t, false),
          (r, t, false),
          (0, -0.44, false),
          (l, 0, false),
          (r, 0, false),
          (l, b, true),
          (r, b, true),
        ];
      case 8:
        return const [
          (l, t, false),
          (r, t, false),
          (0, -0.44, false),
          (l, 0, false),
          (r, 0, false),
          (0, 0.44, true),
          (l, b, true),
          (r, b, true),
        ];
      case 9:
        return const [
          (l, t, false),
          (r, t, false),
          (l, mt, false),
          (r, mt, false),
          (0, 0, false),
          (l, mb, true),
          (r, mb, true),
          (l, b, true),
          (r, b, true),
        ];
      case 10:
      default:
        return const [
          (l, t, false),
          (r, t, false),
          (0, -0.53, false),
          (l, mt, false),
          (r, mt, false),
          (l, mb, true),
          (r, mb, true),
          (0, 0.53, true),
          (l, b, true),
          (r, b, true),
        ];
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final cx = size.width / 2;
    final cy = size.height / 2;

    if (rank == 14) {
      // Sculpted Ace medallion with subtle geometric ring and corner diamonds.
      final medR = math.min(size.width, size.height) * 0.42;
      final accent = isTrump ? const Color(0xFFD97706) : suitColor;
      canvas.drawCircle(
        Offset(cx, cy),
        medR,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..color = accent.withValues(alpha: 0.24),
      );
      canvas.drawCircle(
        Offset(cx, cy),
        medR * 0.86,
        Paint()
          ..style = PaintingStyle.fill
          ..color = accent.withValues(alpha: 0.06),
      );
      drawHokmSuitGlyph(canvas, suit, Offset(cx, cy), medR * 0.68, suitColor);
      return;
    }

    final halfW = size.width * 0.48;
    final halfH = size.height * 0.46;
    final pipR = math.min(size.width, size.height) *
        (rank >= 9 ? 0.145 : (rank >= 6 ? 0.165 : 0.19));

    for (final (nx, ny, inverted) in _positionsForRank(rank)) {
      final pos = Offset(cx + nx * halfW, cy + ny * halfH);
      if (inverted) {
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(math.pi);
        drawHokmSuitGlyph(canvas, suit, Offset.zero, pipR, suitColor);
        canvas.restore();
      } else {
        drawHokmSuitGlyph(canvas, suit, pos, pipR, suitColor);
      }
    }
  }

  @override
  bool shouldRepaint(covariant HokmPipLayoutPainter oldDelegate) =>
      oldDelegate.suit != suit ||
      oldDelegate.rank != rank ||
      oldDelegate.suitColor != suitColor ||
      oldDelegate.isTrump != isTrump;
}

/// Crisp, lightweight symmetrical vector court illustrations for
/// **King (`K` / 13)**, **Queen (`Q` / 12)**, and **Jack (`J` / 11)**
/// across all 4 suits. Zero blurs or images — locked to 120Hz.
class HokmCourtPainter extends CustomPainter {
  const HokmCourtPainter({
    required this.suit,
    required this.rank,
    required this.suitColor,
    required this.isTrump,
  });

  final HokmSuit suit;
  final int rank;
  final Color suitColor;
  final bool isTrump;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    final cx = w * 0.50;

    final isRed = suit.isRed;
    final primaryRobe =
        isRed ? const Color(0xFFB91C1C) : const Color(0xFF1E3A5F);
    final secondaryRobe =
        isRed ? const Color(0xFF7F1D1D) : const Color(0xFF0F172A);
    final gold = const Color(0xFFD97706);
    final brightGold = const Color(0xFFFBBF24);
    final skin = const Color(0xFFF5D0B5);
    final ink = const Color(0xFF1F2937);
    final jewel = isRed ? const Color(0xFF0284C7) : const Color(0xFFDC2626);
    final frameColor = isTrump
        ? const Color(0xFFD97706)
        : (isRed ? const Color(0xFFDC2626) : const Color(0xFF334155));

    // Inner parchment frame
    final frameRect = Rect.fromLTWH(0.5, 0.5, w - 1, h - 1);
    final frameRRect =
        RRect.fromRectAndRadius(frameRect, const Radius.circular(4));
    canvas.drawRRect(
      frameRRect,
      Paint()
        ..color = isRed
            ? const Color(0xFFFFF7ED)
            : const Color(0xFFF1F5F9),
    );
    canvas.drawRRect(
      frameRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = frameColor.withValues(alpha: 0.58),
    );

    canvas.save();
    canvas.clipRRect(frameRRect.deflate(0.8));

    // Subtle arched backdrop halo behind the figure
    canvas.drawCircle(
      Offset(cx, h * 0.36),
      w * 0.42,
      Paint()..color = frameColor.withValues(alpha: 0.08),
    );

    // Draw royal figure by rank
    if (rank == 13) {
      _paintKing(
        canvas,
        w: w,
        h: h,
        cx: cx,
        primaryRobe: primaryRobe,
        secondaryRobe: secondaryRobe,
        gold: gold,
        brightGold: brightGold,
        skin: skin,
        ink: ink,
        jewel: jewel,
      );
    } else if (rank == 12) {
      _paintQueen(
        canvas,
        w: w,
        h: h,
        cx: cx,
        primaryRobe: primaryRobe,
        secondaryRobe: secondaryRobe,
        gold: gold,
        brightGold: brightGold,
        skin: skin,
        ink: ink,
        jewel: jewel,
      );
    } else {
      _paintJack(
        canvas,
        w: w,
        h: h,
        cx: cx,
        primaryRobe: primaryRobe,
        secondaryRobe: secondaryRobe,
        gold: gold,
        brightGold: brightGold,
        skin: skin,
        ink: ink,
        jewel: jewel,
      );
    }

    // Mini suit crest badge in top-right corner of the illustration window
    drawHokmSuitGlyph(
      canvas,
      suit,
      Offset(w * 0.80, h * 0.16),
      math.min(w, h) * 0.105,
      suitColor,
    );

    canvas.restore();
  }

  void _paintKing(
    Canvas canvas, {
    required double w,
    required double h,
    required double cx,
    required Color primaryRobe,
    required Color secondaryRobe,
    required Color gold,
    required Color brightGold,
    required Color skin,
    required Color ink,
    required Color jewel,
  }) {
    // Scepter rising on the left side
    final sx = w * 0.19;
    canvas.drawLine(
      Offset(sx, h * 0.96),
      Offset(sx, h * 0.25),
      Paint()
        ..color = gold
        ..strokeWidth = w * 0.06
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(Offset(sx, h * 0.22), w * 0.065, Paint()..color = brightGold);
    canvas.drawCircle(Offset(sx, h * 0.22), w * 0.028, Paint()..color = jewel);

    // Royal mantle & shoulders
    final robe = Path()
      ..moveTo(w * 0.08, h)
      ..quadraticBezierTo(w * 0.16, h * 0.56, cx, h * 0.54)
      ..quadraticBezierTo(w * 0.84, h * 0.56, w * 0.92, h)
      ..close();
    canvas.drawPath(robe, Paint()..color = primaryRobe);

    // Darker side cape folds
    final leftFold = Path()
      ..moveTo(w * 0.08, h)
      ..lineTo(w * 0.28, h * 0.62)
      ..lineTo(w * 0.34, h)
      ..close();
    final rightFold = Path()
      ..moveTo(w * 0.92, h)
      ..lineTo(w * 0.72, h * 0.62)
      ..lineTo(w * 0.66, h)
      ..close();
    final foldPaint = Paint()..color = secondaryRobe;
    canvas.drawPath(leftFold, foldPaint);
    canvas.drawPath(rightFold, foldPaint);

    // Ermine white collar trim & golden center sash
    final collar = Path()
      ..moveTo(w * 0.24, h * 0.62)
      ..quadraticBezierTo(cx, h * 0.50, w * 0.76, h * 0.62)
      ..lineTo(w * 0.68, h * 0.70)
      ..quadraticBezierTo(cx, h * 0.61, w * 0.32, h * 0.70)
      ..close();
    canvas.drawPath(collar, Paint()..color = Colors.white);
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, h * 0.82), width: w * 0.11, height: h * 0.36),
      Paint()..color = brightGold,
    );
    canvas.drawCircle(Offset(cx, h * 0.66), w * 0.055, Paint()..color = gold);
    canvas.drawCircle(Offset(cx, h * 0.66), w * 0.025, Paint()..color = jewel);

    // Neck & noble head
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, h * 0.53), width: w * 0.18, height: h * 0.12),
      Paint()..color = skin,
    );
    final faceRect =
        Rect.fromCenter(center: Offset(cx, h * 0.40), width: w * 0.34, height: h * 0.27);
    canvas.drawOval(faceRect, Paint()..color = skin);

    // Stylized hair & beard
    final beard = Path()
      ..moveTo(cx - w * 0.17, h * 0.40)
      ..quadraticBezierTo(cx - w * 0.19, h * 0.56, cx, h * 0.59)
      ..quadraticBezierTo(cx + w * 0.19, h * 0.56, cx + w * 0.17, h * 0.40)
      ..quadraticBezierTo(cx + w * 0.12, h * 0.47, cx, h * 0.46)
      ..quadraticBezierTo(cx - w * 0.12, h * 0.47, cx - w * 0.17, h * 0.40)
      ..close();
    canvas.drawPath(beard, Paint()..color = secondaryRobe);

    // Subtle dignified eyes
    final eyePaint = Paint()..color = ink;
    canvas.drawCircle(Offset(cx - w * 0.065, h * 0.38), w * 0.022, eyePaint);
    canvas.drawCircle(Offset(cx + w * 0.065, h * 0.38), w * 0.022, eyePaint);

    // Golden 3-point crown
    final crown = Path()
      ..moveTo(cx - w * 0.20, h * 0.29)
      ..lineTo(cx - w * 0.22, h * 0.12)
      ..lineTo(cx - w * 0.09, h * 0.21)
      ..lineTo(cx, h * 0.08)
      ..lineTo(cx + w * 0.09, h * 0.21)
      ..lineTo(cx + w * 0.22, h * 0.12)
      ..lineTo(cx + w * 0.20, h * 0.29)
      ..close();
    canvas.drawPath(crown, Paint()..color = brightGold);
    canvas.drawPath(
      crown,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85
        ..color = gold,
    );
    // Crown band & jewels
    canvas.drawRect(
      Rect.fromLTRB(cx - w * 0.20, h * 0.25, cx + w * 0.20, h * 0.305),
      Paint()..color = gold,
    );
    canvas.drawCircle(Offset(cx, h * 0.278), w * 0.028, Paint()..color = jewel);
    canvas.drawCircle(
      Offset(cx - w * 0.11, h * 0.278),
      w * 0.02,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(cx + w * 0.11, h * 0.278),
      w * 0.02,
      Paint()..color = Colors.white,
    );
  }

  void _paintQueen(
    Canvas canvas, {
    required double w,
    required double h,
    required double cx,
    required Color primaryRobe,
    required Color secondaryRobe,
    required Color gold,
    required Color brightGold,
    required Color skin,
    required Color ink,
    required Color jewel,
  }) {
    // Flowing royal veil/hair behind head
    final hair = Path()
      ..moveTo(cx - w * 0.26, h * 0.66)
      ..quadraticBezierTo(cx - w * 0.28, h * 0.24, cx, h * 0.20)
      ..quadraticBezierTo(cx + w * 0.28, h * 0.24, cx + w * 0.26, h * 0.66)
      ..close();
    canvas.drawPath(hair, Paint()..color = secondaryRobe);

    // Regal gown shoulders
    final gown = Path()
      ..moveTo(w * 0.12, h)
      ..quadraticBezierTo(w * 0.20, h * 0.58, cx, h * 0.56)
      ..quadraticBezierTo(w * 0.80, h * 0.58, w * 0.88, h)
      ..close();
    canvas.drawPath(gown, Paint()..color = primaryRobe);

    // Gold V-collar & neckline lace
    final vTrim = Path()
      ..moveTo(cx - w * 0.22, h * 0.62)
      ..lineTo(cx, h * 0.80)
      ..lineTo(cx + w * 0.22, h * 0.62)
      ..lineTo(cx + w * 0.14, h * 0.58)
      ..lineTo(cx, h * 0.70)
      ..lineTo(cx - w * 0.14, h * 0.58)
      ..close();
    canvas.drawPath(vTrim, Paint()..color = brightGold);

    // White pleated collar highlight
    final lace = Path()
      ..moveTo(cx - w * 0.14, h * 0.58)
      ..lineTo(cx, h * 0.67)
      ..lineTo(cx + w * 0.14, h * 0.58)
      ..close();
    canvas.drawPath(lace, Paint()..color = Colors.white);

    // Chest brooch jewel
    canvas.drawCircle(Offset(cx, h * 0.79), w * 0.055, Paint()..color = brightGold);
    canvas.drawCircle(Offset(cx, h * 0.79), w * 0.032, Paint()..color = jewel);

    // Graceful neck & face
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, h * 0.54), width: w * 0.14, height: h * 0.12),
      Paint()..color = skin,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.40), width: w * 0.31, height: h * 0.26),
      Paint()..color = skin,
    );

    // Subtle eyes & blush cheeks
    final eyePaint = Paint()..color = ink;
    canvas.drawCircle(Offset(cx - w * 0.06, h * 0.39), w * 0.021, eyePaint);
    canvas.drawCircle(Offset(cx + w * 0.06, h * 0.39), w * 0.021, eyePaint);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, h * 0.45), width: w * 0.09, height: h * 0.04),
      0.15,
      math.pi - 0.30,
      false,
      Paint()
        ..color = suitColor.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );

    // Curved golden tiara with pearl tips
    final tiara = Path()
      ..moveTo(cx - w * 0.18, h * 0.29)
      ..quadraticBezierTo(cx - w * 0.10, h * 0.16, cx, h * 0.10)
      ..quadraticBezierTo(cx + w * 0.10, h * 0.16, cx + w * 0.18, h * 0.29)
      ..close();
    canvas.drawPath(tiara, Paint()..color = brightGold);
    canvas.drawPath(
      tiara,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = gold,
    );
    canvas.drawCircle(Offset(cx, h * 0.10), w * 0.032, Paint()..color = Colors.white);
    canvas.drawCircle(
      Offset(cx - w * 0.12, h * 0.19),
      w * 0.022,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(cx + w * 0.12, h * 0.19),
      w * 0.022,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(Offset(cx, h * 0.245), w * 0.03, Paint()..color = jewel);

    // Side golden scepter/flower stem
    canvas.drawLine(
      Offset(w * 0.20, h * 0.92),
      Offset(w * 0.20, h * 0.48),
      Paint()
        ..color = gold
        ..strokeWidth = w * 0.045
        ..strokeCap = StrokeCap.round,
    );
    drawHokmSuitGlyph(
      canvas,
      suit,
      Offset(w * 0.20, h * 0.42),
      w * 0.078,
      suitColor,
    );
  }

  void _paintJack(
    Canvas canvas, {
    required double w,
    required double h,
    required double cx,
    required Color primaryRobe,
    required Color secondaryRobe,
    required Color gold,
    required Color brightGold,
    required Color skin,
    required Color ink,
    required Color jewel,
  }) {
    // Diagonal lance/halberd rising behind the Jack
    canvas.drawLine(
      Offset(w * 0.16, h * 0.98),
      Offset(w * 0.28, h * 0.12),
      Paint()
        ..color = gold
        ..strokeWidth = w * 0.05
        ..strokeCap = StrokeCap.round,
    );
    final spearTip = Path()
      ..moveTo(w * 0.29, h * 0.04)
      ..lineTo(w * 0.34, h * 0.16)
      ..lineTo(w * 0.22, h * 0.14)
      ..close();
    canvas.drawPath(spearTip, Paint()..color = const Color(0xFF94A3B8));

    // Tunic & shoulders
    final tunic = Path()
      ..moveTo(w * 0.10, h)
      ..quadraticBezierTo(w * 0.18, h * 0.58, cx, h * 0.55)
      ..quadraticBezierTo(w * 0.82, h * 0.58, w * 0.90, h)
      ..close();
    canvas.drawPath(tunic, Paint()..color = primaryRobe);

    // Diagonal golden sash across chest
    final sash = Path()
      ..moveTo(w * 0.28, h * 0.60)
      ..lineTo(w * 0.40, h * 0.56)
      ..lineTo(w * 0.82, h)
      ..lineTo(w * 0.64, h)
      ..close();
    canvas.drawPath(sash, Paint()..color = brightGold);

    // Crisp white collar band
    final collar = Path()
      ..moveTo(cx - w * 0.18, h * 0.58)
      ..lineTo(cx, h * 0.66)
      ..lineTo(cx + w * 0.18, h * 0.58)
      ..lineTo(cx + w * 0.13, h * 0.52)
      ..lineTo(cx - w * 0.13, h * 0.52)
      ..close();
    canvas.drawPath(collar, Paint()..color = Colors.white);

    // Neck & youthful face
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, h * 0.52), width: w * 0.16, height: h * 0.11),
      Paint()..color = skin,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.40), width: w * 0.31, height: h * 0.26),
      Paint()..color = skin,
    );
    // Clean eyes & brows
    final eyePaint = Paint()..color = ink;
    canvas.drawCircle(Offset(cx - w * 0.06, h * 0.39), w * 0.022, eyePaint);
    canvas.drawCircle(Offset(cx + w * 0.06, h * 0.39), w * 0.022, eyePaint);

    // Jaunty asymmetric feathered noble cap
    final plume = Path()
      ..moveTo(cx - w * 0.12, h * 0.19)
      ..quadraticBezierTo(cx - w * 0.30, h * 0.08, cx - w * 0.06, h * 0.06)
      ..quadraticBezierTo(cx - w * 0.16, h * 0.13, cx - w * 0.04, h * 0.19)
      ..close();
    canvas.drawPath(plume, Paint()..color = Colors.white);

    final cap = Path()
      ..moveTo(cx - w * 0.22, h * 0.29)
      ..quadraticBezierTo(cx - w * 0.20, h * 0.12, cx + w * 0.06, h * 0.14)
      ..quadraticBezierTo(cx + w * 0.26, h * 0.16, cx + w * 0.21, h * 0.29)
      ..close();
    canvas.drawPath(cap, Paint()..color = secondaryRobe);

    // Gold cap band & medallion
    canvas.drawRect(
      Rect.fromLTRB(cx - w * 0.21, h * 0.26, cx + w * 0.21, h * 0.305),
      Paint()..color = brightGold,
    );
    canvas.drawCircle(Offset(cx - w * 0.11, h * 0.25), w * 0.036, Paint()..color = gold);
    canvas.drawCircle(Offset(cx - w * 0.11, h * 0.25), w * 0.018, Paint()..color = jewel);
  }

  @override
  bool shouldRepaint(covariant HokmCourtPainter oldDelegate) =>
      oldDelegate.suit != suit ||
      oldDelegate.rank != rank ||
      oldDelegate.suitColor != suitColor ||
      oldDelegate.isTrump != isTrump;
}
