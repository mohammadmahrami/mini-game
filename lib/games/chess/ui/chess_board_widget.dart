import 'package:chess/chess.dart' as ch;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../engine/chess_engine.dart';

/// Returns crisp Unicode chess glyph for [piece].
String chessPieceGlyph(ch.PieceType type, ch.Color color) {
  final isWhite = color == ch.Color.WHITE;
  switch (type) {
    case ch.PieceType.KING:
      return isWhite ? '♔' : '♚';
    case ch.PieceType.QUEEN:
      return isWhite ? '♕' : '♛';
    case ch.PieceType.ROOK:
      return isWhite ? '♖' : '♜';
    case ch.PieceType.BISHOP:
      return isWhite ? '♗' : '♝';
    case ch.PieceType.KNIGHT:
      return isWhite ? '♘' : '♞';
    case ch.PieceType.PAWN:
      return isWhite ? '♙' : '♟';
    default:
      return '';
  }
}

/// Crisp 8×8 responsive Chess board with green legal-move dots, capture rings,
/// last-move highlight, red check glow, and rank/file coordinates (0-9 / a-h).
class ChessBoardWidget extends StatelessWidget {
  const ChessBoardWidget({
    super.key,
    required this.game,
    required this.selectedSquare,
    required this.legalTargets,
    required this.onTapSquare,
    required this.inputEnabled,
  });

  final ChessGameController game;
  final String? selectedSquare;
  final Set<String> legalTargets;
  final ValueChanged<String> onTapSquare;
  final bool inputEnabled;

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final checkSq = game.kingInCheckSquare;
    final lightSq = c.isDark ? const Color(0xFFD7C7AD) : const Color(0xFFF0D9B5);
    final darkSq = c.isDark ? const Color(0xFF7D5C40) : const Color(0xFFB58863);

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.borderStrong, width: 2.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: c.isDark ? 0.55 : 0.2),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              children: [
                for (var r = 0; r < 8; r++)
                  Expanded(
                    child: Row(
                      children: [
                        for (var f = 0; f < 8; f++)
                          Expanded(
                            child: _buildSquare(
                              rank: 8 - r,
                              fileIdx: f,
                              isLight: (r + f).isEven,
                              lightSq: lightSq,
                              darkSq: darkSq,
                              checkSq: checkSq,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSquare({
    required int rank,
    required int fileIdx,
    required bool isLight,
    required Color lightSq,
    required Color darkSq,
    required String? checkSq,
  }) {
    final fileChar = String.fromCharCode(97 + fileIdx);
    final sq = '$fileChar$rank';
    final piece = game.pieceAt(sq);
    final isSelected = selectedSquare == sq;
    final isTarget = legalTargets.contains(sq);
    final isLastMove = game.lastFrom == sq || game.lastTo == sq;
    final isCheckKing = checkSq == sq;

    Color bg = isLight ? lightSq : darkSq;
    if (isLastMove) {
      bg = Color.lerp(bg, const Color(0xFFFFD54F), 0.42)!;
    }
    if (isSelected) {
      bg = Color.lerp(bg, const Color(0xFF00E676), 0.45)!;
    }

    return GestureDetector(
      key: ValueKey('chess_sq_$sq'),
      behavior: HitTestBehavior.opaque,
      onTap: inputEnabled ? () => onTapSquare(sq) : null,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          gradient: isCheckKing
              ? const RadialGradient(
                  colors: [Color(0xFFFF1744), Color(0x88D50000), Colors.transparent],
                  stops: [0.2, 0.7, 1.0],
                )
              : null,
        ),
        child: Stack(
          children: [
            if (fileIdx == 0)
              Positioned(
                top: 1.5,
                left: 2.5,
                child: Text(
                  '$rank',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: isLight ? darkSq : lightSq,
                    height: 1.0,
                  ),
                ),
              ),
            if (rank == 1)
              Positioned(
                bottom: 1.5,
                right: 2.5,
                child: Text(
                  fileChar,
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: isLight ? darkSq : lightSq,
                    height: 1.0,
                  ),
                ),
              ),
            if (piece != null)
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    chessPieceGlyph(piece.type, piece.color),
                    style: TextStyle(
                      fontSize: 32,
                      height: 1.0,
                      color: piece.color == ch.Color.WHITE
                          ? const Color(0xFFFFFFFF)
                          : const Color(0xFF141414),
                      shadows: [
                        Shadow(
                          color: piece.color == ch.Color.WHITE
                              ? Colors.black.withValues(alpha: 0.72)
                              : Colors.white.withValues(alpha: 0.35),
                          blurRadius: 2.5,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (isTarget)
              Center(
                child: Container(
                  key: ValueKey('chess_target_$sq'),
                  width: piece != null ? 36 : 13,
                  height: piece != null ? 36 : 13,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: piece != null
                        ? Colors.transparent
                        : const Color(0xFF00C853).withValues(alpha: 0.65),
                    border: piece != null
                        ? Border.all(
                            color: const Color(0xFF00E676),
                            width: 3.0,
                          )
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
