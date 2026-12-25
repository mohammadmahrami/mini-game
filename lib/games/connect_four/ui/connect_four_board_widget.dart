import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../engine/connect_four_engine.dart';

const Color c4Red = Color(0xFFE53935);
const Color c4Yellow = Color(0xFFFFC107);

/// Interactive 7×6 Connect 4 grid with crisp animated falling discs and
/// glowing 4-in-a-row winning line highlights.
class ConnectFourBoardWidget extends StatelessWidget {
  const ConnectFourBoardWidget({
    super.key,
    required this.game,
    required this.onTapColumn,
    required this.inputEnabled,
  });

  final ConnectFourController game;
  final ValueChanged<int> onTapColumn;
  final bool inputEnabled;

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final winSet = game.winningCells.toSet();
    final boardBg = c.isDark ? const Color(0xFF15326B) : const Color(0xFF1D4ED8);

    return AspectRatio(
      aspectRatio: c4Cols / c4Rows,
      child: Container(
        decoration: BoxDecoration(
          color: boardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: c.isDark ? c.borderStrong : const Color(0xFF1E3A8A),
            width: 2.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: c.isDark ? 0.55 : 0.22),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(6),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cellW = constraints.maxWidth / c4Cols;
            final cellH = constraints.maxHeight / c4Rows;

            return Row(
              children: [
                for (var col = 0; col < c4Cols; col++)
                  Expanded(
                    child: GestureDetector(
                      key: ValueKey('c4_col_$col'),
                      behavior: HitTestBehavior.opaque,
                      onTap: inputEnabled && !game.isGameOver && game.legalColumns.contains(col)
                          ? () => onTapColumn(col)
                          : null,
                      child: Stack(
                        children: [
                          // Empty slot cutouts
                          for (var row = 0; row < c4Rows; row++)
                            Positioned(
                              top: row * cellH + cellH * 0.1,
                              left: cellW * 0.1,
                              width: cellW * 0.8,
                              height: cellH * 0.8,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: c.bgBottom.withValues(alpha: 0.9),
                                ),
                              ),
                            ),
                          // Animated discs
                          for (var row = 0; row < c4Rows; row++)
                            if (game.cellAt(row, col) != null)
                              AnimatedPositioned(
                                key: ValueKey('c4_disc_${row}_$col'),
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.bounceOut,
                                top: row * cellH + cellH * 0.08,
                                left: cellW * 0.08,
                                width: cellW * 0.84,
                                height: cellH * 0.84,
                                child: _C4Disc(
                                  player: game.cellAt(row, col)!,
                                  isWinner: winSet.contains(C4Cell(row, col)),
                                ),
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
    );
  }
}

class _C4Disc extends StatelessWidget {
  const _C4Disc({
    required this.player,
    required this.isWinner,
  });

  final C4Player player;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    final base = player == C4Player.one ? c4Red : c4Yellow;
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.3, -0.35),
          colors: [
            Color.lerp(base, Colors.white, 0.42)!,
            base,
            Color.lerp(base, Colors.black, 0.25)!,
          ],
        ),
        border: Border.all(
          color: isWinner ? Colors.white : base.withValues(alpha: 0.5),
          width: isWinner ? 3.2 : 1.0,
        ),
        boxShadow: [
          if (isWinner)
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.85),
              blurRadius: 12,
              spreadRadius: 1.8,
            ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 3,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
    );
  }
}
