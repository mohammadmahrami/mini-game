import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

/// Full-bleed atmospheric Liquid Glass backdrop featuring flowing 3D glossy
/// translucent ribbons, subtle iridescent edge dispersion, and soft radial
/// glass orbs. Cached inside a [RepaintBoundary] with zero [MaskFilter.blur]
/// passes so scrolling and transitions stay locked at 120Hz.
class LiquidGlassBackdrop extends StatelessWidget {
  const LiquidGlassBackdrop({super.key, this.colors});

  final AppResolvedColors? colors;

  @override
  Widget build(BuildContext context) {
    final c = colors ?? AppThemeScope.colorsOf(context);
    return Positioned.fill(
      child: RepaintBoundary(
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: c.isAmoled
                    ? const [Color(0xFF000000), Color(0xFF000000)]
                    : c.isDark
                        ? [
                            c.bgTop,
                            Color.lerp(c.bgTop, c.bgBottom, 0.55)!,
                            c.bgBottom,
                          ]
                        : [
                            Color.lerp(Colors.white, c.bgTop, 0.52)!,
                            c.bgTop,
                            c.bgBottom,
                          ],
              ),
            ),
            child: CustomPaint(
              painter: _LiquidGlassBackdropPainter(c),
              isComplex: true,
              willChange: false,
            ),
          ),
        ),
      ),
    );
  }
}

class _LiquidGlassBackdropPainter extends CustomPainter {
  const _LiquidGlassBackdropPainter(this.c);

  final AppResolvedColors c;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;
    final bounds = Offset.zero & size;

    // 1. Soft atmospheric radial blooms so the ice/obsidian field feels deep.
    final topBloomRect = Rect.fromCenter(
      center: Offset(w * 0.22, h * 0.14),
      width: w * 1.15,
      height: h * 0.55,
    );
    canvas.drawRect(
      topBloomRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            (c.isDark ? c.ribbonMid : Colors.white)
                .withValues(alpha: c.isAmoled ? 0.10 : (c.isDark ? 0.18 : 0.72)),
            Colors.transparent,
          ],
        ).createShader(topBloomRect),
    );

    final bottomBloomRect = Rect.fromCenter(
      center: Offset(w * 0.78, h * 0.84),
      width: w * 1.15,
      height: h * 0.55,
    );
    canvas.drawRect(
      bottomBloomRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            c.ribbonBright
                .withValues(alpha: c.isAmoled ? 0.08 : (c.isDark ? 0.14 : 0.34)),
            Colors.transparent,
          ],
        ).createShader(bottomBloomRect),
    );

    // 2. Floating soft radial glass orbs (zero-blur multi-stop gradients).
    _drawGlassOrb(
      canvas,
      center: Offset(w * 0.90, h * 0.16),
      radius: w * 0.17,
      opacity: c.isAmoled ? 0.26 : (c.isDark ? 0.36 : 0.78),
    );
    _drawGlassOrb(
      canvas,
      center: Offset(w * 0.11, h * 0.88),
      radius: w * 0.19,
      opacity: c.isAmoled ? 0.22 : (c.isDark ? 0.30 : 0.72),
    );
    _drawGlassOrb(
      canvas,
      center: Offset(w * 0.14, h * 0.28),
      radius: w * 0.09,
      opacity: c.isAmoled ? 0.16 : (c.isDark ? 0.22 : 0.48),
    );

    // 3. Secondary translucent glass ribbon sweeping lower-left -> upper-right.
    final secondaryPath = Path()
      ..moveTo(-w * 0.16, h * 0.78)
      ..cubicTo(w * 0.12, h * 0.42, w * 0.52, h * 0.58, w * 1.16, h * 0.22);
    _drawRibbonStroke(
      canvas,
      path: secondaryPath,
      width: w * 0.22,
      bounds: bounds,
      deepAlpha: c.isAmoled ? 0.18 : 0.28,
      midAlpha: c.isAmoled ? 0.24 : 0.36,
      brightAlpha: c.isAmoled ? 0.14 : (c.isDark ? 0.26 : 0.52),
      includeIridescent: false,
    );

    // 4. Primary bold 3D sculpted silk-glass ribbon gliding across the center.
    final primaryPath = Path()
      ..moveTo(-w * 0.18, h * 0.64)
      ..cubicTo(w * 0.14, h * 0.34, w * 0.48, h * 0.56, w * 1.18, h * 0.44);
    _drawRibbonStroke(
      canvas,
      path: primaryPath,
      width: w * 0.31,
      bounds: bounds,
      deepAlpha: c.isAmoled ? 0.50 : (c.isDark ? 0.70 : 0.94),
      midAlpha: c.isAmoled ? 0.58 : (c.isDark ? 0.80 : 0.98),
      brightAlpha: c.isAmoled ? 0.36 : (c.isDark ? 0.52 : 0.84),
      includeIridescent: true,
    );

    // 5. Tertiary delicate ribbon weaving low across the lower game cards.
    final lowerPath = Path()
      ..moveTo(-w * 0.12, h * 0.84)
      ..cubicTo(w * 0.28, h * 0.66, w * 0.70, h * 0.88, w * 1.14, h * 0.68);
    _drawRibbonStroke(
      canvas,
      path: lowerPath,
      width: w * 0.16,
      bounds: bounds,
      deepAlpha: c.isAmoled ? 0.28 : (c.isDark ? 0.38 : 0.52),
      midAlpha: c.isAmoled ? 0.36 : (c.isDark ? 0.48 : 0.66),
      brightAlpha: c.isAmoled ? 0.20 : (c.isDark ? 0.34 : 0.58),
      includeIridescent: true,
    );
  }

  void _drawRibbonStroke(
    Canvas canvas, {
    required Path path,
    required double width,
    required Rect bounds,
    required double deepAlpha,
    required double midAlpha,
    required double brightAlpha,
    required bool includeIridescent,
  }) {
    // Soft ambient halo beneath the glass ribbon (zero-blur layered strokes).
    canvas.drawPath(
      path.shift(const Offset(0, 10)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width * 1.24
        ..color = c.ribbonDeep.withValues(alpha: deepAlpha * 0.12),
    );

    // Outer saturated glass body.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width
        ..shader = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            c.ribbonDeep.withValues(alpha: deepAlpha),
            c.ribbonMid.withValues(alpha: midAlpha),
            c.ribbonBright.withValues(alpha: brightAlpha),
            c.ribbonMid.withValues(alpha: midAlpha * 0.88),
          ],
          stops: const [0.0, 0.35, 0.68, 1.0],
        ).createShader(bounds),
    );

    // Inner translucent folded wave layer for liquid glass thickness.
    canvas.drawPath(
      path.shift(Offset(0, -width * 0.14)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width * 0.44
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.white.withValues(alpha: c.isDark ? 0.08 : 0.24),
            c.ribbonBright.withValues(alpha: brightAlpha * 0.78),
            Colors.white.withValues(alpha: c.isDark ? 0.12 : 0.34),
          ],
        ).createShader(bounds),
    );

    // Subtle chromatic dispersion edge (coral/violet glint like real glass).
    if (includeIridescent) {
      canvas.drawPath(
        path.shift(Offset(0, -width * 0.38)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width * 0.085
          ..color = c.ribbonIridescent
              .withValues(alpha: c.isAmoled ? 0.28 : (c.isDark ? 0.36 : 0.48)),
      );
    }

    // Crisp glossy white specular crest sweeping along the top edge.
    canvas.drawPath(
      path.shift(Offset(0, -width * 0.31)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width * 0.065
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.white.withValues(alpha: 0.05),
            Colors.white.withValues(alpha: c.isDark ? 0.58 : 0.90),
            Colors.white.withValues(alpha: c.isDark ? 0.28 : 0.55),
            Colors.white.withValues(alpha: c.isDark ? 0.62 : 0.92),
          ],
          stops: const [0.0, 0.28, 0.62, 1.0],
        ).createShader(bounds),
    );

    // Subtle lower rim bounce light inside the thick ribbon.
    canvas.drawPath(
      path.shift(Offset(0, width * 0.28)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width * 0.055
        ..color = Colors.white.withValues(alpha: c.isDark ? 0.18 : 0.46),
    );
  }

  void _drawGlassOrb(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required double opacity,
  }) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius * 1.16,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.30, -0.35),
          radius: 0.98,
          colors: [
            Colors.white.withValues(alpha: opacity * 0.80),
            c.ribbonBright
                .withValues(alpha: opacity * (c.isDark ? 0.28 : 0.36)),
            c.ribbonDeep.withValues(alpha: opacity * (c.isDark ? 0.08 : 0.10)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.42, 0.78, 1.0],
        ).createShader(rect),
    );

    canvas.drawCircle(
      center,
      radius * 0.88,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: opacity * 0.62),
            Colors.transparent,
            Colors.white.withValues(alpha: opacity * 0.32),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassBackdropPainter oldDelegate) =>
      oldDelegate.c.accentId != c.accentId ||
      oldDelegate.c.isDark != c.isDark ||
      oldDelegate.c.isAmoled != c.isAmoled;
}
