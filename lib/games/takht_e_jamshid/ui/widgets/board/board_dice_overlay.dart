import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/app_l10n.dart';
import '../../../../../core/theme/board_theme.dart';
import '../../../../../core/widgets/dice_widget.dart';
import '../../../engine/engine.dart';
import '../checker_widget.dart';

/// On-board dice display and interactive Tap-to-Roll overlay positioned over
/// the active player's half of the board (with 180° Tabletop rotation support).
class BoardDiceOverlay extends StatelessWidget {
  const BoardDiceOverlay({
    super.key,
    required this.palette,
    required this.phase,
    required this.currentPlayer,
    required this.rolledDice,
    required this.remainingDice,
    required this.rollSequence,
    required this.rightInset,
    required this.tabletopMode,
    required this.isAiTurn,
    this.onTapRollDice,
    this.onTapOpeningRoll,
  });

  final BoardPalette palette;
  final GamePhase phase;
  final Player currentPlayer;
  final List<int> rolledDice;
  final List<int> remainingDice;
  final int rollSequence;
  final double rightInset;
  final bool tabletopMode;
  final bool isAiTurn;
  final VoidCallback? onTapRollDice;
  final VoidCallback? onTapOpeningRoll;

  @override
  Widget build(BuildContext context) {
    final showBoardRollButton = !isAiTurn &&
        ((phase == GamePhase.openingRoll && onTapOpeningRoll != null) ||
            (phase == GamePhase.waitingForRoll && onTapRollDice != null));
    final showBoardDice = phase == GamePhase.moving && rolledDice.length == 2;
    final activeIsBlack = currentPlayer == Player.black;

    if (!showBoardRollButton && !showBoardDice) {
      return const SizedBox.shrink();
    }

    return Positioned.fill(
      right: rightInset,
      child: Stack(
        children: [
          if (showBoardRollButton)
            Align(
              alignment: phase == GamePhase.openingRoll
                  ? Alignment.center
                  : activeIsBlack
                      ? const Alignment(-0.55, -0.02)
                      : const Alignment(0.55, 0.02),
              child: _OnBoardRollPill(
                palette: palette,
                isOpeningRoll: phase == GamePhase.openingRoll,
                player: currentPlayer,
                rotate180:
                    tabletopMode && phase != GamePhase.openingRoll && activeIsBlack,
                onTap: phase == GamePhase.openingRoll
                    ? onTapOpeningRoll!
                    : onTapRollDice!,
              ),
            ),
          if (showBoardDice)
            IgnorePointer(
              child: Align(
                alignment: activeIsBlack
                    ? const Alignment(-0.55, 0.0)
                    : const Alignment(0.55, 0.0),
                child: Transform.rotate(
                  angle: tabletopMode && activeIsBlack ? math.pi : 0.0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: palette.woodDarkest.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: palette.goldBright.withValues(alpha: 0.65),
                        width: 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.45),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: DiceTray(
                      rolledDice: rolledDice,
                      remainingDice: remainingDice,
                      rollSequence: rollSequence,
                    ),
                  ),
                ),
              ),
            ),
        ],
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
    final en = AppL10n.isEn(context);
    final pill = Directionality(
      textDirection: en ? TextDirection.ltr : TextDirection.rtl,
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
            child: FittedBox(
              fit: BoxFit.scaleDown,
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
                    isOpeningRoll
                        ? (en ? 'Tap for Opening Roll' : 'لمس برای قرعه شروع')
                        : (en ? 'Tap to Roll' : 'لمس برای تاس'),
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
      ),
    );
    return rotate180 ? RotatedBox(quarterTurns: 2, child: pill) : pill;
  }
}
