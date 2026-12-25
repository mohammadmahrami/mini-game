import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../engine/othello_engine.dart';

/// Clean 8×8 emerald Othello / Reversi board with smooth disc flip animation
/// and crisp green legal-move indicator dots (+ optional flip-count preview).
class OthelloBoardWidget extends StatelessWidget {
  const OthelloBoardWidget({
    super.key,
    required this.game,
    required this.onTapCell,
    required this.inputEnabled,
    this.showFlipPreview = true,
  });

  final OthelloController game;
  final void Function(int row, int col) onTapCell;
  final bool inputEnabled;
  final bool showFlipPreview;

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final legalMap = inputEnabled ? game.currentLegalMoves : const <OthelloCell, List<OthelloCell>>{};

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: c.isDark ? const Color(0xFF0A472F) : const Color(0xFF0F6B46),
          border: Border.all(color: c.borderStrong, width: 2.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: c.isDark ? 0.55 : 0.2),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        padding: const EdgeInsets.all(4),
        child: Column(
          children: [
            for (var r = 0; r < othelloSize; r++)
              Expanded(
                child: Row(
                  children: [
                    for (var col = 0; col < othelloSize; col++)
                      Expanded(
                        child: _OthelloCellTile(
                          row: r,
                          col: col,
                          disc: game.cellAt(r, col),
                          flipCount: legalMap[OthelloCell(r, col)]?.length,
                          showFlipPreview: showFlipPreview,
                          onTap: legalMap.containsKey(OthelloCell(r, col))
                              ? () => onTapCell(r, col)
                              : null,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OthelloCellTile extends StatelessWidget {
  const _OthelloCellTile({
    required this.row,
    required this.col,
    required this.disc,
    required this.flipCount,
    required this.showFlipPreview,
    required this.onTap,
  });

  final int row;
  final int col;
  final OthelloPlayer? disc;
  final int? flipCount;
  final bool showFlipPreview;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isAlt = (row + col).isEven;
    return GestureDetector(
      key: ValueKey('othello_cell_${row}_$col'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: isAlt ? const Color(0xFF137A50) : const Color(0xFF0E6A45),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Center(
          child: disc != null
              ? AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: _OthelloDisc(
                    key: ValueKey('disc_${row}_${col}_${disc!.name}'),
                    player: disc!,
                  ),
                )
              : flipCount != null
                  ? Container(
                      key: ValueKey('othello_legal_${row}_$col'),
                      width: showFlipPreview ? 22 : 13,
                      height: showFlipPreview ? 22 : 13,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF00E676).withValues(alpha: 0.34),
                        border: Border.all(
                          color: const Color(0xFF69F0AE),
                          width: 1.6,
                        ),
                      ),
                      child: showFlipPreview
                          ? Center(
                              child: Text(
                                '$flipCount',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  height: 1.0,
                                ),
                              ),
                            )
                          : null,
                    )
                  : const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _OthelloDisc extends StatelessWidget {
  const _OthelloDisc({super.key, required this.player});

  final OthelloPlayer player;

  @override
  Widget build(BuildContext context) {
    final isBlack = player == OthelloPlayer.black;
    return FractionallySizedBox(
      widthFactor: 0.80,
      heightFactor: 0.80,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.32, -0.32),
            colors: isBlack
                ? const [Color(0xFF555555), Color(0xFF1F1F1F), Color(0xFF0A0A0A)]
                : const [Color(0xFFFFFFFF), Color(0xFFEDEDED), Color(0xFFCFCFCF)],
          ),
          border: Border.all(
            color: isBlack ? const Color(0xFF666666) : const Color(0xFFFFFFFF),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.42),
              blurRadius: 3.5,
              offset: const Offset(0, 1.8),
            ),
          ],
        ),
      ),
    );
  }
}
