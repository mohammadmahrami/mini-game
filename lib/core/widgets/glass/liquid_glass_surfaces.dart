import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'liquid_glass_rim_painter.dart';

/// Sculpted 2026–2027 Liquid Glass card tuned for locked 120Hz performance.
/// Uses pre-layered translucent sheen gradients + double specular rim highlights
/// with zero offscreen [BackdropFilter] passes during scroll or animations.
class LiquidGlassCard extends StatelessWidget {
  const LiquidGlassCard({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.padding = const EdgeInsets.all(14),
    this.blurSigma = 10,
    this.tintColor,
    this.borderColor,
    this.enableBlur = false,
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
        Colors.white.withValues(
          alpha: isDark
              ? (enableBlur ? 0.12 : 0.16)
              : (enableBlur ? 0.34 : 0.62),
        );
    final midFill = Colors.white.withValues(
      alpha: isDark
          ? (enableBlur ? 0.04 : 0.085)
          : (enableBlur ? 0.12 : 0.38),
    );
    final bottomTint = (isDark ? c.surface : Colors.white).withValues(
      alpha: isDark
          ? (enableBlur ? 0.24 : 0.62)
          : (enableBlur ? 0.22 : 0.52),
    );

    final inner = CustomPaint(
      foregroundPainter: LiquidGlassRimPainter(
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

    final clipped = enableBlur
        ? ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
              child: inner,
            ),
          )
        : inner;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : c.ribbonDeep)
                .withValues(alpha: isDark ? 0.28 : 0.09),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: clipped,
    );
  }
}

/// Sculpted floating Liquid Glass modal sheet wrapper with thick double glass
/// edge highlights and an airy pill grab handle.
///
/// Defaults to pre-layered crystal-frosted translucent gradients (`enableBlur: false`)
/// so slide-up/down modal sheet transitions run at a locked 120Hz with zero
/// offscreen GPU blur stalls.
class LiquidGlassSheet extends StatelessWidget {
  const LiquidGlassSheet({
    super.key,
    required this.child,
    this.borderRadius = 32,
    this.blurSigma = 10,
    this.enableBlur = false,
    this.padding = const EdgeInsets.fromLTRB(18, 10, 18, 18),
    this.maxHeight,
  });

  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final bool enableBlur;
  final EdgeInsetsGeometry padding;
  final double? maxHeight;

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final isDark = c.isDark;
    final radius = BorderRadius.circular(borderRadius);

    final baseSurface = c.isAmoled ? const Color(0xFF0A0C12) : c.surface;
    final glassBody = CustomPaint(
      foregroundPainter: LiquidGlassRimPainter(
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
                    Color.lerp(baseSurface, Colors.white, 0.14)!
                        .withValues(alpha: enableBlur ? 0.72 : 0.94),
                    baseSurface.withValues(alpha: enableBlur ? 0.68 : 0.92),
                    Color.lerp(baseSurface, c.ribbonDeep, 0.24)!
                        .withValues(alpha: enableBlur ? 0.74 : 0.95),
                  ]
                : [
                    Colors.white.withValues(alpha: enableBlur ? 0.72 : 0.93),
                    Color.lerp(Colors.white, c.bgTop, 0.45)!
                        .withValues(alpha: enableBlur ? 0.64 : 0.90),
                    Color.lerp(Colors.white, c.bgBottom, 0.55)!
                        .withValues(alpha: enableBlur ? 0.68 : 0.92),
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
              Flexible(child: RepaintBoundary(child: child)),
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

    final sheetCore = enableBlur
        ? ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
              child: constrained,
            ),
          )
        : ClipRRect(borderRadius: radius, child: constrained);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : c.ribbonDeep)
                    .withValues(alpha: isDark ? 0.44 : 0.14),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: sheetCore,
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
                  Colors.white.withValues(alpha: highlighted ? 0.72 : 0.56),
                  Colors.white.withValues(alpha: highlighted ? 0.46 : 0.34),
                ],
        ),
        border: Border.all(
          color: highlighted
              ? (isDark
                  ? c.accentStrong.withValues(alpha: 0.65)
                  : Colors.white.withValues(alpha: 0.96))
              : Colors.white.withValues(alpha: isDark ? 0.18 : 0.82),
          width: highlighted ? 1.35 : 1.0,
        ),
      ),
      child: child,
    );
  }
}

/// Tactile circular sculpted Liquid Glass icon button with specular rim and
/// springy scale feedback. Zero [BackdropFilter] for locked 120Hz fluidity.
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
          scale: _pressed ? 0.90 : 1.0,
          duration: const Duration(milliseconds: 95),
          curve: Curves.easeOutCubic,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [
                            Colors.white.withValues(alpha: 0.20),
                            Colors.white.withValues(alpha: 0.08),
                          ]
                        : [
                            Colors.white.withValues(alpha: 0.84),
                            Colors.white.withValues(alpha: 0.50),
                          ],
                  ),
                  border: Border.all(
                    color: Colors.white
                        .withValues(alpha: isDark ? 0.34 : 0.95),
                    width: 1.25,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? Colors.black : c.ribbonDeep)
                          .withValues(alpha: isDark ? 0.22 : 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2.5),
                    ),
                  ],
                ),
                child: Icon(
                  widget.icon,
                  size: widget.size * 0.50,
                  color: iconColor,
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
    this.pressedScale = 0.98,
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
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
