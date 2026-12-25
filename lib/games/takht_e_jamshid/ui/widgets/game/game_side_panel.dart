import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/app_l10n.dart';
import '../../../../../core/theme/board_theme.dart';
import '../../../../../core/widgets/dice_widget.dart';
import '../../../engine/engine.dart';
import '../checker_widget.dart';

/// Ultra-compact vertical side control rail for landscape mobile phones.
/// Secondary actions (Sound, Scoreboard, New Match, End Game) live inside a
/// tidy icon menu so the backgammon board occupies maximum screen width/height.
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
    final en = AppL10n.isEn(context);
    final isOpeningRoll = game.phase == GamePhase.openingRoll;
    final canRoll = game.phase == GamePhase.waitingForRoll && !isAiTurn;
    final canUndo = game.canUndo && !isAiTurn;
    final canConfirmTurn = game.canConfirmTurn && !isAiTurn;
    final undoCount = game.undoCount;

    final screenWidth = MediaQuery.sizeOf(context).width;
    final panelWidth = screenWidth < 700 ? 104.0 : 116.0;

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
            color: palette.goldAccent.withValues(alpha: 0.45),
            width: 1.0,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.36),
            blurRadius: 8,
            offset: const Offset(-2, 0),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 12).clamp(0.0, 2000.0),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top compact nav + overflow menu + player scores
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _CompactIconButton(
                            buttonKey: const ValueKey('game_home_button'),
                            tooltip: en ? 'Lobby' : 'صفحه بازی',
                            icon: Icons.home_rounded,
                            color: palette.goldBright,
                            palette: palette,
                            onTap: onBack,
                          ),
                          _CompactIconButton(
                            buttonKey: const ValueKey('scoreboard_button'),
                            tooltip: en ? 'Scoreboard' : 'جدول امتیاز',
                            icon: Icons.leaderboard_rounded,
                            color: palette.goldBright,
                            palette: palette,
                            onTap: onOpenScoreboard,
                          ),
                          _CompactMenuButton(
                            palette: palette,
                            isMuted: isMuted,
                            en: en,
                            onToggleMute: onToggleMute,
                            onReset: onReset,
                            onEndGame: onEndGame,
                          ),
                        ],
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
                      const SizedBox(height: 4),
                      tabletopMode
                          ? RotatedBox(quarterTurns: 2, child: blackCard)
                          : blackCard,
                      const SizedBox(height: 4),
                      Center(
                        child: Text(
                          en
                              ? 'Target ${match.targetScore}'
                              : 'هدف ${match.targetScore}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: palette.goldBright.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Middle compact status + dice tray
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: palette.woodFrameDark.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: palette.goldDark.withValues(alpha: 0.42),
                            ),
                          ),
                          child: Text(
                            statusText,
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            softWrap: true,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9.5,
                              height: 1.32,
                              fontWeight: FontWeight.w600,
                              color: palette.textCream,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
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

                  // Bottom thumb-zone primary buttons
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
                                  const EdgeInsets.symmetric(horizontal: 4),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(Icons.casino_rounded, size: 15),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                en ? 'Open Roll' : 'قرعه شروع',
                                style: const TextStyle(fontSize: 11.5),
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
                                  const EdgeInsets.symmetric(horizontal: 4),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              elevation: canRoll ? 3 : 0,
                            ),
                            icon: const Icon(Icons.casino_rounded, size: 15),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                en ? 'Roll' : 'تاس',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                      if (canConfirmTurn) ...[
                        const SizedBox(height: 5),
                        SizedBox(
                          height: 33,
                          child: ElevatedButton.icon(
                            key: const ValueKey('confirm_turn_button'),
                            onPressed: onConfirmTurn,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: palette.emeraldHighlight,
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              elevation: 2,
                            ),
                            icon: const Icon(Icons.check_rounded, size: 14),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                en ? 'End Turn' : 'پایان نوبت',
                                style: const TextStyle(fontSize: 11),
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 5),
                      SizedBox(
                        height: 32,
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
                            padding: const EdgeInsets.symmetric(horizontal: 4),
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
                                  ? (en ? 'Undo ($undoCount)' : 'برگشت ($undoCount)')
                                  : (en ? 'Undo' : 'برگشت'),
                              style: const TextStyle(fontSize: 11),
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

class _CompactMenuButton extends StatelessWidget {
  const _CompactMenuButton({
    required this.palette,
    required this.isMuted,
    required this.en,
    required this.onToggleMute,
    required this.onReset,
    required this.onEndGame,
  });

  final BoardPalette palette;
  final bool isMuted;
  final bool en;
  final VoidCallback onToggleMute;
  final VoidCallback onReset;
  final VoidCallback onEndGame;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      key: const ValueKey('game_menu_button'),
      tooltip: en ? 'More' : 'منو',
      color: palette.woodDarkest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: palette.goldAccent.withValues(alpha: 0.45)),
      ),
      onSelected: (value) {
        switch (value) {
          case 'mute':
            onToggleMute();
          case 'reset':
            onReset();
          case 'end':
            onEndGame();
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          key: const ValueKey('menu_mute_item'),
          value: 'mute',
          child: Row(
            children: [
              Icon(
                isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                size: 18,
                color: palette.goldBright,
              ),
              const SizedBox(width: 8),
              Text(
                isMuted
                    ? (en ? 'Unmute Sound' : 'روشن کردن صدا')
                    : (en ? 'Mute Sound' : 'بی‌صدا کردن'),
                style: TextStyle(color: palette.textCream, fontSize: 12.5),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          key: const ValueKey('menu_restart_item'),
          value: 'reset',
          child: Row(
            children: [
              Icon(Icons.refresh_rounded, size: 18, color: palette.goldBright),
              const SizedBox(width: 8),
              Text(
                en ? 'Restart Match' : 'شروع مسابقه جدید',
                style: TextStyle(color: palette.textCream, fontSize: 12.5),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          key: const ValueKey('menu_end_item'),
          value: 'end',
          child: Row(
            children: [
              Icon(Icons.exit_to_app_rounded,
                  size: 18, color: Colors.redAccent.shade200),
              const SizedBox(width: 8),
              Text(
                en ? 'End & New Game' : 'پایان و بازی جدید',
                style: TextStyle(
                  color: Colors.redAccent.shade100,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      ],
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
        child: Icon(Icons.more_vert_rounded, size: 16, color: palette.goldBright),
      ),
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
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        decoration: BoxDecoration(
          color: isActive
              ? palette.woodFrameMid
              : palette.woodFrameDark.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: isActive
                ? palette.goldBright
                : palette.goldDark.withValues(alpha: 0.38),
            width: isActive ? 1.5 : 0.9,
          ),
        ),
        child: Row(
          children: [
            CheckerWidget(player: player, size: 14),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                  color: isActive ? palette.goldBright : palette.textCream,
                ),
              ),
            ),
            const SizedBox(width: 3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: isActive
                    ? palette.goldAccent
                    : palette.woodDarkest.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                '$score',
                style: TextStyle(
                  fontSize: 10.5,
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
