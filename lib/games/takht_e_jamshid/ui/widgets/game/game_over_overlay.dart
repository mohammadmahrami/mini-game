import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/board_theme.dart';
import '../../../../../core/utils/persian_text.dart';
import '../../../engine/engine.dart';
import '../checker_widget.dart';
import '../khatam_painter.dart';

/// Round-over / Match-over celebratory modal overlay.
class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay({
    super.key,
    required this.palette,
    required this.result,
    required this.match,
    required this.onNextRound,
    required this.onNewMatch,
    required this.onOpenScoreboard,
    required this.onBackHome,
  });

  final BoardPalette palette;
  final GameResult result;
  final MatchController match;
  final VoidCallback onNextRound;
  final VoidCallback onNewMatch;
  final VoidCallback onOpenScoreboard;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    final isMatchOver = match.isMatchOver;
    final winnerName = match.nameOf(result.winner);

    return Container(
      color: Colors.black.withValues(alpha: 0.76),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 460),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  palette.woodFrameMid,
                  palette.woodFrameDark,
                  palette.woodDarkest,
                ],
              ),
              border: Border.all(
                color: isMatchOver ? palette.emeraldBright : palette.goldBright,
                width: 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.85),
                  blurRadius: 24,
                ),
              ],
            ),
            child: CustomPaint(
              foregroundPainter: KhatamFramePainter(
                palette: palette,
                borderRadius: 20,
                stripInset: 4,
                stripWidth: 5,
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isMatchOver)
                          Icon(
                            Icons.emoji_events_rounded,
                            color: palette.goldBright,
                            size: 36,
                          )
                        else
                          const KhatamStarEmblem(size: 34),
                        const SizedBox(width: 10),
                        CheckerWidget(player: result.winner, size: 32),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isMatchOver
                          ? '$winnerName برنده کل مسابقه شد!'
                          : '$winnerName برنده دست ${toPersianDigits(match.rounds.length)} شد!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: palette.goldBright,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: palette.emeraldHighlight.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: palette.emeraldBright),
                      ),
                      child: Text(
                        '${winTypeTitle(result.winType)} (+${toPersianDigits(winTypePoints(result.winType))} امتیاز)',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${match.whiteName}: ${toPersianDigits(match.whiteScore)}   |   ${match.blackName}: ${toPersianDigits(match.blackScore)}   (هدف: ${toPersianDigits(match.targetScore)})',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: palette.textCream,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        if (isMatchOver)
                          ElevatedButton.icon(
                            key: const ValueKey('overlay_new_match_button'),
                            onPressed: onNewMatch,
                            icon: const Icon(Icons.replay_rounded, size: 18),
                            label: const Text('شروع مسابقه جدید'),
                          )
                        else
                          ElevatedButton.icon(
                            key: const ValueKey('overlay_next_round_button'),
                            onPressed: onNextRound,
                            icon:
                                const Icon(Icons.play_arrow_rounded, size: 20),
                            label: const Text('دست بعدی'),
                          ),
                        OutlinedButton.icon(
                          onPressed: onOpenScoreboard,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.goldBright,
                            side: BorderSide(color: palette.goldAccent),
                          ),
                          icon: const Icon(Icons.leaderboard_rounded, size: 17),
                          label: const Text('جدول امتیاز'),
                        ),
                        OutlinedButton(
                          onPressed: onBackHome,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.textCream,
                            side: BorderSide(
                              color: palette.goldDark.withValues(alpha: 0.7),
                            ),
                          ),
                          child: const Text('صفحه اصلی'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
