import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/board_theme.dart';
import '../../../../../core/theme/theme.dart';
import '../../../engine/engine.dart';
import '../checker_widget.dart';
import 'board_painters.dart';

/// Modern, crisp, evenly-spaced tabular Persian point numerals using Vazirmatn.
class PointNumbersRail extends StatelessWidget {
  const PointNumbersRail({
    super.key,
    required this.indices,
    required this.palette,
    required this.isHomeHalf,
  });

  final List<int> indices;
  final BoardPalette palette;
  final bool isHomeHalf;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 17,
      child: Row(
        children: [
          for (final idx in indices)
            Expanded(
              child: Center(
                child: Text(
                  '${idx + 1}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: kPersianFontFamily,
                    fontSize: 11.0,
                    height: 1.0,
                    letterSpacing: 0.2,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: isHomeHalf
                        ? palette.goldBright
                        : palette.textCream.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Interactive single point column with inlaid triangle, stacked checkers,
/// and high-contrast legal destination marker.
class BoardPointColumn extends StatelessWidget {
  const BoardPointColumn({
    super.key,
    required this.palette,
    required this.pointIndex,
    required this.isTop,
    required this.isDarkTriangle,
    required this.rawCount,
    required this.isSelected,
    required this.isMovableSource,
    required this.destMoves,
    required this.pulseAnimation,
    required this.onTap,
  });

  final BoardPalette palette;
  final int pointIndex;
  final bool isTop;
  final bool isDarkTriangle;
  final int rawCount;
  final bool isSelected;
  final bool isMovableSource;
  final List<BackgammonMove>? destMoves;
  final Animation<double> pulseAnimation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDestination = destMoves != null && destMoves!.isNotEmpty;
    final isHitDest = isDestination && destMoves!.any((m) => m.isHit);
    final checkerCount = rawCount.abs();
    final checkerPlayer = rawCount > 0 ? Player.white : Player.black;

    return GestureDetector(
      key: ValueKey('point_$pointIndex'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final checkerSize =
              math.min(width * 0.92, height / 4.45).clamp(22.0, 42.0);
          final visibleCount = math.min(checkerCount, 5);
          final step = visibleCount <= 1
              ? 0.0
              : math.min(
                  checkerSize * 0.84,
                  (height - 6 - checkerSize) / (visibleCount - 1),
                );

          return Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: InlaidTrianglePainter(
                    palette: palette,
                    isTop: isTop,
                    isDark: isDarkTriangle,
                    highlightColor: isSelected
                        ? palette.goldBright.withValues(alpha: 0.45)
                        : isDestination
                            ? (isHitDest
                                    ? const Color(0xFFFF5252)
                                    : const Color(0xFF00E676))
                                .withValues(alpha: 0.36)
                            : null,
                    highlightBorderColor: isDestination
                        ? (isHitDest
                                ? const Color(0xFFFF8A80)
                                : const Color(0xFF69F0AE))
                            .withValues(alpha: 0.96)
                        : null,
                  ),
                ),
              ),
              for (int idx = 0; idx < visibleCount; idx++)
                Positioned(
                  top: isTop ? 2.5 + idx * step : null,
                  bottom: isTop ? null : 2.5 + idx * step,
                  child: CheckerWidget(
                    player: checkerPlayer,
                    size: checkerSize,
                    isSelected: isSelected && idx == visibleCount - 1,
                    isMovable: isMovableSource && idx == visibleCount - 1,
                    badgeCount: (checkerCount > 5 && idx == visibleCount - 1)
                        ? checkerCount
                        : null,
                  ),
                ),
              if (isDestination)
                Builder(
                  builder: (_) {
                    final distinctDice = destMoves!
                        .map((m) => m.dieUsed)
                        .toSet()
                        .toList()
                      ..sort();
                    final dieLabel = distinctDice.length == 1
                        ? '${distinctDice.first}'
                        : distinctDice.join('/');
                    return Positioned(
                      top: isTop
                          ? (visibleCount == 0
                              ? 10
                              : math.min(
                                  height - checkerSize * 0.8,
                                  3 + visibleCount * step * 0.7,
                                ))
                          : null,
                      bottom: isTop
                          ? null
                          : (visibleCount == 0
                              ? 10
                              : math.min(
                                  height - checkerSize * 0.8,
                                  3 + visibleCount * step * 0.7,
                                )),
                      child: AnimatedBuilder(
                        animation: pulseAnimation,
                        builder: (context, _) {
                          final scale = 0.96 + pulseAnimation.value * 0.12;
                          return Transform.scale(
                            scale: scale,
                            child: Container(
                              key: ValueKey('dest_marker_$pointIndex'),
                              width: checkerSize * 0.78,
                              height: checkerSize * 0.78,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isHitDest
                                    ? const Color(0xFFE53935)
                                    : const Color(0xFF00C853),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: (isHitDest
                                            ? const Color(0xFFFF5252)
                                            : const Color(0xFF00E676))
                                        .withValues(alpha: 0.75),
                                    blurRadius: 10,
                                    spreadRadius: 1.2,
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  dieLabel,
                                  style: TextStyle(
                                    fontFamily: kPersianFontFamily,
                                    fontSize: (checkerSize * 0.34).clamp(
                                      9.5,
                                      14.0,
                                    ),
                                    fontWeight: FontWeight.w900,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures()
                                    ],
                                    color: Colors.white,
                                    height: 1.0,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
