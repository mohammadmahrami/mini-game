import 'package:chess/chess.dart' as ch;
import 'package:material_ui/material_ui.dart';

import 'chess_military_painter.dart';
import 'chess_style.dart';

/// Renders a crisp, uniform, vector Chess piece using [CustomPainter] in a
/// normalized 100×100 viewBox so all pieces share identical scale, baseline,
/// stroke weight, and shading across Android and Web (zero emoji/font drift).
class ChessPieceWidget extends StatelessWidget {
  const ChessPieceWidget({
    super.key,
    required this.type,
    required this.color,
    this.style = ChessPieceStyle.classic,
    this.colorSet = ChessPieceColorSet.ivoryEbony,
    this.size,
    this.showShadow = true,
  });

  final ch.PieceType type;
  final ch.Color color;
  final ChessPieceStyle style;
  final ChessPieceColorSet colorSet;
  final double? size;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final painter = CustomPaint(
      painter: ChessPiecePainter(
        type: type,
        isWhite: color == ch.Color.WHITE,
        style: style,
        colorSet: colorSet,
        showShadow: showShadow,
      ),
    );
    if (size != null) {
      return SizedBox(width: size, height: size, child: painter);
    }
    return AspectRatio(aspectRatio: 1, child: painter);
  }
}

/// Vector painter for Classic Staunton, Modern Minimal, and Royal Chess sets.
class ChessPiecePainter extends CustomPainter {
  const ChessPiecePainter({
    required this.type,
    required this.isWhite,
    required this.style,
    required this.colorSet,
    this.showShadow = true,
  });

  final ch.PieceType type;
  final bool isWhite;
  final ChessPieceStyle style;
  final ChessPieceColorSet colorSet;
  final bool showShadow;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    if (side <= 0) return;
    final dx = (size.width - side) / 2;
    final dy = (size.height - side) / 2;

    canvas.save();
    canvas.translate(dx, dy);
    final s = side / 100.0;
    canvas.scale(s, s);

    if (style == ChessPieceStyle.military) {
      MilitaryPiecePainter.paint(
        canvas: canvas,
        type: type,
        isWhite: isWhite,
        colorSet: colorSet,
        showShadow: showShadow,
      );
      canvas.restore();
      return;
    }

    final topColor = isWhite ? colorSet.whiteTop : colorSet.blackTop;
    final bottomColor = isWhite ? colorSet.whiteBottom : colorSet.blackBottom;
    final strokeColor = isWhite ? colorSet.whiteStroke : colorSet.blackStroke;
    final highlightColor =
        isWhite ? colorSet.whiteHighlight : colorSet.blackHighlight;
    final detailColor = isWhite ? colorSet.whiteDetail : colorSet.blackDetail;

    final bodyPath = _buildPiecePath(type, style);

    if (showShadow) {
      // Soft grounded contact ellipse under the base (zero-blur for 120Hz).
      final baseAlpha = isWhite ? 0.24 : 0.30;
      canvas.drawOval(
        const Rect.fromLTWH(17, 82.5, 66, 11),
        Paint()..color = Colors.black.withValues(alpha: baseAlpha * 0.38),
      );
      canvas.drawOval(
        const Rect.fromLTWH(21, 84, 58, 7.5),
        Paint()..color = Colors.black.withValues(alpha: baseAlpha * 0.85),
      );
    }

    // Main shaded fill (diagonal top-left to bottom-right for subtle 3D form).
    final bounds = bodyPath.getBounds();
    final fillRect = bounds.isEmpty ? const Rect.fromLTWH(0, 0, 100, 100) : bounds;
    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(topColor, highlightColor, style == ChessPieceStyle.royal ? 0.35 : 0.16)!,
          topColor,
          bottomColor,
        ],
        stops: const [0.0, 0.38, 1.0],
      ).createShader(fillRect);
    canvas.drawPath(bodyPath, fillPaint);

    // Subtle glossy rim inside the upper-left edge for non-modern styles.
    if (style != ChessPieceStyle.modern) {
      canvas.save();
      canvas.clipPath(bodyPath);
      final sheenPaint = Paint()
        ..style = PaintingStyle.fill
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            highlightColor.withValues(alpha: isWhite ? 0.45 : 0.28),
            Colors.transparent,
          ],
          stops: const [0.0, 0.55],
        ).createShader(fillRect);
      canvas.drawRect(fillRect, sheenPaint);
      canvas.restore();
    }

    // Crisp outer contour.
    final strokeWidth = style == ChessPieceStyle.modern
        ? 2.8
        : (style == ChessPieceStyle.royal ? 3.2 : 3.0);
    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = strokeColor
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(bodyPath, outlinePaint);

    // Inner collars, eyes, mitre slit, and decorative rings.
    final detailStroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = detailColor
      ..strokeWidth = style == ChessPieceStyle.royal ? 2.6 : 2.3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final detailFill = Paint()
      ..style = PaintingStyle.fill
      ..color = detailColor;

    final accentFill = Paint()
      ..style = PaintingStyle.fill
      ..color = isWhite
          ? strokeColor.withValues(alpha: 0.78)
          : highlightColor.withValues(alpha: 0.92);

    _drawDetails(
      canvas: canvas,
      type: type,
      style: style,
      detailStroke: detailStroke,
      detailFill: detailFill,
      accentFill: accentFill,
      outlinePaint: outlinePaint,
    );

    canvas.restore();
  }

  Path _buildPiecePath(ch.PieceType t, ChessPieceStyle st) {
    if (st == ChessPieceStyle.modern) {
      return _buildModernPath(t);
    }
    if (st == ChessPieceStyle.royal) {
      return _buildRoyalPath(t);
    }
    return _buildClassicPath(t);
  }

  // ---------------------------------------------------------------------------
  // CLASSIC STAUNTON SILHOUETTES (100x100 viewBox, baseline y = 88)
  // ---------------------------------------------------------------------------
  Path _buildClassicPath(ch.PieceType t) {
    final p = Path();
    switch (t) {
      case ch.PieceType.PAWN:
        // Head orb + tapered neck/collar + bell body + stepped base.
        p.addOval(Rect.fromCircle(center: const Offset(50, 27), radius: 11.5));
        final body = Path()
          ..moveTo(41, 38)
          ..quadraticBezierTo(37, 41, 41, 45)
          ..lineTo(39, 45)
          ..cubicTo(36, 58, 30, 68, 26, 75)
          ..quadraticBezierTo(22, 79, 22, 85)
          ..quadraticBezierTo(22, 88, 26, 88)
          ..lineTo(74, 88)
          ..quadraticBezierTo(78, 88, 78, 85)
          ..quadraticBezierTo(78, 79, 74, 75)
          ..cubicTo(70, 68, 64, 58, 61, 45)
          ..lineTo(59, 45)
          ..quadraticBezierTo(63, 41, 59, 38)
          ..close();
        return Path.combine(PathOperation.union, p, body);

      case ch.PieceType.ROOK:
        p
          ..moveTo(27, 17)
          ..lineTo(36, 17)
          ..lineTo(36, 25)
          ..lineTo(44, 25)
          ..lineTo(44, 17)
          ..lineTo(56, 17)
          ..lineTo(56, 25)
          ..lineTo(64, 25)
          ..lineTo(64, 17)
          ..lineTo(73, 17)
          ..lineTo(73, 33)
          ..lineTo(66, 39)
          ..lineTo(64, 67)
          ..lineTo(72, 74)
          ..lineTo(72, 80)
          ..lineTo(77, 83)
          ..lineTo(77, 88)
          ..lineTo(23, 88)
          ..lineTo(23, 83)
          ..lineTo(28, 80)
          ..lineTo(28, 74)
          ..lineTo(36, 67)
          ..lineTo(34, 39)
          ..lineTo(27, 33)
          ..close();
        return p;

      case ch.PieceType.KNIGHT:
        p
          ..moveTo(25, 88)
          ..lineTo(77, 88)
          ..lineTo(77, 81)
          ..quadraticBezierTo(73, 76, 68, 73)
          ..cubicTo(74, 56, 74, 32, 61, 20)
          ..lineTo(58, 12)
          ..lineTo(49, 17)
          ..quadraticBezierTo(44, 17, 41, 13)
          ..lineTo(38, 22)
          ..cubicTo(30, 30, 23, 41, 21, 50)
          ..quadraticBezierTo(19, 57, 26, 58)
          ..quadraticBezierTo(31, 58, 35, 53)
          ..lineTo(41, 47)
          ..quadraticBezierTo(42, 54, 35, 62)
          ..cubicTo(28, 69, 24, 75, 23, 81)
          ..close();
        return p;

      case ch.PieceType.BISHOP:
        p.addOval(Rect.fromCircle(center: const Offset(50, 15.5), radius: 5.5));
        final body = Path()
          ..moveTo(50, 20)
          ..cubicTo(35, 31, 31, 46, 37, 58)
          ..lineTo(34, 62)
          ..lineTo(37, 67)
          ..quadraticBezierTo(31, 74, 24, 80)
          ..lineTo(24, 88)
          ..lineTo(76, 88)
          ..lineTo(76, 80)
          ..quadraticBezierTo(69, 74, 63, 67)
          ..lineTo(66, 62)
          ..lineTo(63, 58)
          ..cubicTo(69, 46, 65, 31, 50, 20)
          ..close();
        return Path.combine(PathOperation.union, p, body);

      case ch.PieceType.QUEEN:
        final crown = Path()
          ..moveTo(22, 34)
          ..lineTo(31, 51)
          ..lineTo(35, 24)
          ..lineTo(44, 48)
          ..lineTo(50, 19)
          ..lineTo(56, 48)
          ..lineTo(65, 24)
          ..lineTo(69, 51)
          ..lineTo(78, 34)
          ..lineTo(71, 67)
          ..lineTo(75, 74)
          ..lineTo(78, 82)
          ..lineTo(78, 88)
          ..lineTo(22, 88)
          ..lineTo(22, 82)
          ..lineTo(25, 74)
          ..lineTo(29, 67)
          ..close();
        var merged = crown;
        const orbs = [
          Offset(21, 30),
          Offset(34, 20),
          Offset(50, 15),
          Offset(66, 20),
          Offset(79, 30),
        ];
        for (final orb in orbs) {
          final op = Path()..addOval(Rect.fromCircle(center: orb, radius: 4.3));
          merged = Path.combine(PathOperation.union, merged, op);
        }
        return merged;

      case ch.PieceType.KING:
      default:
        final cross = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(46.5, 9, 7, 19),
              const Radius.circular(1.8),
            ),
          )
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(39.5, 14, 21, 6.5),
              const Radius.circular(1.8),
            ),
          );
        final body = Path()
          ..moveTo(50, 30)
          ..cubicTo(42, 23, 21, 25, 21, 44)
          ..cubicTo(21, 55, 28, 63, 31, 69)
          ..lineTo(25, 76)
          ..lineTo(23, 83)
          ..lineTo(23, 88)
          ..lineTo(77, 88)
          ..lineTo(77, 83)
          ..lineTo(75, 76)
          ..lineTo(69, 69)
          ..cubicTo(72, 63, 79, 55, 79, 44)
          ..cubicTo(79, 25, 58, 23, 50, 30)
          ..close();
        return Path.combine(PathOperation.union, cross, body);
    }
  }

  // ---------------------------------------------------------------------------
  // MODERN MINIMAL / GEOMETRIC SILHOUETTES (100x100 viewBox, baseline y = 88)
  // ---------------------------------------------------------------------------
  Path _buildModernPath(ch.PieceType t) {
    final p = Path();
    switch (t) {
      case ch.PieceType.PAWN:
        final head = Path()
          ..addOval(Rect.fromCircle(center: const Offset(50, 29), radius: 13));
        final body = Path()
          ..moveTo(39, 46)
          ..lineTo(61, 46)
          ..quadraticBezierTo(67, 68, 75, 81)
          ..quadraticBezierTo(76, 88, 69, 88)
          ..lineTo(31, 88)
          ..quadraticBezierTo(24, 88, 25, 81)
          ..quadraticBezierTo(33, 68, 39, 46)
          ..close();
        return Path.combine(PathOperation.union, head, body);

      case ch.PieceType.ROOK:
        p
          ..moveTo(28, 18)
          ..lineTo(39, 18)
          ..lineTo(39, 27)
          ..lineTo(44.5, 27)
          ..lineTo(44.5, 18)
          ..lineTo(55.5, 18)
          ..lineTo(55.5, 27)
          ..lineTo(61, 27)
          ..lineTo(61, 18)
          ..lineTo(72, 18)
          ..lineTo(72, 37)
          ..lineTo(63, 41)
          ..lineTo(66, 74)
          ..lineTo(76, 81)
          ..lineTo(76, 88)
          ..lineTo(24, 88)
          ..lineTo(24, 81)
          ..lineTo(34, 74)
          ..lineTo(37, 41)
          ..lineTo(28, 37)
          ..close();
        return p;

      case ch.PieceType.KNIGHT:
        p
          ..moveTo(26, 88)
          ..lineTo(76, 88)
          ..lineTo(76, 81)
          ..lineTo(69, 73)
          ..lineTo(70, 32)
          ..lineTo(53, 14)
          ..lineTo(46, 20)
          ..lineTo(39, 16)
          ..lineTo(36, 24)
          ..lineTo(21, 47)
          ..lineTo(29, 57)
          ..lineTo(44, 43)
          ..lineTo(41, 61)
          ..lineTo(27, 79)
          ..close();
        return p;

      case ch.PieceType.BISHOP:
        final head = Path()
          ..addOval(Rect.fromCircle(center: const Offset(50, 16), radius: 5));
        final body = Path()
          ..moveTo(50, 21)
          ..lineTo(66, 46)
          ..lineTo(61, 64)
          ..lineTo(75, 81)
          ..lineTo(75, 88)
          ..lineTo(25, 88)
          ..lineTo(25, 81)
          ..lineTo(39, 64)
          ..lineTo(34, 46)
          ..close();
        return Path.combine(PathOperation.union, head, body);

      case ch.PieceType.QUEEN:
        p
          ..moveTo(22, 26)
          ..lineTo(35, 50)
          ..lineTo(50, 16)
          ..lineTo(65, 50)
          ..lineTo(78, 26)
          ..lineTo(69, 68)
          ..lineTo(77, 81)
          ..lineTo(77, 88)
          ..lineTo(23, 88)
          ..lineTo(23, 81)
          ..lineTo(31, 68)
          ..close();
        return p;

      case ch.PieceType.KING:
      default:
        final cross = Path()
          ..addRect(const Rect.fromLTWH(46.5, 9, 7, 20))
          ..addRect(const Rect.fromLTWH(39, 14.5, 22, 6.5));
        final body = Path()
          ..moveTo(27, 32)
          ..lineTo(73, 32)
          ..lineTo(78, 49)
          ..lineTo(66, 68)
          ..lineTo(76, 81)
          ..lineTo(76, 88)
          ..lineTo(24, 88)
          ..lineTo(24, 81)
          ..lineTo(34, 68)
          ..lineTo(22, 49)
          ..close();
        return Path.combine(PathOperation.union, cross, body);
    }
  }

  // ---------------------------------------------------------------------------
  // ROYAL CARVED SILHOUETTES (taller majestic proportions, double pedestals)
  // ---------------------------------------------------------------------------
  Path _buildRoyalPath(ch.PieceType t) {
    final base = _buildClassicPath(t);
    final pedestal = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(18, 82, 64, 7),
          const Radius.circular(3.5),
        ),
      );
    final merged = Path.combine(PathOperation.union, base, pedestal);
    if (t == ch.PieceType.KING) {
      final diamond = Path()
        ..moveTo(50, 5)
        ..lineTo(54.5, 9.5)
        ..lineTo(50, 14)
        ..lineTo(45.5, 9.5)
        ..close();
      return Path.combine(PathOperation.union, merged, diamond);
    }
    return merged;
  }

  // ---------------------------------------------------------------------------
  // INTERNAL DETAILS (collars, eyes, mitre slit, crown bands)
  // ---------------------------------------------------------------------------
  void _drawDetails({
    required Canvas canvas,
    required ch.PieceType type,
    required ChessPieceStyle style,
    required Paint detailStroke,
    required Paint detailFill,
    required Paint accentFill,
    required Paint outlinePaint,
  }) {
    switch (type) {
      case ch.PieceType.PAWN:
        canvas.drawLine(const Offset(39, 44.5), const Offset(61, 44.5), detailStroke);
        canvas.drawLine(const Offset(29, 77), const Offset(71, 77), detailStroke);
        if (style == ChessPieceStyle.royal) {
          canvas.drawLine(const Offset(24, 82.5), const Offset(76, 82.5), detailStroke);
        }
        break;

      case ch.PieceType.ROOK:
        canvas.drawLine(const Offset(31, 35.5), const Offset(69, 35.5), detailStroke);
        canvas.drawLine(const Offset(34, 67), const Offset(66, 67), detailStroke);
        canvas.drawLine(const Offset(28, 79), const Offset(72, 79), detailStroke);
        if (style != ChessPieceStyle.modern) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(46.5, 45, 7, 13),
              const Radius.circular(3.5),
            ),
            detailFill,
          );
        }
        break;

      case ch.PieceType.KNIGHT:
        // Eye
        canvas.drawCircle(const Offset(39, 31.5), 2.7, accentFill);
        // Nostril
        canvas.drawCircle(const Offset(26.5, 50.5), 1.8, detailFill);
        // Curved mane accent
        final mane = Path()
          ..moveTo(57, 24)
          ..cubicTo(66, 36, 67, 54, 61, 70);
        canvas.drawPath(mane, detailStroke);
        canvas.drawLine(const Offset(27, 79), const Offset(73, 79), detailStroke);
        break;

      case ch.PieceType.BISHOP:
        // Iconic mitre diagonal slit
        canvas.drawLine(const Offset(45, 36), const Offset(59, 50), detailStroke);
        canvas.drawLine(const Offset(37, 62), const Offset(63, 62), detailStroke);
        canvas.drawLine(const Offset(29, 79), const Offset(71, 79), detailStroke);
        if (style == ChessPieceStyle.royal) {
          canvas.drawCircle(const Offset(50, 48), 3.2, detailFill);
        }
        break;

      case ch.PieceType.QUEEN:
        canvas.drawLine(const Offset(31, 66), const Offset(69, 66), detailStroke);
        canvas.drawLine(const Offset(27, 75), const Offset(73, 75), detailStroke);
        if (style != ChessPieceStyle.modern) {
          canvas.drawCircle(const Offset(50, 56), 3.0, detailFill);
          canvas.drawCircle(const Offset(39, 58), 2.2, detailFill);
          canvas.drawCircle(const Offset(61, 58), 2.2, detailFill);
        }
        break;

      case ch.PieceType.KING:
      default:
        canvas.drawLine(const Offset(32, 68), const Offset(68, 68), detailStroke);
        canvas.drawLine(const Offset(27, 77), const Offset(73, 77), detailStroke);
        // Center crest seam
        final seam = Path()
          ..moveTo(50, 30)
          ..lineTo(50, 62);
        canvas.drawPath(seam, detailStroke);
        if (style != ChessPieceStyle.modern) {
          final curveL = Path()
            ..moveTo(31, 40)
            ..quadraticBezierTo(40, 32, 50, 42);
          final curveR = Path()
            ..moveTo(69, 40)
            ..quadraticBezierTo(60, 32, 50, 42);
          canvas.drawPath(curveL, detailStroke);
          canvas.drawPath(curveR, detailStroke);
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant ChessPiecePainter oldDelegate) =>
      oldDelegate.type != type ||
      oldDelegate.isWhite != isWhite ||
      oldDelegate.style != style ||
      oldDelegate.colorSet != colorSet ||
      oldDelegate.showShadow != showShadow;
}
