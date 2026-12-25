import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/board_theme.dart';

/// Paints a seamless, softly rounded Persian Khatamkari (خاتم‌کاری) geometric
/// mosaic inlay with dedicated corner medallions and soft wooden bevel highlights.
class KhatamFramePainter extends CustomPainter {
  const KhatamFramePainter({
    this.palette = BoardThemes.classicWood,
    this.borderRadius = 20,
    this.stripInset = 3.2,
    this.stripWidth = 6.0,
  });

  final BoardPalette palette;
  final double borderRadius;
  final double stripInset;
  final double stripWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final outerRect = Offset.zero & size;

    // 1. Subtle soft outer bevel rim (top-left warm light, bottom-right soft dark)
    final outerBevel = RRect.fromRectAndRadius(
      outerRect.deflate(0.8),
      Radius.circular(math.max(2, borderRadius - 0.8)),
    );
    canvas.drawRRect(
      outerBevel,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.goldBright.withValues(alpha: 0.45),
            palette.goldAccent.withValues(alpha: 0.18),
            palette.woodDarkest.withValues(alpha: 0.75),
          ],
        ).createShader(outerRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // 2. Dark recessed inlay channel background so mosaic tiles pop cleanly
    final outerChannelRRect = RRect.fromRectAndRadius(
      outerRect.deflate(stripInset),
      Radius.circular(math.max(4, borderRadius - stripInset)),
    );
    final innerChannelRRect = RRect.fromRectAndRadius(
      outerRect.deflate(stripInset + stripWidth),
      Radius.circular(math.max(3, borderRadius - stripInset - stripWidth)),
    );

    final channelPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(outerChannelRRect)
      ..addRRect(innerChannelRRect);

    canvas.drawPath(
      channelPath,
      Paint()..color = palette.woodDarkest.withValues(alpha: 0.92),
    );

    // 3. Crisp double brass fillets bordering the Khatamkari inlay channel
    final brassPaint = Paint()
      ..color = palette.goldBright.withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05;
    canvas.drawRRect(outerChannelRRect, brassPaint);
    canvas.drawRRect(innerChannelRRect, brassPaint);

    // 4. Repeating Khatamkari mosaic tiles clipped cleanly to the rounded channel
    canvas.save();
    canvas.clipPath(channelPath);

    final goldFill = Paint()..color = palette.goldBright;
    final ivoryFill = Paint()..color = palette.khatamIvory;
    final accent1Fill = Paint()..color = palette.khatamAccent1;
    final accent2Fill = Paint()..color = palette.khatamAccent2;

    const step = 10.0;
    final cornerMargin = stripInset + borderRadius * 0.78;
    final startX = cornerMargin;
    final endX = size.width - cornerMargin;
    final topY = stripInset + stripWidth / 2;
    final bottomY = size.height - stripInset - stripWidth / 2;

    int idx = 0;
    for (double x = startX; x <= endX; x += step) {
      final paint =
          _tilePaint(idx, goldFill, ivoryFill, accent1Fill, accent2Fill);
      _drawKhatamTile(
        canvas,
        Offset(x, topY),
        step * 0.4,
        stripWidth * 0.42,
        paint,
        goldFill,
      );
      _drawKhatamTile(
        canvas,
        Offset(x, bottomY),
        step * 0.4,
        stripWidth * 0.42,
        paint,
        goldFill,
      );
      idx++;
    }

    final startY = cornerMargin;
    final endY = size.height - cornerMargin;
    final leftX = stripInset + stripWidth / 2;
    final rightX = size.width - stripInset - stripWidth / 2;

    idx = 0;
    for (double y = startY; y <= endY; y += step) {
      final paint =
          _tilePaint(idx, goldFill, ivoryFill, accent1Fill, accent2Fill);
      _drawKhatamTile(
        canvas,
        Offset(leftX, y),
        stripWidth * 0.42,
        step * 0.4,
        paint,
        goldFill,
      );
      _drawKhatamTile(
        canvas,
        Offset(rightX, y),
        stripWidth * 0.42,
        step * 0.4,
        paint,
        goldFill,
      );
      idx++;
    }

    // 5. Seamless Khatamkari corner rosettes bridging all 4 rounded corners cleanly
    final cornerMidR = math.max(4.0, borderRadius - stripInset - stripWidth / 2);
    final cornerOffset =
        stripInset + stripWidth / 2 + cornerMidR * (1.0 - 0.7071);
    final corners = [
      Offset(cornerOffset, cornerOffset),
      Offset(size.width - cornerOffset, cornerOffset),
      Offset(cornerOffset, size.height - cornerOffset),
      Offset(size.width - cornerOffset, size.height - cornerOffset),
    ];
    for (final c in corners) {
      canvas.drawCircle(c, stripWidth * 0.46, goldFill);
      canvas.drawCircle(c, stripWidth * 0.25, accent1Fill);
      canvas.drawCircle(c, stripWidth * 0.11, ivoryFill);
    }

    canvas.restore();
  }

  Paint _tilePaint(
    int idx,
    Paint gold,
    Paint ivory,
    Paint accent1,
    Paint accent2,
  ) {
    switch (idx % 4) {
      case 0:
        return gold;
      case 1:
        return ivory;
      case 2:
        return accent1;
      default:
        return accent2;
    }
  }

  void _drawKhatamTile(
    Canvas canvas,
    Offset center,
    double rx,
    double ry,
    Paint fill,
    Paint dotFill,
  ) {
    final path = Path()
      ..moveTo(center.dx, center.dy - ry)
      ..lineTo(center.dx + rx, center.dy)
      ..lineTo(center.dx, center.dy + ry)
      ..lineTo(center.dx - rx, center.dy)
      ..close();
    canvas.drawPath(path, fill);
    canvas.drawCircle(center, math.min(rx, ry) * 0.27, dotFill);
  }

  @override
  bool shouldRepaint(covariant KhatamFramePainter oldDelegate) =>
      oldDelegate.palette.id != palette.id ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.stripInset != stripInset ||
      oldDelegate.stripWidth != stripWidth;
}

/// Paints subtle organic wood/stone/felt grain striations.
class WoodGrainPainter extends CustomPainter {
  const WoodGrainPainter({
    this.darkGrainColor = const Color(0x224A240E),
    this.lightGrainColor = const Color(0x16FFF2D6),
    this.horizontal = true,
  });

  final Color darkGrainColor;
  final Color lightGrainColor;
  final bool horizontal;

  @override
  void paint(Canvas canvas, Size size) {
    final darkPaint = Paint()
      ..color = darkGrainColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;
    final finePaint = Paint()
      ..color = darkGrainColor.withValues(alpha: darkGrainColor.a * 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    final lightPaint = Paint()
      ..color = lightGrainColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    if (horizontal) {
      for (int i = 1; i < 18; i++) {
        final y = (size.height / 18) * i;
        final path = Path()..moveTo(0, y);
        for (double x = 0; x <= size.width; x += 24) {
          final wave = math.sin(x * 0.018 + i * 0.9) * 2.4 +
              math.cos(x * 0.045 + i * 1.7) * 0.9;
          path.lineTo(x, y + wave);
        }
        canvas.drawPath(path, i.isEven ? darkPaint : finePaint);
        if (i % 3 == 0) {
          canvas.drawPath(path.shift(const Offset(0, 1.4)), lightPaint);
        }
      }
    } else {
      for (int i = 1; i < 16; i++) {
        final x = (size.width / 16) * i;
        final path = Path()..moveTo(x, 0);
        for (double y = 0; y <= size.height; y += 22) {
          final wave = math.sin(y * 0.022 + i * 1.15) * 2.2 +
              math.cos(y * 0.05 + i * 0.7) * 0.8;
          path.lineTo(x + wave, y);
        }
        canvas.drawPath(path, i.isEven ? darkPaint : finePaint);
        if (i % 3 == 0) {
          canvas.drawPath(path.shift(const Offset(1.3, 0)), lightPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant WoodGrainPainter oldDelegate) =>
      oldDelegate.darkGrainColor != darkGrainColor ||
      oldDelegate.lightGrainColor != lightGrainColor ||
      oldDelegate.horizontal != horizontal;
}

/// Decorative 8-pointed Persian Khatam star emblem styled to active palette.
class KhatamStarEmblem extends StatelessWidget {
  const KhatamStarEmblem({
    super.key,
    this.size = 54,
    this.palette,
  });

  final double size;
  final BoardPalette? palette;

  @override
  Widget build(BuildContext context) {
    final activePalette = palette ?? BoardThemeScope.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _KhatamStarPainter(activePalette)),
    );
  }
}

class _KhatamStarPainter extends CustomPainter {
  const _KhatamStarPainter(this.palette);

  final BoardPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.48;
    final innerR = size.width * 0.24;

    final starPath = Path();
    for (int i = 0; i < 16; i++) {
      final angle = (i * math.pi / 8) - math.pi / 2;
      final r = i.isEven ? outerR : innerR;
      final pt = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      if (i == 0) {
        starPath.moveTo(pt.dx, pt.dy);
      } else {
        starPath.lineTo(pt.dx, pt.dy);
      }
    }
    starPath.close();

    canvas.drawPath(
      starPath,
      Paint()
        ..shader = RadialGradient(
          colors: [
            palette.goldBright,
            palette.goldAccent,
            palette.goldDark,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: outerR)),
    );

    canvas.drawPath(
      starPath,
      Paint()
        ..color = palette.khatamIvory.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    canvas.drawCircle(
      center,
      size.width * 0.145,
      Paint()..color = palette.khatamAccent1,
    );
    canvas.drawCircle(
      center,
      size.width * 0.145,
      Paint()
        ..color = palette.goldBright
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawCircle(
      center,
      size.width * 0.048,
      Paint()..color = palette.khatamIvory,
    );
  }

  @override
  bool shouldRepaint(covariant _KhatamStarPainter oldDelegate) =>
      oldDelegate.palette.id != palette.id;
}

/// Realistic miniature brass hinge mounted on the center wooden bar spine.
class BrassHingeWidget extends StatelessWidget {
  const BrassHingeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final p = BoardThemeScope.of(context);
    return Container(
      width: 14,
      height: 22,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            p.goldDark,
            p.goldBright,
            p.goldAccent,
            p.goldDark,
          ],
        ),
        borderRadius: BorderRadius.circular(3.5),
        border: Border.all(
          color: p.woodDarkest.withValues(alpha: 0.8),
          width: 0.8,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Container(
            width: 3,
            height: 3,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.woodDarkest,
            ),
          ),
          Container(
            height: 1.2,
            color: p.woodDarkest.withValues(alpha: 0.5),
          ),
          Container(
            width: 3,
            height: 3,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.woodDarkest,
            ),
          ),
        ],
      ),
    );
  }
}
