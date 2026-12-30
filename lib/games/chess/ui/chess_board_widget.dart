import 'package:chess/chess.dart' as ch;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../engine/chess_engine.dart';
import 'chess_pieces_painter.dart';
import 'chess_style.dart';

/// Modern, tournament-grade 8×8 Chess board featuring a beveled outer frame,
/// crisp coordinates along the rim, smooth sliding move animations, board
/// orientation flip (for playing Black), hint highlights, last-move and
/// selection highlights, outer capture rings, check glow, and uniform vector
/// Chess pieces.
class ChessBoardWidget extends StatefulWidget {
  const ChessBoardWidget({
    super.key,
    required this.game,
    required this.selectedSquare,
    required this.legalTargets,
    required this.onTapSquare,
    required this.inputEnabled,
    this.visualSettings = const ChessVisualSettings(),
    this.flipped = false,
    this.hintFrom,
    this.hintTo,
  });

  final ChessGameController game;
  final String? selectedSquare;
  final Set<String> legalTargets;
  final ValueChanged<String> onTapSquare;
  final bool inputEnabled;
  final ChessVisualSettings visualSettings;
  final bool flipped;
  final String? hintFrom;
  final String? hintTo;

  @override
  State<ChessBoardWidget> createState() => _ChessBoardWidgetState();
}

class _ChessBoardWidgetState extends State<ChessBoardWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _moveAnim;
  String? _animFrom;
  String? _animTo;
  ch.Piece? _animPiece;
  int _lastHalfMoveCount = 0;

  @override
  void initState() {
    super.initState();
    _lastHalfMoveCount = widget.game.halfMoveCount;
    _moveAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() {
            _animFrom = null;
            _animTo = null;
            _animPiece = null;
          });
        }
      });
  }

  @override
  void didUpdateWidget(covariant ChessBoardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nowCount = widget.game.halfMoveCount;
    final from = widget.game.lastFrom;
    final to = widget.game.lastTo;
    if (nowCount > _lastHalfMoveCount && from != null && to != null) {
      final piece = widget.game.pieceAt(to);
      if (piece != null) {
        _animFrom = from;
        _animTo = to;
        _animPiece = piece;
        _moveAnim.forward(from: 0);
      }
    } else if (nowCount < _lastHalfMoveCount) {
      _moveAnim.stop();
      _animFrom = null;
      _animTo = null;
      _animPiece = null;
    }
    _lastHalfMoveCount = nowCount;
  }

  @override
  void dispose() {
    _moveAnim.dispose();
    super.dispose();
  }

  (int row, int col) _squareToGrid(String sq) {
    final file = sq.codeUnitAt(0) - 97; // 0..7 (a..h)
    final rank = (sq.codeUnitAt(1) - 48).clamp(1, 8); // 1..8
    if (widget.flipped) {
      return (rank - 1, 7 - file);
    }
    return (8 - rank, file);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final boardTheme = widget.visualSettings.boardTheme;
    final checkSq = widget.game.kingInCheckSquare;

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              boardTheme.frameInner,
              boardTheme.frameOuter,
            ],
          ),
          border: Border.all(
            color: boardTheme.frameTrim.withValues(alpha: 0.72),
            width: 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: c.isDark ? 0.55 : 0.28),
              blurRadius: 18,
              spreadRadius: 1,
              offset: const Offset(0, 7),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cellSize = constraints.maxWidth / 8;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // Outer rank labels (1..8 or 8..1 when flipped)
                  for (var r = 0; r < 8; r++)
                    Positioned(
                      left: -11,
                      top: (constraints.maxHeight / 8) * r,
                      height: constraints.maxHeight / 8,
                      width: 10,
                      child: Center(
                        child: Text(
                          '${widget.flipped ? (r + 1) : (8 - r)}',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w700,
                            color: boardTheme.coordColor.withValues(alpha: 0.9),
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                  // Outer file labels (a..h or h..a when flipped)
                  for (var f = 0; f < 8; f++)
                    Positioned(
                      bottom: -11.5,
                      left: (constraints.maxWidth / 8) * f,
                      width: constraints.maxWidth / 8,
                      height: 10,
                      child: Center(
                        child: Text(
                          String.fromCharCode(
                            widget.flipped ? (104 - f) : (97 + f),
                          ),
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w700,
                            color: boardTheme.coordColor.withValues(alpha: 0.9),
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                  // Inner 8×8 beveled grid
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: boardTheme.frameTrim.withValues(alpha: 0.45),
                        width: 1.1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: Stack(
                        children: [
                          Column(
                            children: [
                              for (var r = 0; r < 8; r++)
                                Expanded(
                                  child: Row(
                                    children: [
                                      for (var f = 0; f < 8; f++)
                                        Expanded(
                                          child: _buildSquare(
                                            rank: widget.flipped
                                                ? (r + 1)
                                                : (8 - r),
                                            fileIdx:
                                                widget.flipped ? (7 - f) : f,
                                            isLight: (r + f).isEven,
                                            boardTheme: boardTheme,
                                            checkSq: checkSq,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          // Smooth sliding piece overlay for the latest move (RepaintBoundary cached)
                          if (_animFrom != null &&
                              _animTo != null &&
                              _animPiece != null)
                            AnimatedBuilder(
                              animation: _moveAnim,
                              child: RepaintBoundary(
                                child: IgnorePointer(
                                  child: Padding(
                                    padding: const EdgeInsets.all(2.0),
                                    child: ChessPieceWidget(
                                      type: _animPiece!.type,
                                      color: _animPiece!.color,
                                      style: widget.visualSettings.pieceStyle,
                                      colorSet:
                                          widget.visualSettings.pieceColorSet,
                                    ),
                                  ),
                                ),
                              ),
                              builder: (_, pieceChild) {
                                final t = Curves.easeOutCubic
                                    .transform(_moveAnim.value);
                                final start = _squareToGrid(_animFrom!);
                                final end = _squareToGrid(_animTo!);
                                final row =
                                    start.$1 + (end.$1 - start.$1) * t;
                                final col =
                                    start.$2 + (end.$2 - start.$2) * t;
                                return Positioned(
                                  left: col * cellSize,
                                  top: row * cellSize,
                                  width: cellSize,
                                  height: cellSize,
                                  child: pieceChild!,
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSquare({
    required int rank,
    required int fileIdx,
    required bool isLight,
    required ChessBoardTheme boardTheme,
    required String? checkSq,
  }) {
    final fileChar = String.fromCharCode(97 + fileIdx);
    final sq = '$fileChar$rank';
    final piece = widget.game.pieceAt(sq);
    final isHiddenForAnim =
        _animTo == sq && _moveAnim.isAnimating && _animPiece != null;
    final isSelected = widget.selectedSquare == sq;
    final isTarget = widget.legalTargets.contains(sq);
    final isLastMove = widget.game.lastFrom == sq || widget.game.lastTo == sq;
    final isHint = widget.hintFrom == sq || widget.hintTo == sq;
    final isCheckKing = checkSq == sq;

    Color bg = isLight ? boardTheme.lightSquare : boardTheme.darkSquare;
    if (isLastMove) {
      bg = Color.lerp(bg, boardTheme.lastMoveColor, isLight ? 0.36 : 0.40)!;
    }
    if (isHint) {
      bg = Color.lerp(bg, const Color(0xFFFFB300), 0.48)!;
    }
    if (isSelected) {
      bg = Color.lerp(bg, boardTheme.selectedColor, 0.46)!;
    }

    return GestureDetector(
      key: ValueKey('chess_sq_$sq'),
      behavior: HitTestBehavior.opaque,
      onTap: widget.inputEnabled ? () => widget.onTapSquare(sq) : null,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          gradient: isCheckKing
              ? const RadialGradient(
                  colors: [
                    Color(0xFFFF1744),
                    Color(0x99D50000),
                    Colors.transparent,
                  ],
                  stops: [0.15, 0.65, 1.0],
                )
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(bg, Colors.white, isLight ? 0.06 : 0.04)!,
                    Color.lerp(bg, Colors.black, 0.03)!,
                  ],
                ),
          border: isSelected
              ? Border.all(
                  color: boardTheme.selectedColor.withValues(alpha: 0.95),
                  width: 2.0,
                )
              : (isHint
                  ? Border.all(
                      color: const Color(0xFFFFD54F),
                      width: 2.2,
                    )
                  : null),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (isTarget && piece != null)
              Padding(
                padding: const EdgeInsets.all(2.5),
                child: DecoratedBox(
                  key: ValueKey('chess_target_$sq'),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: boardTheme.selectedColor.withValues(alpha: 0.85),
                      width: 3.2,
                    ),
                  ),
                ),
              ),
            if (piece != null && !isHiddenForAnim)
              Padding(
                padding: const EdgeInsets.all(2.0),
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 140),
                  scale: isSelected ? 1.09 : 1.0,
                  curve: Curves.easeOutBack,
                  child: ChessPieceWidget(
                    type: piece.type,
                    color: piece.color,
                    style: widget.visualSettings.pieceStyle,
                    colorSet: widget.visualSettings.pieceColorSet,
                  ),
                ),
              ),
            if (isTarget && piece == null)
              Center(
                child: FractionallySizedBox(
                  widthFactor: 0.30,
                  heightFactor: 0.30,
                  child: DecoratedBox(
                    key: ValueKey('chess_target_$sq'),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          Colors.black.withValues(alpha: isLight ? 0.22 : 0.28),
                      border: Border.all(
                        color: boardTheme.selectedColor.withValues(alpha: 0.85),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Compact live 6-piece preview strip used in lobby and style picker.
class ChessStylePreviewStrip extends StatelessWidget {
  const ChessStylePreviewStrip({
    super.key,
    required this.settings,
  });

  final ChessVisualSettings settings;

  static const _sampleTypes = [
    ch.PieceType.KING,
    ch.PieceType.QUEEN,
    ch.PieceType.ROOK,
    ch.PieceType.BISHOP,
    ch.PieceType.KNIGHT,
    ch.PieceType.PAWN,
  ];

  @override
  Widget build(BuildContext context) {
    final t = settings.boardTheme;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [t.frameInner, t.frameOuter],
        ),
        border:
            Border.all(color: t.frameTrim.withValues(alpha: 0.65), width: 1.4),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  for (var i = 0; i < _sampleTypes.length; i++)
                    Expanded(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          color: i.isEven ? t.lightSquare : t.darkSquare,
                          padding: const EdgeInsets.all(2.5),
                          child: ChessPieceWidget(
                            type: _sampleTypes[i],
                            color: ch.Color.BLACK,
                            style: settings.pieceStyle,
                            colorSet: settings.pieceColorSet,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Row(
                children: [
                  for (var i = 0; i < _sampleTypes.length; i++)
                    Expanded(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          color: i.isOdd ? t.lightSquare : t.darkSquare,
                          padding: const EdgeInsets.all(2.5),
                          child: ChessPieceWidget(
                            type: _sampleTypes[i],
                            color: ch.Color.WHITE,
                            style: settings.pieceStyle,
                            colorSet: settings.pieceColorSet,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
