import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/app_l10n.dart';
import '../../../../../core/theme/board_theme.dart';
import '../../../engine/engine.dart';
import '../checker_widget.dart';
import '../khatam_painter.dart';

/// Center carved wooden bar holding hit checkers and miniature brass hinges.
class WoodenBarColumn extends StatelessWidget {
  const WoodenBarColumn({
    super.key,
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
              AppL10n.t(context, 'بار', 'BAR'),
              style: TextStyle(
                color: palette.goldBright,
                fontSize: 9.5,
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

/// Carved side tray displaying borne-off checkers for Black (top) and White (bottom).
class CarvedBearOffTray extends StatelessWidget {
  const CarvedBearOffTray({
    super.key,
    required this.palette,
    required this.whiteBorneOff,
    required this.blackBorneOff,
    required this.currentPlayer,
    required this.isHighlighted,
    required this.pulseAnimation,
    required this.onTap,
    this.showTurnHalo = true,
    this.rotateBlackPocket = false,
  });

  final BoardPalette palette;
  final int whiteBorneOff;
  final int blackBorneOff;
  final Player currentPlayer;
  final bool isHighlighted;
  final Animation<double> pulseAnimation;
  final VoidCallback onTap;
  final bool showTurnHalo;
  final bool rotateBlackPocket;

  @override
  Widget build(BuildContext context) {
    final blackActive = isHighlighted && currentPlayer == Player.black;
    final whiteActive = isHighlighted && currentPlayer == Player.white;
    final blackTurn = showTurnHalo && currentPlayer == Player.black;
    final whiteTurn = showTurnHalo && currentPlayer == Player.white;

    final blackPocket = _WoodenBearOffPocket(
      palette: palette,
      label: AppL10n.t(context, 'مشکی', 'Black'),
      count: blackBorneOff,
      player: Player.black,
      isHighlighted: blackActive,
      isTurnOwner: blackTurn,
      isDimmed: showTurnHalo && !blackTurn,
      pulseAnimation: pulseAnimation,
    );

    return GestureDetector(
      key: const ValueKey('bear_off_tray'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 17),
        child: Column(
          children: [
            Expanded(
              child: rotateBlackPocket
                  ? RotatedBox(quarterTurns: 2, child: blackPocket)
                  : blackPocket,
            ),
            const SizedBox(height: 6),
            Expanded(
              child: _WoodenBearOffPocket(
                palette: palette,
                label: AppL10n.t(context, 'سفید', 'White'),
                count: whiteBorneOff,
                player: Player.white,
                isHighlighted: whiteActive,
                isTurnOwner: whiteTurn,
                isDimmed: showTurnHalo && !whiteTurn,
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
    required this.isTurnOwner,
    required this.isDimmed,
    required this.pulseAnimation,
  });

  final BoardPalette palette;
  final String label;
  final int count;
  final Player player;
  final bool isHighlighted;
  final bool isTurnOwner;
  final bool isDimmed;
  final Animation<double> pulseAnimation;

  @override
  Widget build(BuildContext context) {
    final isWhite = player == Player.white;
    return AnimatedOpacity(
      opacity: isDimmed ? 0.72 : 1.0,
      duration: const Duration(milliseconds: 180),
      child: AnimatedBuilder(
        animation: pulseAnimation,
        builder: (context, child) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            decoration: BoxDecoration(
              color: isHighlighted
                  ? palette.emeraldHighlight
                      .withValues(alpha: 0.34 + pulseAnimation.value * 0.18)
                  : palette.woodDarkest.withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isHighlighted
                    ? Colors.white
                    : isTurnOwner
                        ? palette.goldBright
                        : palette.goldDark.withValues(alpha: 0.45),
                width: isHighlighted
                    ? 2.0
                    : isTurnOwner
                        ? 1.7
                        : 1.0,
              ),
              boxShadow: isTurnOwner && !isHighlighted
                  ? [
                      BoxShadow(
                        color: palette.goldBright.withValues(alpha: 0.35),
                        blurRadius: 8,
                        spreadRadius: 0.5,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 9.5,
                      color:
                          isTurnOwner ? palette.goldBright : palette.textMuted,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$count/15',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: isHighlighted ? Colors.white : palette.goldBright,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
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
      ),
    );
  }
}
