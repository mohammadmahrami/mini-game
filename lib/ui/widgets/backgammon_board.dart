import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../engine/engine.dart';
import '../board_theme.dart';
import '../persian_text.dart';
import 'checker_widget.dart';
import 'khatam_painter.dart';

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

/// Handcrafted Persian Backgammon board ("تخت جمشید"):
/// - Seamless softly-rounded wooden cabinet frame with clean Khatamkari corners
/// - Modern, crisp, evenly-spaced tabular Persian point numerals
/// - 4 authentic themes + 120Hz smooth checker glide & subtle landing ripple
class BackgammonBoard extends StatefulWidget {
  const BackgammonBoard({
    super.key,
    required this.board,
    required this.currentPlayer,
    required this.selectedSource,
    required this.movableSources,
    required this.destinationMoves,
    required this.onTapPoint,
    required this.onTapBar,
    required this.onTapBearOff,
    this.lastFlight,
    this.onFlightLanded,
  });

  final BoardState board;
  final Player currentPlayer;
  final int? selectedSource;
  final Set<int> movableSources;
  final Map<int, List<BackgammonMove>> destinationMoves;
  final ValueChanged<int> onTapPoint;
  final VoidCallback onTapBar;
  final VoidCallback onTapBearOff;
  final CheckerFlight? lastFlight;
  final ValueChanged<CheckerFlight>? onFlightLanded;

  @override
  State<BackgammonBoard> createState() => _BackgammonBoardState();
}

class _BackgammonBoardState extends State<BackgammonBoard>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _flightController;
  late final AnimationController _landingController;

  CheckerFlight? _activeFlight;
  CheckerFlight? _landingEffect;

  static const double _barWidth = 40;
  static const double _bearOffWidth = 52;
  static const double _bearOffGap = 7;
  static const double _framePad = 13;
  static const double _railHeight = 17;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _syncPulse();

    _flightController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 135),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          final landed = _activeFlight;
          setState(() {
            _activeFlight = null;
            if (landed != null && !landed.isUndo) {
              _landingEffect = landed;
              _landingController.forward(from: 0);
            }
          });
          if (landed != null) {
            widget.onFlightLanded?.call(landed);
          }
        }
      });

    _landingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 190),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _landingEffect = null);
        }
      });
  }

  void _syncPulse() {
    if (widget.destinationMoves.isNotEmpty) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      if (_pulseController.isAnimating) {
        _pulseController.stop();
        _pulseController.value = 0;
      }
    }
  }

  @override
  void didUpdateWidget(covariant BackgammonBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
    final nextFlight = widget.lastFlight;
    if (nextFlight != null && nextFlight.id != oldWidget.lastFlight?.id) {
      if (_activeFlight != null && _flightController.isAnimating) {
        widget.onFlightLanded?.call(_activeFlight!);
      }
      _activeFlight = nextFlight;
      _flightController.duration =
          Duration(milliseconds: nextFlight.isUndo ? 115 : 135);
      _flightController.forward(from: 0);
    } else if (nextFlight == null && _activeFlight != null) {
      _flightController.stop();
      _activeFlight = null;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _flightController.dispose();
    _landingController.dispose();
    super.dispose();
  }

  double _checkerSizeFor(Size innerSize) {
    final playHeight = innerSize.height - _railHeight * 2;
    final halfPlayHeight = playHeight / 2;
    final halvesTotalWidth =
        innerSize.width - _barWidth - _bearOffGap - _bearOffWidth;
    final colWidth = (halvesTotalWidth / 2) / 6;
    return math.min(colWidth * 0.94, halfPlayHeight / 4.45).clamp(21.0, 40.0);
  }

  Offset _slotCenter(
    int slot,
    Player player,
    Size innerSize, {
    bool isDestination = false,
  }) {
    final playHeight = innerSize.height - _railHeight * 2;
    final halfPlayHeight = playHeight / 2;
    final halvesTotalWidth =
        innerSize.width - _barWidth - _bearOffGap - _bearOffWidth;
    final halfWidth = halvesTotalWidth / 2;
    final colWidth = halfWidth / 6;
    final checkerSize = _checkerSizeFor(innerSize);

    if (slot == barIndex) {
      final barX = halfWidth + _barWidth / 2;
      final barY = player == Player.white
          ? _railHeight + playHeight * 0.30
          : _railHeight + playHeight * 0.70;
      return Offset(barX, barY);
    }

    if (slot == bearOffIndex) {
      final trayX = innerSize.width - _bearOffWidth / 2;
      final trayY = player == Player.black
          ? _railHeight + playHeight * 0.25
          : _railHeight + playHeight * 0.75;
      return Offset(trayX, trayY);
    }

    final count = widget.board.points[slot].abs();
    final effectiveCount = isDestination
        ? math.max(1, math.min(count, 5))
        : math.max(1, math.min(count + 1, 5));
    final step = effectiveCount <= 1
        ? 0.0
        : math.min(
            checkerSize * 0.84,
            (halfPlayHeight - 6 - checkerSize) / (effectiveCount - 1),
          );
    final stackOffset = 2.5 + (effectiveCount - 1) * step + checkerSize / 2;

    double x;
    double y;
    if (slot >= 12 && slot <= 17) {
      final col = slot - 12;
      x = colWidth * (col + 0.5);
      y = _railHeight + stackOffset;
    } else if (slot >= 18 && slot <= 23) {
      final col = slot - 18;
      x = halfWidth + _barWidth + colWidth * (col + 0.5);
      y = _railHeight + stackOffset;
    } else if (slot >= 6 && slot <= 11) {
      final col = 11 - slot;
      x = colWidth * (col + 0.5);
      y = innerSize.height - _railHeight - stackOffset;
    } else {
      final col = 5 - slot;
      x = halfWidth + _barWidth + colWidth * (col + 0.5);
      y = innerSize.height - _railHeight - stackOffset;
    }
    return Offset(x, y);
  }

  @override
  Widget build(BuildContext context) {
    final p = BoardThemeScope.of(context);
    final hiddenPointForFlight = (_activeFlight != null &&
            _flightController.isAnimating &&
            _activeFlight!.to >= 0 &&
            _activeFlight!.to < 24)
        ? _activeFlight!.to
        : null;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        margin: const EdgeInsets.fromLTRB(10, 4, 10, 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              p.woodFrameHighlight,
              p.woodFrameDark,
              p.woodDarkest,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.62),
              blurRadius: 18,
              spreadRadius: 1,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: p.goldAccent.withValues(alpha: 0.1),
              blurRadius: 10,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Cached seamless wood/stone grain + rounded Khatamkari inlay with corner medallions
              Positioned.fill(
                child: RepaintBoundary(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: WoodGrainPainter(
                        darkGrainColor: p.frameGrainDark,
                        lightGrainColor: p.frameGrainLight,
                        horizontal: true,
                      ),
                      foregroundPainter: KhatamFramePainter(
                        palette: p,
                        borderRadius: 20,
                        stripInset: 3.2,
                        stripWidth: 6.0,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(_framePad),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final innerSize =
                        Size(constraints.maxWidth, constraints.maxHeight);
                    final checkerSize = _checkerSizeFor(innerSize);

                    return Stack(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              flex: 6,
                              child: _FramedBoardHalf(
                                palette: p,
                                topIndices: const [12, 13, 14, 15, 16, 17],
                                bottomIndices: const [11, 10, 9, 8, 7, 6],
                                board: widget.board,
                                selectedSource: widget.selectedSource,
                                movableSources: widget.movableSources,
                                destinationMoves: widget.destinationMoves,
                                pulseAnimation: _pulseController,
                                hiddenTopCheckerPoint: hiddenPointForFlight,
                                onTapPoint: widget.onTapPoint,
                              ),
                            ),
                            SizedBox(
                              width: _barWidth,
                              child: _WoodenBarColumn(
                                palette: p,
                                whiteBar: widget.board.whiteBar,
                                blackBar: widget.board.blackBar,
                                currentPlayer: widget.currentPlayer,
                                isSelectable:
                                    widget.movableSources.contains(barIndex),
                                isSelected: widget.selectedSource == barIndex,
                                onTap: widget.onTapBar,
                              ),
                            ),
                            Expanded(
                              flex: 6,
                              child: _FramedBoardHalf(
                                palette: p,
                                topIndices: const [18, 19, 20, 21, 22, 23],
                                bottomIndices: const [5, 4, 3, 2, 1, 0],
                                board: widget.board,
                                selectedSource: widget.selectedSource,
                                movableSources: widget.movableSources,
                                destinationMoves: widget.destinationMoves,
                                pulseAnimation: _pulseController,
                                hiddenTopCheckerPoint: hiddenPointForFlight,
                                isHomeHalf: true,
                                onTapPoint: widget.onTapPoint,
                              ),
                            ),
                            const SizedBox(width: _bearOffGap),
                            SizedBox(
                              width: _bearOffWidth,
                              child: _CarvedBearOffTray(
                                palette: p,
                                whiteBorneOff: widget.board.whiteBorneOff,
                                blackBorneOff: widget.board.blackBorneOff,
                                currentPlayer: widget.currentPlayer,
                                isHighlighted: widget.destinationMoves
                                    .containsKey(bearOffIndex),
                                pulseAnimation: _pulseController,
                                onTap: widget.onTapBearOff,
                              ),
                            ),
                          ],
                        ),
                        if (_landingEffect != null)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: AnimatedBuilder(
                                animation: _landingController,
                                builder: (context, _) {
                                  final fx = _landingEffect!;
                                  final center = _slotCenter(
                                    fx.to,
                                    fx.player,
                                    innerSize,
                                    isDestination: true,
                                  );
                                  return CustomPaint(
                                    painter: _LandingRipplePainter(
                                      center: center,
                                      baseRadius: checkerSize * 0.52,
                                      progress: Curves.easeOutCubic
                                          .transform(_landingController.value),
                                      color: fx.isHit
                                          ? p.hitHighlight
                                          : fx.isBearOff
                                              ? p.emeraldBright
                                              : p.goldBright,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        if (_activeFlight != null)
                          AnimatedBuilder(
                            animation: _flightController,
                            builder: (context, _) {
                              final flight = _activeFlight!;
                              final t = Curves.easeOutCubic
                                  .transform(_flightController.value);
                              final start = _slotCenter(
                                flight.from,
                                flight.player,
                                innerSize,
                              );
                              final end = _slotCenter(
                                flight.to,
                                flight.player,
                                innerSize,
                                isDestination: true,
                              );
                              final arcLift = -math.sin(t * math.pi) * 11.0;
                              final scale = 1.0 + math.sin(t * math.pi) * 0.08;
                              final pos = Offset(
                                start.dx + (end.dx - start.dx) * t,
                                start.dy + (end.dy - start.dy) * t + arcLift,
                              );
                              return Positioned(
                                left: pos.dx - checkerSize / 2,
                                top: pos.dy - checkerSize / 2,
                                child: IgnorePointer(
                                  child: Transform.scale(
                                    scale: scale,
                                    child: CheckerWidget(
                                      player: flight.player,
                                      size: checkerSize,
                                      isSelected: !flight.isUndo,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LandingRipplePainter extends CustomPainter {
  const _LandingRipplePainter({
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
  bool shouldRepaint(covariant _LandingRipplePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.center != center ||
      oldDelegate.color != color;
}

class _FramedBoardHalf extends StatelessWidget {
  const _FramedBoardHalf({
    required this.palette,
    required this.topIndices,
    required this.bottomIndices,
    required this.board,
    required this.selectedSource,
    required this.movableSources,
    required this.destinationMoves,
    required this.pulseAnimation,
    required this.hiddenTopCheckerPoint,
    required this.onTapPoint,
    this.isHomeHalf = false,
  });

  final BoardPalette palette;
  final List<int> topIndices;
  final List<int> bottomIndices;
  final BoardState board;
  final int? selectedSource;
  final Set<int> movableSources;
  final Map<int, List<BackgammonMove>> destinationMoves;
  final Animation<double> pulseAnimation;
  final int? hiddenTopCheckerPoint;
  final ValueChanged<int> onTapPoint;
  final bool isHomeHalf;

  int _displayRawCount(int idx) {
    final raw = board.points[idx];
    if (hiddenTopCheckerPoint == idx && raw != 0) {
      return raw > 0 ? raw - 1 : raw + 1;
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _PointNumbersRail(
          indices: topIndices,
          palette: palette,
          isHomeHalf: isHomeHalf,
        ),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.95,
                colors: [
                  palette.boardSurfaceLight,
                  palette.boardSurfaceMid,
                  palette.boardSurfaceEdge,
                ],
              ),
              border: Border.all(
                color: palette.woodDarkest.withValues(alpha: 0.92),
                width: 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 4,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: WoodGrainPainter(
                          darkGrainColor: palette.surfaceGrainDark,
                          lightGrainColor: palette.surfaceGrainLight,
                          horizontal: false,
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            for (int i = 0; i < topIndices.length; i++)
                              Expanded(
                                child: _PointColumn(
                                  palette: palette,
                                  pointIndex: topIndices[i],
                                  isTop: true,
                                  isDarkTriangle: i.isEven,
                                  rawCount: _displayRawCount(topIndices[i]),
                                  isSelected: selectedSource == topIndices[i],
                                  isMovableSource:
                                      movableSources.contains(topIndices[i]),
                                  destMoves: destinationMoves[topIndices[i]],
                                  pulseAnimation: pulseAnimation,
                                  onTap: () => onTapPoint(topIndices[i]),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Container(
                        height: 1.2,
                        color: palette.woodFrameDark.withValues(alpha: 0.2),
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            for (int i = 0; i < bottomIndices.length; i++)
                              Expanded(
                                child: _PointColumn(
                                  palette: palette,
                                  pointIndex: bottomIndices[i],
                                  isTop: false,
                                  isDarkTriangle: i.isOdd,
                                  rawCount: _displayRawCount(bottomIndices[i]),
                                  isSelected:
                                      selectedSource == bottomIndices[i],
                                  isMovableSource:
                                      movableSources.contains(bottomIndices[i]),
                                  destMoves:
                                      destinationMoves[bottomIndices[i]],
                                  pulseAnimation: pulseAnimation,
                                  onTap: () => onTapPoint(bottomIndices[i]),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        _PointNumbersRail(
          indices: bottomIndices,
          palette: palette,
          isHomeHalf: isHomeHalf,
        ),
      ],
    );
  }
}

/// Modern, crisp, evenly-spaced tabular Persian point numerals aligned to each point.
class _PointNumbersRail extends StatelessWidget {
  const _PointNumbersRail({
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
                  toPersianDigits(idx + 1),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.0,
                    height: 1.0,
                    letterSpacing: 0.3,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    fontFamilyFallback: const [
                      'Segoe UI',
                      'Vazirmatn',
                      'IRANSans',
                      'Tahoma',
                      'Roboto',
                      'sans-serif',
                    ],
                    color: isHomeHalf
                        ? palette.goldBright
                        : palette.textCream.withValues(alpha: 0.82),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PointColumn extends StatelessWidget {
  const _PointColumn({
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
              math.min(width * 0.94, height / 4.45).clamp(21.0, 40.0);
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
                  painter: _InlaidTrianglePainter(
                    palette: palette,
                    isTop: isTop,
                    isDark: isDarkTriangle,
                    highlightColor: isSelected
                        ? palette.goldBright.withValues(alpha: 0.36)
                        : isDestination
                            ? (isHitDest
                                    ? palette.hitHighlight
                                    : palette.emeraldHighlight)
                                .withValues(alpha: 0.32)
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
                Positioned(
                  top: isTop
                      ? (visibleCount == 0
                          ? 10
                          : math.min(height - checkerSize * 0.78,
                              3 + visibleCount * step * 0.7))
                      : null,
                  bottom: isTop
                      ? null
                      : (visibleCount == 0
                          ? 10
                          : math.min(height - checkerSize * 0.78,
                              3 + visibleCount * step * 0.7)),
                  child: AnimatedBuilder(
                    animation: pulseAnimation,
                    builder: (context, _) {
                      final scale = 0.94 + pulseAnimation.value * 0.12;
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          width: checkerSize * 0.66,
                          height: checkerSize * 0.66,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (isHitDest
                                    ? palette.hitHighlight
                                    : palette.emeraldHighlight)
                                .withValues(alpha: 0.94),
                            border: Border.all(
                              color: palette.goldBright,
                              width: 2.0,
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              isHitDest
                                  ? Icons.gps_fixed_rounded
                                  : Icons.arrow_downward_rounded,
                              size: checkerSize * 0.38,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _WoodenBarColumn extends StatelessWidget {
  const _WoodenBarColumn({
    required this.palette,
    required this.whiteBar,
    required this.blackBar,
    required this.currentPlayer,
    required this.isSelectable,
    required this.isSelected,
    required this.onTap,
  });

  final BoardPalette palette;
  final int whiteBar;
  final int blackBar;
  final Player currentPlayer;
  final bool isSelectable;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('board_bar'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 17),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              palette.woodDarkest,
              palette.woodFrameMid,
              palette.woodDarkest,
            ],
          ),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: isSelected
                ? palette.goldBright
                : isSelectable
                    ? palette.goldAccent
                    : palette.goldDark.withValues(alpha: 0.45),
            width: isSelected ? 2.2 : 1.1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: BrassHingeWidget(),
            ),
            _BarCheckerSlot(
              player: Player.white,
              count: whiteBar,
              isHighlighted:
                  currentPlayer == Player.white && (isSelectable || isSelected),
            ),
            Text(
              'بار',
              style: TextStyle(
                color: palette.goldBright,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            _BarCheckerSlot(
              player: Player.black,
              count: blackBar,
              isHighlighted:
                  currentPlayer == Player.black && (isSelectable || isSelected),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: BrassHingeWidget(),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarCheckerSlot extends StatelessWidget {
  const _BarCheckerSlot({
    required this.player,
    required this.count,
    required this.isHighlighted,
  });

  final Player player;
  final int count;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox(height: 28);
    return CheckerWidget(
      player: player,
      size: 28,
      isSelected: isHighlighted,
      isMovable: isHighlighted,
      badgeCount: count > 1 ? count : null,
    );
  }
}

class _CarvedBearOffTray extends StatelessWidget {
  const _CarvedBearOffTray({
    required this.palette,
    required this.whiteBorneOff,
    required this.blackBorneOff,
    required this.currentPlayer,
    required this.isHighlighted,
    required this.pulseAnimation,
    required this.onTap,
  });

  final BoardPalette palette;
  final int whiteBorneOff;
  final int blackBorneOff;
  final Player currentPlayer;
  final bool isHighlighted;
  final Animation<double> pulseAnimation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final blackActive = isHighlighted && currentPlayer == Player.black;
    final whiteActive = isHighlighted && currentPlayer == Player.white;

    return GestureDetector(
      key: const ValueKey('bear_off_tray'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 17),
        child: Column(
          children: [
            Expanded(
              child: _WoodenBearOffPocket(
                palette: palette,
                label: 'مشکی',
                count: blackBorneOff,
                player: Player.black,
                isHighlighted: blackActive,
                pulseAnimation: pulseAnimation,
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: _WoodenBearOffPocket(
                palette: palette,
                label: 'سفید',
                count: whiteBorneOff,
                player: Player.white,
                isHighlighted: whiteActive,
                pulseAnimation: pulseAnimation,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WoodenBearOffPocket extends StatelessWidget {
  const _WoodenBearOffPocket({
    required this.palette,
    required this.label,
    required this.count,
    required this.player,
    required this.isHighlighted,
    required this.pulseAnimation,
  });

  final BoardPalette palette;
  final String label;
  final int count;
  final Player player;
  final bool isHighlighted;
  final Animation<double> pulseAnimation;

  @override
  Widget build(BuildContext context) {
    final isWhite = player == Player.white;
    return AnimatedBuilder(
      animation: pulseAnimation,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
          decoration: BoxDecoration(
            color: isHighlighted
                ? palette.emeraldHighlight
                    .withValues(alpha: 0.28 + pulseAnimation.value * 0.16)
                : palette.woodDarkest.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isHighlighted
                  ? palette.emeraldBright
                  : palette.goldDark.withValues(alpha: 0.55),
              width: isHighlighted ? 2.0 : 1.0,
            ),
          ),
          child: Column(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 9.5,
                  color: palette.textMuted,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${toPersianDigits(count)}/۱۵',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: isHighlighted ? Colors.white : palette.goldBright,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    for (int i = 0; i < count; i++)
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 0.6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            gradient: LinearGradient(
                              colors: isWhite
                                  ? [
                                      palette.ivoryShadow,
                                      palette.ivoryHighlight,
                                      palette.ivoryShadow,
                                    ]
                                  : [
                                      palette.ebonyShadow,
                                      palette.ebonyHighlight,
                                      palette.ebonyShadow,
                                    ],
                            ),
                            border: Border.all(
                              color: palette.woodDarkest,
                              width: 0.4,
                            ),
                          ),
                        ),
                      ),
                    if (count < 15) Spacer(flex: 15 - count),
                  ],
                ),
              ),
              if (isHighlighted)
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.exit_to_app_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _InlaidTrianglePainter extends CustomPainter {
  const _InlaidTrianglePainter({
    required this.palette,
    required this.isTop,
    required this.isDark,
    this.highlightColor,
  });

  final BoardPalette palette;
  final bool isTop;
  final bool isDark;
  final Color? highlightColor;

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
  }

  @override
  bool shouldRepaint(covariant _InlaidTrianglePainter oldDelegate) =>
      oldDelegate.palette.id != palette.id ||
      oldDelegate.isTop != isTop ||
      oldDelegate.isDark != isDark ||
      oldDelegate.highlightColor != highlightColor;
}
