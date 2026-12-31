import 'package:material_ui/material_ui.dart';

/// Paints a sculpted double specular glass rim mimicking thick molded glass:
/// bright diagonal outer hairline + softly recessed inner frost bevel.
class LiquidGlassRimPainter extends CustomPainter {
  const LiquidGlassRimPainter({
    required this.borderRadius,
    required this.isDark,
    required this.accentHighlight,
    this.customRimColor,
    this.outerWidth = 1.5,
  });

  final double borderRadius;
  final bool isDark;
  final Color accentHighlight;
  final Color? customRimColor;
  final double outerWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final outerRect = Offset.zero & size;
    final outerRRect = RRect.fromRectAndRadius(
      outerRect.deflate(outerWidth * 0.5),
      Radius.circular(borderRadius),
    );

    // 1. Primary crisp white specular glass bevel.
    final strongWhite = customRimColor ??
        Colors.white.withValues(alpha: isDark ? 0.46 : 0.96);
    final midFade = Colors.white.withValues(alpha: isDark ? 0.08 : 0.28);
    final lowRefraction = customRimColor ??
        Color.lerp(Colors.white, accentHighlight, isDark ? 0.35 : 0.22)!
            .withValues(alpha: isDark ? 0.32 : 0.82);

    canvas.drawRRect(
      outerRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = outerWidth
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            strongWhite,
            midFade,
            lowRefraction,
            midFade,
            strongWhite.withValues(alpha: isDark ? 0.30 : 0.72),
          ],
          stops: const [0.0, 0.30, 0.55, 0.80, 1.0],
        ).createShader(outerRect),
    );

    // 2. Inset secondary refraction edge giving physical glass wall thickness.
    const inset = 2.6;
    if (size.width > inset * 4 && size.height > inset * 4) {
      final innerRect = outerRect.deflate(inset);
      final innerRadius =
          (borderRadius - inset).clamp(2.0, borderRadius).toDouble();
      final innerRRect = RRect.fromRectAndRadius(
        innerRect,
        Radius.circular(innerRadius),
      );
      canvas.drawRRect(
        innerRRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: isDark ? 0.22 : 0.56),
              Colors.transparent,
              accentHighlight.withValues(alpha: isDark ? 0.16 : 0.20),
            ],
            stops: const [0.0, 0.52, 1.0],
          ).createShader(innerRect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant LiquidGlassRimPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.isDark != isDark ||
      oldDelegate.accentHighlight != accentHighlight ||
      oldDelegate.customRimColor != customRimColor ||
      oldDelegate.outerWidth != outerWidth;
}
