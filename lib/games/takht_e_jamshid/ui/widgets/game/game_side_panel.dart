import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/board_theme.dart';
import '../../../../../core/utils/persian_text.dart';
import '../../../../../core/widgets/dice_widget.dart';
import '../../../engine/engine.dart';
import '../checker_widget.dart';

/// Narrow vertical side control column designed for landscape mobile thumb-zone
/// ergonomics so the backgammon board occupies maximum screen height.
class GameSidePanel extends StatelessWidget {
  const GameSidePanel({
    super.key,
    required this.palette,
    required this.game,
    required this.match,
    required this.statusText,
    required this.rollSequence,
    required this.isMuted,
    required this.onBack,
    required this.onToggleMute,
    required this.onOpenScoreboard,
    required this.onOpeningRoll,
    required this.onRollDice,
    required this.onUndo,
    required this.onConfirmTurn,
    required this.onReset,
    required this.onEndGame,
    this.tabletopMode = false,
    this.isAiTurn = false,
  });

  final BoardPalette palette;
  final BackgammonGameController game;
  final MatchController match;
  final String statusText;
  final int rollSequence;
  final bool isMuted;
  final VoidCallback onBack;
  final VoidCallback onToggleMute;
  final VoidCallback onOpenScoreboard;
  final VoidCallback onOpeningRoll;
  final VoidCallback onRollDice;
  final VoidCallback onUndo;
  final VoidCallback onConfirmTurn;
  final VoidCallback onReset;
  final VoidCallback onEndGame;
  final bool tabletopMode;
  final bool isAiTurn;

  @override
  Widget build(BuildContext context) {
    final isOpeningRoll = game.phase == GamePhase.openingRoll;
    final canRoll = game.phase == GamePhase.waitingForRoll && !isAiTurn;
    final canUndo = game.canUndo && !isAiTurn;
    final canConfirmTurn = game.canConfirmTurn && !isAiTurn;
    final undoCount = game.undoCount;

    final screenWidth = MediaQuery.sizeOf(context).width;
    final panelWidth = screenWidth < 700 ? 126.0 : 142.0;

    final blackCard = _SidePlayerCard(
      palette: palette,
      player: Player.black,
      name: match.blackName,
      score: match.blackScore,
      isActive: !isOpeningRoll &&
          game.currentPlayer == Player.black &&
          game.phase != GamePhase.gameOver,
    );

    return Container(
      width: panelWidth,
      decoration: BoxDecoration(
        color: palette.woodDarkest.withValues(alpha: 0.94),
        border: BorderDirectional(
          end: BorderSide(
            color: palette.goldAccent.withValues(alpha: 0.48),
            width: 1.1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.38),
            blurRadius: 10,
            offset: const Offset(-2, 0),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 14).clamp(0.0, 2000.0),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top utility & player score cards
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _UtilityIconRow(
                        palette: palette,
                        isMuted: isMuted,
                        onBack: onBack,
                        onToggleMute: onToggleMute,
                        onOpenScoreboard: onOpenScoreboard,
                        onReset: onReset,
                      ),
                      const SizedBox(height: 6),
                      _SidePlayerCard(
                        palette: palette,
                        player: Player.white,
                        name: match.whiteName,
                        score: match.whiteScore,
                        isActive: !isOpeningRoll &&
                            game.currentPlayer == Player.white &&
                            game.phase != GamePhase.gameOver,
                      ),
                      const SizedBox(height: 5),
                      tabletopMode
                          ? RotatedBox(quarterTurns: 2, child: blackCard)
                          : blackCard,
                      const SizedBox(height: 5),
                      Center(
                        child: Text(
                          'هدف ${toPersianDigits(match.targetScore)}',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: palette.goldBright.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Middle dice & multi-line status section
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: palette.woodFrameDark.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: palette.goldDark.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            statusText,
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            softWrap: true,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              height: 1.38,
                              fontWeight: FontWeight.w600,
                              color: palette.textCream,
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: DiceTray(
                              rolledDice: game.rolledDice,
                              remainingDice: game.remainingDice,
                              rollSequence: rollSequence,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bottom thumb-zone action buttons
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isOpeningRoll)
                        SizedBox(
                          height: 36,
                          child: ElevatedButton.icon(
                            key: const ValueKey('opening_roll_button'),
                            onPressed: isAiTurn ? null : onOpeningRoll,
                            style: ElevatedButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(Icons.casino_rounded, size: 16),
                            label: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'قرعه شروع',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        )
                      else
                        SizedBox(
                          height: 36,
                          child: ElevatedButton.icon(
                            key: const ValueKey('roll_dice_button'),
                            onPressed: canRoll ? onRollDice : null,
                            style: ElevatedButton.styleFrom(
                              disabledBackgroundColor:
                                  palette.woodFrameMid.withValues(alpha: 0.52),
                              disabledForegroundColor:
                                  palette.textMuted.withValues(alpha: 0.78),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              elevation: canRoll ? 3 : 0,
                            ),
                            icon: const Icon(Icons.casino_rounded, size: 16),
                            label: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'انداختن تاس',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                      if (canConfirmTurn) ...[
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 34,
                          child: ElevatedButton.icon(
                            key: const ValueKey('confirm_turn_button'),
                            onPressed: onConfirmTurn,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: palette.emeraldHighlight,
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              elevation: 2,
                            ),
                            icon: const Icon(Icons.check_rounded, size: 15),
                            label: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'پایان نوبت',
                                style: TextStyle(fontSize: 11.5),
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 33,
                        child: OutlinedButton.icon(
                          key: const ValueKey('undo_move_button'),
                          onPressed: canUndo ? onUndo : null,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.goldBright,
                            disabledForegroundColor:
                                palette.textMuted.withValues(alpha: 0.42),
                            side: BorderSide(
                              color: canUndo
                                  ? palette.goldBright
                                  : palette.goldDark.withValues(alpha: 0.35),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.undo_rounded, size: 14),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              undoCount > 1
                                  ? 'برگشت (${toPersianDigits(undoCount)})'
                                  : 'برگشت',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      SizedBox(
                        height: 30,
                        child: TextButton.icon(
                          key: const ValueKey('end_game_button'),
                          onPressed: onEndGame,
                          style: TextButton.styleFrom(
                            foregroundColor:
                                Colors.redAccent.shade100.withValues(alpha: 0.92),
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                              side: BorderSide(
                                color: Colors.redAccent.withValues(alpha: 0.35),
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.exit_to_app_rounded, size: 13),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'پایان و بازی جدید',
                              style: TextStyle(fontSize: 10.5),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _UtilityIconRow extends StatelessWidget {
  const _UtilityIconRow({
    required this.palette,
    required this.isMuted,
    required this.onBack,
    required this.onToggleMute,
    required this.onOpenScoreboard,
    required this.onReset,
  });

  final BoardPalette palette;
  final bool isMuted;
  final VoidCallback onBack;
  final VoidCallback onToggleMute;
  final VoidCallback onOpenScoreboard;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _CompactIconButton(
          tooltip: 'صفحه اصلی',
          icon: Icons.home_rounded,
          color: palette.goldBright,
          palette: palette,
          onTap: onBack,
        ),
        _CompactIconButton(
          buttonKey: const ValueKey('mute_sound_button'),
          tooltip: isMuted ? 'روشن کردن صدا' : 'بی‌صدا کردن',
          icon: isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
          color: isMuted
              ? palette.textMuted.withValues(alpha: 0.65)
              : palette.goldBright,
          palette: palette,
          onTap: onToggleMute,
        ),
        _CompactIconButton(
          buttonKey: const ValueKey('scoreboard_button'),
          tooltip: 'جدول امتیاز دست‌ها',
          icon: Icons.leaderboard_rounded,
          color: palette.goldBright,
          palette: palette,
          onTap: onOpenScoreboard,
        ),
        _CompactIconButton(
          buttonKey: const ValueKey('restart_game_button'),
          tooltip: 'شروع مسابقه جدید',
          icon: Icons.refresh_rounded,
          color: palette.goldBright,
          palette: palette,
          onTap: onReset,
        ),
      ],
    );
  }
}

class _CompactIconButton extends StatelessWidget {
  const _CompactIconButton({
    this.buttonKey,
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.palette,
    required this.onTap,
  });

  final Key? buttonKey;
  final String tooltip;
  final IconData icon;
  final Color color;
  final BoardPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        key: buttonKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: palette.woodFrameDark.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: palette.goldAccent.withValues(alpha: 0.45),
              width: 0.8,
            ),
          ),
          child: Icon(icon, size: 15, color: color),
        ),
      ),
    );
  }
}

class _SidePlayerCard extends StatelessWidget {
  const _SidePlayerCard({
    required this.palette,
    required this.player,
    required this.name,
    required this.score,
    required this.isActive,
  });

  final BoardPalette palette;
  final Player player;
  final String name;
  final int score;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: name,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: isActive
              ? palette.woodFrameMid
              : palette.woodFrameDark.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive
                ? palette.goldBright
                : palette.goldDark.withValues(alpha: 0.38),
            width: isActive ? 1.5 : 0.9,
          ),
        ),
        child: Row(
          children: [
            CheckerWidget(player: player, size: 15),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                name,
                maxLines: 2,
                softWrap: true,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1.22,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                  color: isActive ? palette.goldBright : palette.textCream,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: isActive
                    ? palette.goldAccent
                    : palette.woodDarkest.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                toPersianDigits(score),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: isActive ? palette.woodDarkest : palette.textCream,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
