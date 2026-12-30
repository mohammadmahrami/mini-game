import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Full-bleed atmospheric Liquid Glass backdrop featuring flowing 3D glossy
/// translucent ribbons, subtle iridescent edge dispersion, and softly blurred
/// floating glass orbs. Wrapped in a [RepaintBoundary] so scrolling and modal
/// animations stay silky smooth at 120Hz with zero redundant repaints.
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

    // 2. Softly blurred floating glass spheres/orbs (depth-of-field bokeh).
    _drawGlassOrb(
      canvas,
      center: Offset(w * 0.90, h * 0.16),
      radius: w * 0.17,
      blur: 14,
      opacity: c.isAmoled ? 0.26 : (c.isDark ? 0.36 : 0.78),
    );
    _drawGlassOrb(
      canvas,
      center: Offset(w * 0.11, h * 0.88),
      radius: w * 0.19,
      blur: 16,
      opacity: c.isAmoled ? 0.22 : (c.isDark ? 0.30 : 0.72),
    );
    _drawGlassOrb(
      canvas,
      center: Offset(w * 0.14, h * 0.28),
      radius: w * 0.09,
      blur: 10,
      opacity: c.isAmoled ? 0.16 : (c.isDark ? 0.22 : 0.48),
    );

    // 3. Secondary translucent glass ribbon sweeping upper-right -> lower-left.
    final secondaryPath = Path()
      ..moveTo(-w * 0.16, h * 0.78)
      ..cubicTo(
        w * 0.12,
        h * 0.42,
        w * 0.52,
        h * 0.58,
        w * 1.16,
        h * 0.22,
      );
    _drawRibbonStroke(
      canvas,
      path: secondaryPath,
      width: w * 0.22,
      bounds: Offset.zero & size,
      deepAlpha: c.isAmoled ? 0.18 : (c.isDark ? 0.28 : 0.28),
      midAlpha: c.isAmoled ? 0.24 : (c.isDark ? 0.36 : 0.36),
      brightAlpha: c.isAmoled ? 0.14 : (c.isDark ? 0.26 : 0.52),
      includeIridescent: false,
      blurShadow: 28,
    );

    // 4. Primary bold 3D sculpted silk-glass ribbon gliding across the center.
    final primaryPath = Path()
      ..moveTo(-w * 0.18, h * 0.64)
      ..cubicTo(
        w * 0.14,
        h * 0.34,
        w * 0.48,
        h * 0.56,
        w * 1.18,
        h * 0.44,
      );
    _drawRibbonStroke(
      canvas,
      path: primaryPath,
      width: w * 0.31,
      bounds: Offset.zero & size,
      deepAlpha: c.isAmoled ? 0.50 : (c.isDark ? 0.70 : 0.94),
      midAlpha: c.isAmoled ? 0.58 : (c.isDark ? 0.80 : 0.98),
      brightAlpha: c.isAmoled ? 0.36 : (c.isDark ? 0.52 : 0.84),
      includeIridescent: true,
      blurShadow: 24,
    );

    // 5. Tertiary delicate ribbon weaving low across the lower game cards.
    final lowerPath = Path()
      ..moveTo(-w * 0.12, h * 0.84)
      ..cubicTo(
        w * 0.28,
        h * 0.66,
        w * 0.70,
        h * 0.88,
        w * 1.14,
        h * 0.68,
      );
    _drawRibbonStroke(
      canvas,
      path: lowerPath,
      width: w * 0.16,
      bounds: Offset.zero & size,
      deepAlpha: c.isAmoled ? 0.28 : (c.isDark ? 0.38 : 0.52),
      midAlpha: c.isAmoled ? 0.36 : (c.isDark ? 0.48 : 0.66),
      brightAlpha: c.isAmoled ? 0.20 : (c.isDark ? 0.34 : 0.58),
      includeIridescent: true,
      blurShadow: 20,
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
    required double blurShadow,
  }) {
    // Soft ambient halo beneath the glass ribbon.
    canvas.drawPath(
      path.shift(const Offset(0, 14)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width * 1.12
        ..color = c.ribbonDeep.withValues(alpha: deepAlpha * 0.30)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurShadow),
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
            Colors.white.withValues(alpha: c.isDark ? 0.10 : 0.30),
            c.ribbonBright.withValues(alpha: brightAlpha * 0.90),
            Colors.white.withValues(alpha: c.isDark ? 0.14 : 0.42),
          ],
        ).createShader(bounds)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Subtle chromatic dispersion edge (coral/violet glint like real glass).
    if (includeIridescent) {
      canvas.drawPath(
        path.shift(Offset(0, -width * 0.38)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width * 0.08
          ..color = c.ribbonIridescent
              .withValues(alpha: c.isAmoled ? 0.32 : (c.isDark ? 0.42 : 0.56))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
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
        ..color = Colors.white.withValues(alpha: c.isDark ? 0.22 : 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
  }

  void _drawGlassOrb(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required double blur,
    required double opacity,
  }) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    // Soft outer blur fill
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          radius: 0.95,
          colors: [
            Colors.white.withValues(alpha: opacity * 0.92),
            c.ribbonBright.withValues(alpha: opacity * (c.isDark ? 0.34 : 0.42)),
            c.ribbonDeep.withValues(alpha: opacity * (c.isDark ? 0.16 : 0.18)),
          ],
        ).createShader(rect)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );

    // Subtle rim highlight
    canvas.drawCircle(
      center,
      radius * 0.92,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: opacity * 0.85),
            Colors.transparent,
            Colors.white.withValues(alpha: opacity * 0.45),
          ],
        ).createShader(rect)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur * 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassBackdropPainter oldDelegate) =>
      oldDelegate.c.accentId != c.accentId ||
      oldDelegate.c.isDark != c.isDark ||
      oldDelegate.c.isAmoled != c.isAmoled;
}

/// Paints a sculpted double specular glass rim mimicking thick molded glass:
/// bright diagonal outer hairline + softly recessed inner frost bevel.
class _LiquidGlassRimPainter extends CustomPainter {
  const _LiquidGlassRimPainter({
    required this.borderRadius,
    required this.isDark,
    required this.accentHighlight,
    this.customRimColor,
    this.outerWidth = 1.55,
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
          ..strokeWidth = 0.95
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
  bool shouldRepaint(covariant _LiquidGlassRimPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.isDark != isDark ||
      oldDelegate.accentHighlight != accentHighlight ||
      oldDelegate.customRimColor != customRimColor ||
      oldDelegate.outerWidth != outerWidth;
}

/// Sculpted 2026–2027 frosted Liquid Glass card matching the crystal-clear
/// double-rimmed glass morphism aesthetic across Light, Dark, and AMOLED modes.
class LiquidGlassCard extends StatelessWidget {
  const LiquidGlassCard({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.padding = const EdgeInsets.all(14),
    this.blurSigma = 18,
    this.tintColor,
    this.borderColor,
    this.enableBlur = true,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double blurSigma;
  final Color? tintColor;
  final Color? borderColor;
  final bool enableBlur;

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final isDark = c.isDark;
    final radius = BorderRadius.circular(borderRadius);

    final topSheen = tintColor ??
        Colors.white.withValues(alpha: isDark ? 0.12 : 0.34);
    final midFill = Colors.white.withValues(alpha: isDark ? 0.04 : 0.12);
    final bottomTint =
        (isDark ? c.ribbonDeep : Colors.white)
            .withValues(alpha: isDark ? 0.12 : 0.22);

    final inner = CustomPaint(
      foregroundPainter: _LiquidGlassRimPainter(
        borderRadius: borderRadius,
        isDark: isDark,
        accentHighlight: c.ribbonBright,
        customRimColor: borderColor,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [topSheen, midFill, bottomTint],
            stops: const [0.0, 0.48, 1.0],
          ),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );

    final clipped = ClipRRect(
      borderRadius: radius,
      child: enableBlur
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
              child: inner,
            )
          : inner,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : c.ribbonDeep)
                .withValues(alpha: isDark ? 0.36 : 0.11),
            blurRadius: isDark ? 22 : 24,
            offset: const Offset(0, 8),
          ),
          if (!isDark)
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.40),
              blurRadius: 10,
              offset: const Offset(-2, -2),
            ),
        ],
      ),
      child: clipped,
    );
  }
}

/// Sculpted floating Liquid Glass modal sheet wrapper with thick double glass
/// edge highlights, high frosted blur, and an airy pill grab handle.
class LiquidGlassSheet extends StatelessWidget {
  const LiquidGlassSheet({
    super.key,
    required this.child,
    this.borderRadius = 32,
    this.blurSigma = 28,
    this.padding = const EdgeInsets.fromLTRB(18, 10, 18, 18),
    this.maxHeight,
  });

  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry padding;
  final double? maxHeight;

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final isDark = c.isDark;
    final radius = BorderRadius.circular(borderRadius);

    final glassBody = CustomPaint(
      foregroundPainter: _LiquidGlassRimPainter(
        borderRadius: borderRadius,
        isDark: isDark,
        accentHighlight: c.ribbonBright,
        outerWidth: 1.85,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    Colors.white.withValues(alpha: 0.13),
                    (c.isAmoled ? const Color(0xFF0A0C12) : c.surface)
                        .withValues(alpha: c.isAmoled ? 0.54 : 0.42),
                    c.ribbonDeep.withValues(alpha: 0.18),
                  ]
                : [
                    Colors.white.withValues(alpha: 0.48),
                    Colors.white.withValues(alpha: 0.22),
                    c.bgBottom.withValues(alpha: 0.36),
                  ],
            stops: const [0.0, 0.50, 1.0],
          ),
        ),
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Sculpted frosted pill grab handle
              Center(
                child: Container(
                  width: 44,
                  height: 4.5,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: (isDark ? Colors.white : c.textPrimary)
                        .withValues(alpha: isDark ? 0.34 : 0.22),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );

    final constrained = maxHeight != null
        ? ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight!),
            child: glassBody,
          )
        : glassBody;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : c.ribbonDeep)
                    .withValues(alpha: isDark ? 0.52 : 0.16),
                blurRadius: 36,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
              child: constrained,
            ),
          ),
        ),
      ),
    );
  }
}

/// Translucent frosted sub-panel nested cleanly inside a [LiquidGlassSheet].
class LiquidGlassInnerTile extends StatelessWidget {
  const LiquidGlassInnerTile({
    super.key,
    required this.child,
    this.borderRadius = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    this.highlighted = false,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final isDark = c.isDark;
    final radius = BorderRadius.circular(borderRadius);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  Colors.white.withValues(alpha: highlighted ? 0.13 : 0.085),
                  Colors.white.withValues(alpha: highlighted ? 0.06 : 0.03),
                ]
              : [
                  Colors.white.withValues(alpha: highlighted ? 0.62 : 0.46),
                  Colors.white.withValues(alpha: highlighted ? 0.36 : 0.24),
                ],
        ),
        border: Border.all(
          color: highlighted
              ? (isDark
                  ? c.accentStrong.withValues(alpha: 0.65)
                  : Colors.white.withValues(alpha: 0.96))
              : Colors.white.withValues(alpha: isDark ? 0.18 : 0.78),
          width: highlighted ? 1.35 : 1.0,
        ),
      ),
      child: child,
    );
  }
}

/// Tactile circular sculpted Liquid Glass icon button with specular rim and
/// springy scale feedback.
class LiquidGlassIconButton extends StatefulWidget {
  const LiquidGlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color,
    this.size = 40,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? color;
  final double size;
  final int badgeCount;

  @override
  State<LiquidGlassIconButton> createState() => _LiquidGlassIconButtonState();
}

class _LiquidGlassIconButtonState extends State<LiquidGlassIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final isDark = c.isDark;
    final iconColor = widget.color ?? c.accentStrong;

    return Tooltip(
      message: widget.tooltip,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.89 : 1.0,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOutCubic,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? Colors.black : c.ribbonDeep)
                          .withValues(alpha: isDark ? 0.30 : 0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: Container(
                      width: widget.size,
                      height: widget.size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? [
                                  Colors.white.withValues(alpha: 0.16),
                                  Colors.white.withValues(alpha: 0.05),
                                ]
                              : [
                                  Colors.white.withValues(alpha: 0.62),
                                  Colors.white.withValues(alpha: 0.24),
                                ],
                        ),
                        border: Border.all(
                          color: Colors.white
                              .withValues(alpha: isDark ? 0.34 : 0.92),
                          width: 1.25,
                        ),
                      ),
                      child: Icon(
                        widget.icon,
                        size: widget.size * 0.50,
                        color: iconColor,
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.badgeCount > 0)
                Positioned(
                  top: -1,
                  right: -1,
                  child: Container(
                    key: const ValueKey('hub_unread_dot'),
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.danger,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Subtle springy press wrapper giving cards and buttons a tactile liquid feel.
class LiquidPressScale extends StatefulWidget {
  const LiquidPressScale({
    super.key,
    required this.onTap,
    required this.child,
    this.pressedScale = 0.975,
  });

  final VoidCallback onTap;
  final Widget child;
  final double pressedScale;

  @override
  State<LiquidPressScale> createState() => _LiquidPressScaleState();
}

class _LiquidPressScaleState extends State<LiquidPressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
