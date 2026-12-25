import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/board_theme.dart';
import '../../../../core/utils/persian_text.dart';
import '../../engine/engine.dart';
import 'checker_widget.dart';
import 'khatam_painter.dart';

/// Handcrafted Khatamkari scoreboard dialog styled to the active [BoardPalette].
class ScoreboardDialog extends StatelessWidget {
  const ScoreboardDialog({
    super.key,
    required this.match,
    required this.onNewMatch,
    required this.onClearScores,
  });

  final MatchController match;
  final VoidCallback onNewMatch;
  final VoidCallback onClearScores;

  @override
  Widget build(BuildContext context) {
    final p = BoardThemeScope.of(context);
    final headerStyle = TextStyle(
      fontSize: 11.5,
      fontWeight: FontWeight.bold,
      color: p.goldBright,
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 350),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [p.woodFrameMid, p.woodFrameDark, p.woodDarkest],
            ),
            border: Border.all(color: p.goldBright, width: 1.6),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.8),
                blurRadius: 20,
              ),
            ],
          ),
          child: CustomPaint(
            foregroundPainter: KhatamFramePainter(
              palette: p,
              borderRadius: 18,
              stripInset: 3,
              stripWidth: 5,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      const KhatamStarEmblem(size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'جدول امتیاز مسابقه',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.bold,
                          color: p.goldBright,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: p.woodDarkest.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: p.goldDark),
                        ),
                        child: Text(
                          'هدف: ${toPersianDigits(match.targetScore)} امتیاز',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: p.textCream,
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'بستن',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: p.goldBright,
                          size: 20,
                        ),
                        padding: EdgeInsets.zero,
                        constraints:
                            const BoxConstraints(minWidth: 30, minHeight: 30),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _PlayerTotalCard(
                          player: Player.white,
                          name: match.whiteName,
                          score: match.whiteScore,
                          target: match.targetScore,
                          isWinner: match.matchWinner == Player.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _PlayerTotalCard(
                          player: Player.black,
                          name: match.blackName,
                          score: match.blackScore,
                          target: match.targetScore,
                          isWinner: match.matchWinner == Player.black,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: p.woodDarkest.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: p.goldDark.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: p.woodFrameDark.withValues(alpha: 0.9),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(9),
                              ),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 40,
                                  child: Text(
                                    'دست',
                                    style: headerStyle,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: Text('برنده', style: headerStyle),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    'نوع برد',
                                    style: headerStyle,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                SizedBox(
                                  width: 52,
                                  child: Text(
                                    'امتیاز',
                                    style: headerStyle,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    'مجموع',
                                    style: headerStyle,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: match.rounds.isEmpty
                                ? Center(
                                    child: Text(
                                      'هنوز دستی به پایان نرسیده است.',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: p.textMuted,
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    padding: EdgeInsets.zero,
                                    itemCount: match.rounds.length,
                                    separatorBuilder: (_, _) => Divider(
                                      height: 1,
                                      color: p.goldDark.withValues(alpha: 0.25),
                                    ),
                                    itemBuilder: (context, index) {
                                      final r = match.rounds[index];
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: 40,
                                              child: Text(
                                                toPersianDigits(r.roundNumber),
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: p.textMuted,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 3,
                                              child: Row(
                                                children: [
                                                  CheckerWidget(
                                                    player: r.winner,
                                                    size: 14,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Expanded(
                                                    child: Text(
                                                      match.nameOf(r.winner),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: p.textCream,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Text(
                                                winTypeTitle(r.winType),
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: r.winType ==
                                                          WinType.normal
                                                      ? p.textCream
                                                      : p.emeraldBright,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 52,
                                              child: Text(
                                                '+${toPersianDigits(r.pointsAwarded)}',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.bold,
                                                  color: p.goldBright,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              flex: 2,
                                              child: Text(
                                                '${toPersianDigits(r.whiteTotalAfter)} - ${toPersianDigits(r.blackTotalAfter)}',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: p.textMuted,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Row(
                        children: [
                          ElevatedButton.icon(
                            key: const ValueKey('new_match_button'),
                            onPressed: () {
                              Navigator.of(context).pop();
                              onNewMatch();
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              minimumSize: const Size(0, 32),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(Icons.replay_rounded, size: 16),
                            label: const Text(
                              'شروع مسابقه جدید',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            key: const ValueKey('clear_scores_button'),
                            onPressed: match.rounds.isEmpty &&
                                    match.whiteScore == 0 &&
                                    match.blackScore == 0
                                ? null
                                : () {
                                    Navigator.of(context).pop();
                                    onClearScores();
                                  },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: p.goldBright,
                              disabledForegroundColor:
                                  p.textMuted.withValues(alpha: 0.4),
                              side: BorderSide(
                                color: p.goldAccent.withValues(alpha: 0.65),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              minimumSize: const Size(0, 32),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(
                              Icons.delete_sweep_rounded,
                              size: 16,
                            ),
                            label: const Text(
                              'پاک‌کردن امتیازها',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(0, 32),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'بستن',
                              style: TextStyle(color: p.textCream),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayerTotalCard extends StatelessWidget {
  const _PlayerTotalCard({
    required this.player,
    required this.name,
    required this.score,
    required this.target,
    required this.isWinner,
  });

  final Player player;
  final String name;
  final int score;
  final int target;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    final p = BoardThemeScope.of(context);
    final progress = (score / target).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: p.woodDarkest.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isWinner
              ? p.emeraldBright
              : p.goldDark.withValues(alpha: 0.55),
          width: isWinner ? 1.6 : 1.0,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CheckerWidget(player: player, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: p.textCream,
                  ),
                ),
              ),
              if (isWinner)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Icon(
                    Icons.emoji_events_rounded,
                    size: 16,
                    color: p.goldBright,
                  ),
                ),
              Text(
                '${toPersianDigits(score)} / ${toPersianDigits(target)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: p.goldBright,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: p.woodFrameDark,
              valueColor: AlwaysStoppedAnimation<Color>(
                isWinner ? p.emeraldBright : p.goldAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
