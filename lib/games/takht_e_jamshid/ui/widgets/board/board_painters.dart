import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/board_theme.dart';
import '../../../engine/engine.dart';

/// Describes a fast 120Hz checker glide animation triggered on move or undo.
class CheckerFlight {
  const CheckerFlight({
    required this.id,
    required this.from,
    required this.to,
    required this.player,
    this.isHit = false,
    this.isBearOff = false,
    this.isUndo = false,
  });

  final int id;
  final int from;
  final int to;
  final Player player;
  final bool isHit;
  final bool isBearOff;
  final bool isUndo;
}

/// Subtle expanding ripple and contact shadow painted when a checker lands.
class LandingRipplePainter extends CustomPainter {
  const LandingRipplePainter({
    required this.center,
    required this.baseRadius,
    required this.progress,
    required this.color,
  });

  final Offset center;
  final double baseRadius;
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final fade = (1.0 - progress).clamp(0.0, 1.0);
    if (fade <= 0.01) return;

    canvas.drawCircle(
      center.translate(0, 1.5),
      baseRadius * (1.02 + progress * 0.14),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.22 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0 * fade,
    );

    final ringRadius = baseRadius * (0.95 + progress * 0.72);
    canvas.drawCircle(
      center,
      ringRadius,
      Paint()
        ..color = color.withValues(alpha: 0.72 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * fade,
    );
  }

  @override
  bool shouldRepaint(covariant LandingRipplePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.center != center ||
      oldDelegate.color != color;
}

/// Paints a wide, gently rounded inlaid point triangle with optional legal highlight.
class InlaidTrianglePainter extends CustomPainter {
  const InlaidTrianglePainter({
    required this.palette,
    required this.isTop,
    required this.isDark,
    this.highlightColor,
    this.highlightBorderColor,
  });

  final BoardPalette palette;
  final bool isTop;
  final bool isDark;
  final Color? highlightColor;
  final Color? highlightBorderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final baseY = isTop ? 0.0 : size.height;
    final tipY = isTop ? size.height * 0.76 : size.height * 0.24;
    final tipShoulderY = isTop ? size.height * 0.71 : size.height * 0.29;
    final leftX = size.width * 0.015;
    final rightX = size.width * 0.985;
    final midX = size.width * 0.5;
    final apexHalfW = size.width * 0.065;

    final path = Path()
      ..moveTo(leftX, baseY)
      ..lineTo(rightX, baseY)
      ..lineTo(midX + apexHalfW, tipShoulderY)
      ..quadraticBezierTo(midX, tipY, midX - apexHalfW, tipShoulderY)
      ..close();

    final rect = Offset.zero & size;
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: isTop ? Alignment.topCenter : Alignment.bottomCenter,
        end: isTop ? Alignment.bottomCenter : Alignment.topCenter,
        colors: isDark
            ? [palette.triangleDarkTop, palette.triangleDarkBottom]
            : [palette.triangleLightTop, palette.triangleLightBottom],
      ).createShader(rect);

    canvas.drawPath(path, fillPaint);

    canvas.drawPath(
      path,
      Paint()
        ..color =
            isDark ? palette.triangleDarkStroke : palette.triangleLightStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.95,
    );

    if (highlightColor != null) {
      canvas.drawPath(path, Paint()..color = highlightColor!);
    }
    if (highlightBorderColor != null) {
      canvas.drawPath(
        path,
        Paint()
          ..color = highlightBorderColor!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
  }

  @override
  bool shouldRepaint(covariant InlaidTrianglePainter oldDelegate) =>
      oldDelegate.palette.id != palette.id ||
      oldDelegate.isTop != isTop ||
      oldDelegate.isDark != isDark ||
      oldDelegate.highlightColor != highlightColor ||
      oldDelegate.highlightBorderColor != highlightBorderColor;
}
