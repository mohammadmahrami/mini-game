import 'package:chess/chess.dart' as ch;
import 'package:material_ui/material_ui.dart';

import 'chess_style.dart';

/// Paints the sculpted 3D-shaded Military Chess set inspired by classic
/// carved resin soldier pieces (helmeted pawn with rifle, watchtower rook,
/// armored warhorse knight, binocular officer bishop, peaked-cap general queen,
/// and crowned flowing-cape king) on a normalized 100×100 viewBox.
class MilitaryPiecePainter {
  const MilitaryPiecePainter._();

  static void paint({
    required Canvas canvas,
    required ch.PieceType type,
    required bool isWhite,
    required ChessPieceColorSet colorSet,
    required bool showShadow,
  }) {
    final topColor = isWhite ? colorSet.whiteTop : colorSet.blackTop;
    final bottomColor = isWhite ? colorSet.whiteBottom : colorSet.blackBottom;
    final strokeColor = isWhite ? colorSet.whiteStroke : colorSet.blackStroke;
    final hiColor = isWhite ? colorSet.whiteHighlight : colorSet.blackHighlight;
    final detailColor = isWhite ? colorSet.whiteDetail : colorSet.blackDetail;

    // Grounded soft ellipse shadow beneath the pedestal (zero-blur for 120Hz).
    if (showShadow) {
      final baseAlpha = isWhite ? 0.28 : 0.36;
      canvas.drawOval(
        const Rect.fromLTWH(13, 84.5, 74, 12),
        Paint()..color = Colors.black.withValues(alpha: baseAlpha * 0.38),
      );
      canvas.drawOval(
        const Rect.fromLTWH(17, 86, 66, 8.5),
        Paint()..color = Colors.black.withValues(alpha: baseAlpha * 0.85),
      );
    }

    Paint sculptedFill(Rect rect, {bool dark = false}) {
      final c1 = dark
          ? Color.lerp(bottomColor, strokeColor, 0.28)!
          : Color.lerp(topColor, hiColor, isWhite ? 0.32 : 0.22)!;
      final c2 = dark ? bottomColor : topColor;
      final c3 = dark
          ? Color.lerp(bottomColor, strokeColor, 0.42)!
          : Color.lerp(bottomColor, strokeColor, 0.14)!;
      return Paint()
        ..style = PaintingStyle.fill
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [c1, c2, c3],
          stops: const [0.0, 0.42, 1.0],
        ).createShader(rect);
    }

    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..color = strokeColor
      ..strokeWidth = 2.6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final fineLine = Paint()
      ..style = PaintingStyle.stroke
      ..color = detailColor.withValues(alpha: isWhite ? 0.72 : 0.65)
      ..strokeWidth = 1.9
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final rimHighlight = Paint()
      ..style = PaintingStyle.stroke
      ..color = hiColor.withValues(alpha: isWhite ? 0.85 : 0.34)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final recessFill = Paint()
      ..style = PaintingStyle.fill
      ..color = Color.lerp(bottomColor, strokeColor, isWhite ? 0.42 : 0.65)!;

    // 1. Draw the piece sculpture above the pedestal.
    switch (type) {
      case ch.PieceType.PAWN:
        _drawPawn(
          canvas,
          sculptedFill,
          outline,
          fineLine,
          rimHighlight,
          recessFill,
        );
        _drawPedestal(
          canvas,
          25,
          75,
          sculptedFill,
          outline,
          rimHighlight,
        );
        break;
      case ch.PieceType.ROOK:
        _drawRook(
          canvas,
          sculptedFill,
          outline,
          fineLine,
          rimHighlight,
          recessFill,
        );
        _drawPedestal(
          canvas,
          22,
          78,
          sculptedFill,
          outline,
          rimHighlight,
        );
        break;
      case ch.PieceType.KNIGHT:
        _drawKnight(
          canvas,
          sculptedFill,
          outline,
          fineLine,
          rimHighlight,
          recessFill,
          hiColor,
          isWhite,
          strokeColor,
        );
        _drawPedestal(
          canvas,
          22,
          78,
          sculptedFill,
          outline,
          rimHighlight,
        );
        break;
      case ch.PieceType.BISHOP:
        _drawBishop(
          canvas,
          sculptedFill,
          outline,
          fineLine,
          rimHighlight,
          recessFill,
        );
        _drawPedestal(
          canvas,
          23,
          77,
          sculptedFill,
          outline,
          rimHighlight,
        );
        break;
      case ch.PieceType.QUEEN:
        _drawQueen(
          canvas,
          sculptedFill,
          outline,
          fineLine,
          rimHighlight,
          recessFill,
          hiColor,
        );
        _drawPedestal(
          canvas,
          20,
          80,
          sculptedFill,
          outline,
          rimHighlight,
        );
        break;
      case ch.PieceType.KING:
      default:
        _drawKing(
          canvas,
          sculptedFill,
          outline,
          fineLine,
          rimHighlight,
          recessFill,
          hiColor,
        );
        _drawPedestal(
          canvas,
          18,
          82,
          sculptedFill,
          outline,
          rimHighlight,
        );
        break;
    }
  }

  /// Shared stepped lathe-turned circular resin pedestal (`y = 70..90`).
  static void _drawPedestal(
    Canvas canvas,
    double left,
    double right,
    Paint Function(Rect, {bool dark}) fillFn,
    Paint outline,
    Paint rim,
  ) {
    final inset = (right - left) * 0.12;
    // Bottom wide disc
    final baseRect = Rect.fromLTRB(left, 82, right, 90);
    final basePath = Path()
      ..addRRect(RRect.fromRectAndRadius(baseRect, const Radius.circular(4)));
    canvas.drawPath(basePath, fillFn(baseRect));
    canvas.drawPath(basePath, outline);
    canvas.drawLine(
      Offset(left + 5, 83.8),
      Offset(right - 5, 83.8),
      rim,
    );

    // Middle recessed ring
    final midRect = Rect.fromLTRB(left + inset, 75, right - inset, 82.5);
    final midPath = Path()
      ..addRRect(RRect.fromRectAndRadius(midRect, const Radius.circular(3)));
    canvas.drawPath(midPath, fillFn(midRect, dark: true));
    canvas.drawPath(midPath, outline);

    // Upper flared collar
    final topRect = Rect.fromLTRB(left + inset * 0.55, 69.5, right - inset * 0.55, 76);
    final topPath = Path()
      ..addRRect(RRect.fromRectAndRadius(topRect, const Radius.circular(3)));
    canvas.drawPath(topPath, fillFn(topRect));
    canvas.drawPath(topPath, outline);
    canvas.drawLine(
      Offset(topRect.left + 4, 71.2),
      Offset(topRect.right - 4, 71.2),
      rim,
    );
  }

  // ---------------------------------------------------------------------------
  // PAWN: Helmeted infantry soldier holding a diagonal rifle across the chest
  // ---------------------------------------------------------------------------
  static void _drawPawn(
    Canvas canvas,
    Paint Function(Rect, {bool dark}) fillFn,
    Paint outline,
    Paint fine,
    Paint rim,
    Paint recess,
  ) {
    // Diagonal rifle barrel peeking above right shoulder
    final rifle = Path()
      ..moveTo(31, 68)
      ..lineTo(36, 71)
      ..lineTo(72, 23)
      ..lineTo(68, 20)
      ..close();
    canvas.drawPath(rifle, recess);
    canvas.drawPath(rifle, outline);

    // Soldier uniform torso + broad shoulders + waist
    final torso = Path()
      ..moveTo(32, 70)
      ..quadraticBezierTo(30, 56, 33, 44)
      ..quadraticBezierTo(36, 36, 44, 35)
      ..lineTo(56, 35)
      ..quadraticBezierTo(64, 36, 67, 44)
      ..quadraticBezierTo(70, 56, 68, 70)
      ..close();
    final tRect = torso.getBounds();
    canvas.drawPath(torso, fillFn(tRect));
    canvas.drawPath(torso, outline);

    // Belt & uniform center line
    canvas.drawLine(const Offset(33, 59), const Offset(67, 59), fine);
    canvas.drawLine(const Offset(50, 36), const Offset(50, 59), fine);

    // Rifle strap/stock across the chest
    final strap = Path()
      ..moveTo(35, 65)
      ..lineTo(40, 67)
      ..lineTo(63, 39)
      ..lineTo(59, 36)
      ..close();
    canvas.drawPath(strap, recess);
    canvas.drawPath(strap, fine);

    // Sculpted arms gripping the rifle
    final leftArm = Path()
      ..moveTo(36, 46)
      ..quadraticBezierTo(44, 52, 48, 54)
      ..lineTo(45, 58)
      ..quadraticBezierTo(39, 55, 34, 50)
      ..close();
    canvas.drawPath(leftArm, fillFn(leftArm.getBounds()));
    canvas.drawPath(leftArm, outline);

    // Head & neck under helmet
    final face = Rect.fromCenter(center: const Offset(50, 31.5), width: 14, height: 12);
    canvas.drawOval(face, fillFn(face));
    canvas.drawOval(face, outline);

    // Iconic domed steel infantry helmet with flared brim
    final helmet = Path()
      ..moveTo(36, 29)
      ..quadraticBezierTo(38, 13, 50, 13)
      ..quadraticBezierTo(62, 13, 64, 29)
      ..quadraticBezierTo(50, 26, 36, 29)
      ..close();
    final hRect = helmet.getBounds();
    canvas.drawPath(helmet, fillFn(hRect));
    canvas.drawPath(helmet, outline);
    canvas.drawArc(
      const Rect.fromLTWH(40, 15, 20, 14),
      3.5,
      1.7,
      false,
      rim,
    );
  }

  // ---------------------------------------------------------------------------
  // ROOK: Crenellated stone fortress watchtower with narrow slit windows
  // ---------------------------------------------------------------------------
  static void _drawRook(
    Canvas canvas,
    Paint Function(Rect, {bool dark}) fillFn,
    Paint outline,
    Paint fine,
    Paint rim,
    Paint recess,
  ) {
    // Tapered cylindrical tower shaft
    final shaft = Path()
      ..moveTo(29, 70)
      ..lineTo(32, 33)
      ..lineTo(68, 33)
      ..lineTo(71, 70)
      ..close();
    canvas.drawPath(shaft, fillFn(shaft.getBounds()));
    canvas.drawPath(shaft, outline);

    // Vertical masonry fluting lines
    canvas.drawLine(const Offset(41, 35), const Offset(39, 68), fine);
    canvas.drawLine(const Offset(59, 35), const Offset(61, 68), fine);

    // Horizontal stone collar band
    canvas.drawLine(const Offset(31, 44), const Offset(69, 44), fine);
    canvas.drawLine(const Offset(30, 58), const Offset(70, 58), fine);

    // Narrow dark fortress embrasure windows
    for (final x in [48.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 38, 4, 11),
          const Radius.circular(2),
        ),
        recess,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 10, 50, 3.6, 8),
          const Radius.circular(1.8),
        ),
        recess,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x + 10.4, 50, 3.6, 8),
          const Radius.circular(1.8),
        ),
        recess,
      );
    }

    // Flared battlement turret crown with 4 crisp merlons
    final crown = Path()
      ..moveTo(26, 33)
      ..lineTo(26, 16)
      ..lineTo(34, 16)
      ..lineTo(34, 23)
      ..lineTo(41, 23)
      ..lineTo(41, 16)
      ..lineTo(50, 16)
      ..lineTo(50, 23)
      ..lineTo(59, 23)
      ..lineTo(59, 16)
      ..lineTo(66, 16)
      ..lineTo(66, 23)
      ..lineTo(74, 23)
      ..lineTo(74, 33)
      ..close();
    canvas.drawPath(crown, fillFn(crown.getBounds()));
    canvas.drawPath(crown, outline);
    canvas.drawLine(const Offset(28, 30), const Offset(72, 30), rim);
  }

  // ---------------------------------------------------------------------------
  // KNIGHT: Sculpted armored warhorse with flowing ridged mane & bridle
  // ---------------------------------------------------------------------------
  static void _drawKnight(
    Canvas canvas,
    Paint Function(Rect, {bool dark}) fillFn,
    Paint outline,
    Paint fine,
    Paint rim,
    Paint recess,
    Color hiColor,
    bool isWhite,
    Color strokeColor,
  ) {
    final horse = Path()
      ..moveTo(28, 70)
      ..cubicTo(27, 56, 32, 36, 40, 23)
      // Sculpted braided mane ridges along back of neck
      ..lineTo(37, 20)
      ..lineTo(44, 17)
      ..lineTo(42, 13)
      ..lineTo(51, 15)
      ..lineTo(55, 9) // Upright pointed warhorse ear
      ..lineTo(60, 16)
      ..lineTo(64, 12) // Second ear
      ..lineTo(65, 21)
      // Arched forehead, nose bridge & fierce muzzle
      ..cubicTo(72, 27, 77, 37, 77, 45)
      ..quadraticBezierTo(77, 51, 70, 51)
      ..quadraticBezierTo(65, 51, 61, 46)
      ..lineTo(57, 42)
      // Proud curved chest dropping to pedestal
      ..cubicTo(61, 51, 67, 59, 68, 70)
      ..close();
    canvas.drawPath(horse, fillFn(horse.getBounds()));
    canvas.drawPath(horse, outline);

    // Armored mane segment ridges
    for (final y in [26.0, 34.0, 42.0, 50.0, 58.0]) {
      canvas.drawLine(Offset(34 + (y * 0.08), y), Offset(45, y + 3), fine);
    }

    // Bridle cheek strap & noseband
    final bridle = Path()
      ..moveTo(57, 23)
      ..lineTo(68, 43)
      ..moveTo(64, 41)
      ..lineTo(75, 41);
    canvas.drawPath(bridle, fine);

    // Eye & nostril
    canvas.drawCircle(
      const Offset(62, 27.5),
      2.4,
      Paint()..color = isWhite ? strokeColor : hiColor,
    );
    canvas.drawCircle(const Offset(72.5, 45.5), 1.8, recess);

    // Rim gleam along nose bridge
    canvas.drawLine(const Offset(63, 21), const Offset(73, 36), rim);
  }

  // ---------------------------------------------------------------------------
  // BISHOP: Scout officer in peaked garrison cap raising twin binoculars
  // ---------------------------------------------------------------------------
  static void _drawBishop(
    Canvas canvas,
    Paint Function(Rect, {bool dark}) fillFn,
    Paint outline,
    Paint fine,
    Paint rim,
    Paint recess,
  ) {
    // Officer uniform body & broad shoulders
    final torso = Path()
      ..moveTo(29, 70)
      ..quadraticBezierTo(28, 52, 33, 40)
      ..quadraticBezierTo(37, 34, 45, 33)
      ..lineTo(55, 33)
      ..quadraticBezierTo(63, 34, 67, 40)
      ..quadraticBezierTo(72, 52, 71, 70)
      ..close();
    canvas.drawPath(torso, fillFn(torso.getBounds()));
    canvas.drawPath(torso, outline);

    // Waist belt & jacket center crease
    canvas.drawLine(const Offset(31, 60), const Offset(69, 60), fine);
    canvas.drawLine(const Offset(50, 52), const Offset(50, 68), fine);

    // Sculpted face & neck
    final face = Rect.fromCenter(center: const Offset(50, 29), width: 14, height: 13);
    canvas.drawOval(face, fillFn(face));
    canvas.drawOval(face, outline);

    // Peaked garrison officer's cap
    final capTop = Path()
      ..moveTo(39, 23)
      ..lineTo(37, 15)
      ..quadraticBezierTo(50, 11, 63, 15)
      ..lineTo(61, 23)
      ..close();
    canvas.drawPath(capTop, fillFn(capTop.getBounds()));
    canvas.drawPath(capTop, outline);
    // Visor brim
    final visor = Path()
      ..moveTo(40, 22)
      ..quadraticBezierTo(50, 26.5, 60, 22)
      ..lineTo(61, 24.5)
      ..quadraticBezierTo(50, 28, 39, 24.5)
      ..close();
    canvas.drawPath(visor, recess);
    canvas.drawPath(visor, outline);
    canvas.drawLine(const Offset(41, 15.5), const Offset(59, 15.5), rim);

    // Raised arms & iconic twin-barrel binoculars on chest
    canvas.drawLine(const Offset(34, 46), const Offset(43, 44), fine);
    canvas.drawLine(const Offset(66, 46), const Offset(57, 44), fine);

    final binoBridge = Rect.fromLTWH(46, 41.5, 8, 5.5);
    canvas.drawRect(binoBridge, recess);
    for (final cx in [44.0, 56.0]) {
      canvas.drawCircle(Offset(cx, 44.5), 4.6, fillFn(Rect.fromCircle(center: Offset(cx, 44.5), radius: 4.6)));
      canvas.drawCircle(Offset(cx, 44.5), 4.6, outline);
      canvas.drawCircle(Offset(cx, 44.5), 2.3, recess);
    }
  }

  // ---------------------------------------------------------------------------
  // QUEEN: Supreme General in wide peaked officer's cap & decorated greatcoat
  // ---------------------------------------------------------------------------
  static void _drawQueen(
    Canvas canvas,
    Paint Function(Rect, {bool dark}) fillFn,
    Paint outline,
    Paint fine,
    Paint rim,
    Paint recess,
    Color hiColor,
  ) {
    // Broad commanding military greatcoat
    final coat = Path()
      ..moveTo(25, 70)
      ..quadraticBezierTo(24, 52, 28, 37)
      ..quadraticBezierTo(33, 30, 44, 30)
      ..lineTo(56, 30)
      ..quadraticBezierTo(67, 30, 72, 37)
      ..quadraticBezierTo(76, 52, 75, 70)
      ..close();
    canvas.drawPath(coat, fillFn(coat.getBounds()));
    canvas.drawPath(coat, outline);

    // Shoulder epaulettes
    for (final x in [29.0, 61.0]) {
      final ep = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, 31.5, 10, 4.5),
        const Radius.circular(2),
      );
      canvas.drawRRect(ep, recess);
      canvas.drawRRect(ep, fine);
    }

    // Diagonal officer's sash & vertical buttoned placket
    canvas.drawLine(const Offset(36, 34), const Offset(63, 60), fine);
    canvas.drawLine(const Offset(50, 34), const Offset(50, 69), fine);
    for (final y in [42.0, 50.0, 58.0]) {
      canvas.drawCircle(Offset(46.5, y), 1.4, Paint()..color = hiColor.withValues(alpha: 0.85));
      canvas.drawCircle(Offset(53.5, y), 1.4, Paint()..color = hiColor.withValues(alpha: 0.85));
    }
    canvas.drawLine(const Offset(27, 60), const Offset(73, 60), fine);

    // Stern sculpted face & mustache silhouette
    final face = Rect.fromCenter(center: const Offset(50, 26), width: 14, height: 13);
    canvas.drawOval(face, fillFn(face));
    canvas.drawOval(face, outline);
    canvas.drawLine(
      const Offset(45.5, 29),
      const Offset(54.5, 29),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = recess.color
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    // Wide peaked supreme officer cap
    final cap = Path()
      ..moveTo(36, 20)
      ..lineTo(31, 11)
      ..quadraticBezierTo(50, 6, 69, 11)
      ..lineTo(64, 20)
      ..close();
    canvas.drawPath(cap, fillFn(cap.getBounds()));
    canvas.drawPath(cap, outline);
    // Star badge on cap
    canvas.drawCircle(const Offset(50, 14), 2.1, Paint()..color = hiColor);
    // Dark angled visor
    final visor = Path()
      ..moveTo(37, 19.5)
      ..quadraticBezierTo(50, 24, 63, 19.5)
      ..lineTo(64, 22)
      ..quadraticBezierTo(50, 26, 36, 22)
      ..close();
    canvas.drawPath(visor, recess);
    canvas.drawPath(visor, outline);
    canvas.drawLine(const Offset(35, 11.5), const Offset(65, 11.5), rim);
  }

  // ---------------------------------------------------------------------------
  // KING: Tallest crowned sovereign with flowing cape draped over shoulders
  // ---------------------------------------------------------------------------
  static void _drawKing(
    Canvas canvas,
    Paint Function(Rect, {bool dark}) fillFn,
    Paint outline,
    Paint fine,
    Paint rim,
    Paint recess,
    Color hiColor,
  ) {
    // Wide royal flowing cape/cloak draping behind both shoulders
    final cape = Path()
      ..moveTo(19, 70)
      ..cubicTo(18, 52, 23, 35, 34, 29)
      ..lineTo(66, 29)
      ..cubicTo(77, 35, 82, 52, 81, 70)
      ..close();
    canvas.drawPath(cape, fillFn(cape.getBounds(), dark: true));
    canvas.drawPath(cape, outline);

    // Inner royal tunic panel
    final tunic = Path()
      ..moveTo(33, 70)
      ..lineTo(36, 32)
      ..lineTo(64, 32)
      ..lineTo(67, 70)
      ..close();
    canvas.drawPath(tunic, fillFn(tunic.getBounds()));
    canvas.drawPath(tunic, outline);

    // Flowing cape fold highlights
    canvas.drawLine(const Offset(27, 39), const Offset(24, 67), rim);
    canvas.drawLine(const Offset(73, 39), const Offset(76, 67), fine);
    canvas.drawLine(const Offset(34, 59), const Offset(66, 59), fine);
    // Royal belt emblem / clasp
    canvas.drawCircle(const Offset(50, 44), 3.1, recess);
    canvas.drawCircle(const Offset(50, 44), 1.5, Paint()..color = hiColor);

    // Sculpted bearded royal face
    final face = Rect.fromCenter(center: const Offset(50, 26), width: 15, height: 14);
    canvas.drawOval(face, fillFn(face));
    canvas.drawOval(face, outline);
    // Beard contour
    final beard = Path()
      ..moveTo(43, 27)
      ..quadraticBezierTo(50, 39, 57, 27)
      ..quadraticBezierTo(50, 32, 43, 27)
      ..close();
    canvas.drawPath(beard, recess);

    // Tall 3-point royal crown
    final crown = Path()
      ..moveTo(39, 20)
      ..lineTo(36, 8)
      ..lineTo(44, 14)
      ..lineTo(50, 5.5)
      ..lineTo(56, 14)
      ..lineTo(64, 8)
      ..lineTo(61, 20)
      ..close();
    canvas.drawPath(crown, fillFn(crown.getBounds()));
    canvas.drawPath(crown, outline);
    // Crown jewel orbs
    canvas.drawCircle(const Offset(36, 8), 1.9, Paint()..color = hiColor);
    canvas.drawCircle(const Offset(50, 5.5), 2.3, Paint()..color = hiColor);
    canvas.drawCircle(const Offset(64, 8), 1.9, Paint()..color = hiColor);
  }
}
