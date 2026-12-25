import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../engine/engine.dart';
import '../board_theme.dart';
import 'board/board_painters.dart';
import 'board/board_point_column.dart';
import 'board/board_trays.dart';
import 'checker_widget.dart';
import 'dice_widget.dart';
import 'khatam_painter.dart';

export 'board/board_painters.dart' show CheckerFlight;

/// Handcrafted Persian Backgammon board ("تخت جمشید"):
/// - Responsive LayoutBuilder + AspectRatio clamping so checkers stay large and
///   well-proportioned across compact and ultra-wide landscape phones
/// - Cached RepaintBoundary frame/wood grain for 120Hz fluidity
/// - 135ms checker glide + subtle landing ripple
/// - On-board active-turn golden edge glow, inactive half subtle dimming, and
///   accessible Tap-to-Roll dice pill on the active player's side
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
    this.phase = GamePhase.moving,
    this.rolledDice = const [],
    this.remainingDice = const [],
    this.rollSequence = 0,
    this.onTapRollDice,
    this.onTapOpeningRoll,
    this.tabletopMode = false,
    this.isAiTurn = false,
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
  final GamePhase phase;
  final List<int> rolledDice;
  final List<int> remainingDice;
  final int rollSequence;
  final VoidCallback? onTapRollDice;
  final VoidCallback? onTapOpeningRoll;
  final bool tabletopMode;
  final bool isAiTurn;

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

  static const double _barWidth = 38;
  static const double _bearOffWidth = 50;
  static const double _bearOffGap = 6;
  static const double _framePad = 12;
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
    return math.min(colWidth * 0.92, halfPlayHeight / 4.45).clamp(22.0, 42.0);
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
      child: LayoutBuilder(
        builder: (context, outerConstraints) {
          final availW = outerConstraints.maxWidth;
          final availH = outerConstraints.maxHeight;
          // Clamp aspect ratio between 1.38 and 1.92 so the board never stretches
          // overly thin on ultra-wide phones or squashes checkers on compact phones.
          final rawRatio = availH > 0 ? availW / availH : 1.65;
          final clampedRatio = rawRatio.clamp(1.38, 1.92);

          return Center(
            child: AspectRatio(
              aspectRatio: clampedRatio,
              child: Container(
                margin: const EdgeInsets.all(5),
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
                      blurRadius: 16,
                      spreadRadius: 1,
                      offset: const Offset(0, 5),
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
                            final innerSize = Size(
                              constraints.maxWidth,
                              constraints.maxHeight,
                            );
                            final checkerSize = _checkerSizeFor(innerSize);

                            final showTurnCue =
                                widget.phase == GamePhase.waitingForRoll ||
                                    widget.phase == GamePhase.moving;
                            final showBoardRollButton = !widget.isAiTurn &&
                                ((widget.phase == GamePhase.openingRoll &&
                                        widget.onTapOpeningRoll != null) ||
                                    (widget.phase == GamePhase.waitingForRoll &&
                                        widget.onTapRollDice != null));
                            final showBoardDice =
                                widget.phase == GamePhase.moving &&
                                    widget.rolledDice.length == 2;
                            final activeIsBlack =
                                widget.currentPlayer == Player.black;

                            return Stack(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 6,
                                      child: _FramedBoardHalf(
                                        palette: p,
                                        topIndices: const [
                                          12,
                                          13,
                                          14,
                                          15,
                                          16,
                                          17,
                                        ],
                                        bottomIndices: const [
                                          11,
                                          10,
                                          9,
                                          8,
                                          7,
                                          6,
                                        ],
                                        board: widget.board,
                                        selectedSource: widget.selectedSource,
                                        movableSources: widget.movableSources,
                                        destinationMoves:
                                            widget.destinationMoves,
                                        pulseAnimation: _pulseController,
                                        hiddenTopCheckerPoint:
                                            hiddenPointForFlight,
                                        activeTurnPlayer: showTurnCue
                                            ? widget.currentPlayer
                                            : null,
                                        onTapPoint: widget.onTapPoint,
                                      ),
                                    ),
                                    SizedBox(
                                      width: _barWidth,
                                      child: WoodenBarColumn(
                                        palette: p,
                                        whiteBar: widget.board.whiteBar,
                                        blackBar: widget.board.blackBar,
                                        currentPlayer: widget.currentPlayer,
                                        isSelectable: widget.movableSources
                                            .contains(barIndex),
                                        isSelected:
                                            widget.selectedSource == barIndex,
                                        onTap: widget.onTapBar,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 6,
                                      child: _FramedBoardHalf(
                                        palette: p,
                                        topIndices: const [
                                          18,
                                          19,
                                          20,
                                          21,
                                          22,
                                          23,
                                        ],
                                        bottomIndices: const [5, 4, 3, 2, 1, 0],
                                        board: widget.board,
                                        selectedSource: widget.selectedSource,
                                        movableSources: widget.movableSources,
                                        destinationMoves:
                                            widget.destinationMoves,
                                        pulseAnimation: _pulseController,
                                        hiddenTopCheckerPoint:
                                            hiddenPointForFlight,
                                        isHomeHalf: true,
                                        activeTurnPlayer: showTurnCue
                                            ? widget.currentPlayer
                                            : null,
                                        onTapPoint: widget.onTapPoint,
                                      ),
                                    ),
                                    const SizedBox(width: _bearOffGap),
                                    SizedBox(
                                      width: _bearOffWidth,
                                      child: CarvedBearOffTray(
                                        palette: p,
                                        whiteBorneOff:
                                            widget.board.whiteBorneOff,
                                        blackBorneOff:
                                            widget.board.blackBorneOff,
                                        currentPlayer: widget.currentPlayer,
                                        isHighlighted: widget.destinationMoves
                                            .containsKey(bearOffIndex),
                                        showTurnHalo: showTurnCue,
                                        rotateBlackPocket: widget.tabletopMode,
                                        pulseAnimation: _pulseController,
                                        onTap: widget.onTapBearOff,
                                      ),
                                    ),
                                  ],
                                ),
                                // On-board Tap-to-Roll pill positioned on the
                                // active player's half for effortless 2-player reach.
                                if (showBoardRollButton)
                                  Positioned.fill(
                                    right: _bearOffWidth + _bearOffGap,
                                    child: Align(
                                      alignment: widget.phase ==
                                              GamePhase.openingRoll
                                          ? Alignment.center
                                          : activeIsBlack
                                              ? const Alignment(-0.55, -0.02)
                                              : const Alignment(0.55, 0.02),
                                      child: _OnBoardRollPill(
                                        palette: p,
                                        isOpeningRoll: widget.phase ==
                                            GamePhase.openingRoll,
                                        player: widget.currentPlayer,
                                        rotate180: widget.tabletopMode &&
                                            widget.phase !=
                                                GamePhase.openingRoll &&
                                            activeIsBlack,
                                        onTap: widget.phase ==
                                                GamePhase.openingRoll
                                            ? widget.onTapOpeningRoll!
                                            : widget.onTapRollDice!,
                                      ),
                                    ),
                                  ),
                                // Compact non-blocking on-board dice display
                                // during the active player's moving phase.
                                if (showBoardDice)
                                  Positioned.fill(
                                    right: _bearOffWidth + _bearOffGap,
                                    child: IgnorePointer(
                                      child: Align(
                                        alignment: activeIsBlack
                                            ? const Alignment(-0.55, 0.0)
                                            : const Alignment(0.55, 0.0),
                                        child: Transform.rotate(
                                          angle: widget.tabletopMode &&
                                                  activeIsBlack
                                              ? math.pi
                                              : 0.0,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: p.woodDarkest
                                                  .withValues(alpha: 0.78),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: p.goldBright
                                                    .withValues(alpha: 0.65),
                                                width: 1.0,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.45),
                                                  blurRadius: 8,
                                                ),
                                              ],
                                            ),
                                            child: DiceTray(
                                              rolledDice: widget.rolledDice,
                                              remainingDice:
                                                  widget.remainingDice,
                                              rollSequence: widget.rollSequence,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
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
                                            painter: LandingRipplePainter(
                                              center: center,
                                              baseRadius: checkerSize * 0.52,
                                              progress: Curves.easeOutCubic
                                                  .transform(
                                                _landingController.value,
                                              ),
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
                                      final arcLift =
                                          -math.sin(t * math.pi) * 11.0;
                                      final scale =
                                          1.0 + math.sin(t * math.pi) * 0.08;
                                      final pos = Offset(
                                        start.dx + (end.dx - start.dx) * t,
                                        start.dy +
                                            (end.dy - start.dy) * t +
                                            arcLift,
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
            ),
          );
        },
      ),
    );
  }
}

class _OnBoardRollPill extends StatelessWidget {
  const _OnBoardRollPill({
    required this.palette,
    required this.isOpeningRoll,
    required this.player,
    required this.rotate180,
    required this.onTap,
  });

  final BoardPalette palette;
  final bool isOpeningRoll;
  final Player player;
  final bool rotate180;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pill = Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const ValueKey('board_tap_to_roll_button'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  palette.goldBright,
                  palette.goldAccent,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.78),
                width: 1.3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.55),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: palette.goldBright.withValues(alpha: 0.45),
                  blurRadius: 14,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isOpeningRoll) ...[
                  CheckerWidget(player: player, size: 17),
                  const SizedBox(width: 6),
                ],
                Icon(
                  Icons.casino_rounded,
                  size: 18,
                  color: palette.woodDarkest,
                ),
                const SizedBox(width: 6),
                Text(
                  isOpeningRoll ? 'لمس برای قرعه شروع' : 'لمس برای تاس',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: palette.woodDarkest,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return rotate180 ? RotatedBox(quarterTurns: 2, child: pill) : pill;
  }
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
    this.activeTurnPlayer,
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
  final Player? activeTurnPlayer;

  int _displayRawCount(int idx) {
    final raw = board.points[idx];
    if (hiddenTopCheckerPoint == idx && raw != 0) {
      return raw > 0 ? raw - 1 : raw + 1;
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final dimTop = activeTurnPlayer == Player.white;
    final dimBottom = activeTurnPlayer == Player.black;

    return Column(
      children: [
        PointNumbersRail(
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
                        child: Stack(
                          children: [
                            Row(
                              children: [
                                for (int i = 0; i < topIndices.length; i++)
                                  Expanded(
                                    child: BoardPointColumn(
                                      palette: palette,
                                      pointIndex: topIndices[i],
                                      isTop: true,
                                      isDarkTriangle: i.isEven,
                                      rawCount: _displayRawCount(topIndices[i]),
                                      isSelected:
                                          selectedSource == topIndices[i],
                                      isMovableSource: movableSources
                                          .contains(topIndices[i]),
                                      destMoves:
                                          destinationMoves[topIndices[i]],
                                      pulseAnimation: pulseAnimation,
                                      onTap: () => onTapPoint(topIndices[i]),
                                    ),
                                  ),
                              ],
                            ),
                            if (dimTop)
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: ColoredBox(
                                    color: Colors.black.withValues(alpha: 0.12),
                                  ),
                                ),
                              ),
                            if (activeTurnPlayer == Player.black)
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                height: 3.0,
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          palette.goldBright
                                              .withValues(alpha: 0.2),
                                          palette.goldBright,
                                          palette.goldBright
                                              .withValues(alpha: 0.2),
                                        ],
                                      ),
                                    ),
                                  ),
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
                        child: Stack(
                          children: [
                            Row(
                              children: [
                                for (int i = 0; i < bottomIndices.length; i++)
                                  Expanded(
                                    child: BoardPointColumn(
                                      palette: palette,
                                      pointIndex: bottomIndices[i],
                                      isTop: false,
                                      isDarkTriangle: i.isOdd,
                                      rawCount:
                                          _displayRawCount(bottomIndices[i]),
                                      isSelected:
                                          selectedSource == bottomIndices[i],
                                      isMovableSource: movableSources
                                          .contains(bottomIndices[i]),
                                      destMoves:
                                          destinationMoves[bottomIndices[i]],
                                      pulseAnimation: pulseAnimation,
                                      onTap: () => onTapPoint(bottomIndices[i]),
                                    ),
                                  ),
                              ],
                            ),
                            if (dimBottom)
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: ColoredBox(
                                    color: Colors.black.withValues(alpha: 0.12),
                                  ),
                                ),
                              ),
                            if (activeTurnPlayer == Player.white)
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                height: 3.0,
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          palette.goldBright
                                              .withValues(alpha: 0.2),
                                          palette.goldBright,
                                          palette.goldBright
                                              .withValues(alpha: 0.2),
                                        ],
                                      ),
                                    ),
                                  ),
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
        PointNumbersRail(
          indices: bottomIndices,
          palette: palette,
          isHomeHalf: isHomeHalf,
        ),
      ],
    );
  }
}
