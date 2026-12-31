import 'package:chess/chess.dart' as ch;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import 'chess_pieces_painter.dart';
import 'chess_style.dart';

/// Compact scrollable SAN move history strip with a one-tap Copy PGN button.
class ChessMoveHistoryBar extends StatefulWidget {
  const ChessMoveHistoryBar({
    super.key,
    required this.fullMovePairs,
    required this.colors,
    required this.isEn,
    required this.onCopyPgn,
  });

  final List<(int, String, String?)> fullMovePairs;
  final AppResolvedColors colors;
  final bool isEn;
  final VoidCallback onCopyPgn;

  @override
  State<ChessMoveHistoryBar> createState() => _ChessMoveHistoryBarState();
}

class _ChessMoveHistoryBarState extends State<ChessMoveHistoryBar> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant ChessMoveHistoryBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.fullMovePairs.length != oldWidget.fullMovePairs.length ||
        (widget.fullMovePairs.isNotEmpty &&
            oldWidget.fullMovePairs.isNotEmpty &&
            widget.fullMovePairs.last.$3 != oldWidget.fullMovePairs.last.$3)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.colors;
    final en = widget.isEn;
    final pairs = widget.fullMovePairs;

    return Container(
      key: const ValueKey('chess_move_history_bar'),
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Icon(Icons.receipt_long_rounded, size: 15, color: c.accentStrong),
          const SizedBox(width: 6),
          Expanded(
            child: pairs.isEmpty
                ? Text(
                    en ? 'No moves yet' : 'هنوز حرکتی انجام نشده',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: c.textMuted),
                  )
                : Directionality(
                    textDirection: TextDirection.ltr,
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < pairs.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: RichText(
                                text: TextSpan(
                                  style: TextStyle(
                                    fontFamily: 'Vazirmatn',
                                    fontSize: 11.5,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                    color: c.textPrimary,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: '${pairs[i].$1}. ',
                                      style: TextStyle(
                                        color: c.textMuted,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    TextSpan(
                                      text: pairs[i].$2,
                                      style: TextStyle(
                                        fontWeight: i == pairs.length - 1 &&
                                                pairs[i].$3 == null
                                            ? FontWeight.w900
                                            : FontWeight.w600,
                                        color: i == pairs.length - 1 &&
                                                pairs[i].$3 == null
                                            ? c.accentStrong
                                            : c.textPrimary,
                                      ),
                                    ),
                                    if (pairs[i].$3 != null) ...[
                                      const TextSpan(text: ' '),
                                      TextSpan(
                                        text: pairs[i].$3,
                                        style: TextStyle(
                                          fontWeight: i == pairs.length - 1
                                              ? FontWeight.w900
                                              : FontWeight.w600,
                                          color: i == pairs.length - 1
                                              ? c.accentStrong
                                              : c.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 6),
          InkWell(
            key: const ValueKey('chess_copy_pgn_button'),
            borderRadius: BorderRadius.circular(8),
            onTap: widget.onCopyPgn,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              decoration: BoxDecoration(
                color: c.accent.withValues(alpha: c.isDark ? 0.22 : 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: c.accentStrong.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.copy_rounded, size: 12.5, color: c.accentStrong),
                  const SizedBox(width: 4),
                  Text(
                    'PGN',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: c.accentStrong,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Player captured-pieces & material-advantage banner strip.
class ChessCapturedStrip extends StatelessWidget {
  const ChessCapturedStrip({
    super.key,
    required this.label,
    required this.captured,
    required this.victimColor,
    required this.advantage,
    required this.active,
    required this.thinking,
    required this.colors,
    required this.visualSettings,
  });

  final String label;
  final List<ch.PieceType> captured;
  final ch.Color victimColor;
  final int advantage;
  final bool active;
  final bool thinking;
  final AppResolvedColors colors;
  final ChessVisualSettings visualSettings;

  @override
  Widget build(BuildContext context) {
    final swatchTop = victimColor == ch.Color.WHITE
        ? visualSettings.pieceColorSet.blackTop
        : visualSettings.pieceColorSet.whiteTop;
    final swatchStroke = victimColor == ch.Color.WHITE
        ? visualSettings.pieceColorSet.blackStroke
        : visualSettings.pieceColorSet.whiteStroke;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active
            ? colors.accent.withValues(alpha: colors.isDark ? 0.18 : 0.12)
            : colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active ? colors.accentStrong : colors.border,
          width: active ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: swatchTop,
              border: Border.all(color: swatchStroke, width: 1.4),
            ),
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          if (thinking) ...[
            const SizedBox(width: 7),
            SizedBox(
              width: 11,
              height: 11,
              child: CircularProgressIndicator(
                strokeWidth: 1.8,
                color: colors.accentStrong,
              ),
            ),
          ],
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final t in captured)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0.5),
                      child: ChessPieceWidget(
                        type: t,
                        color: victimColor,
                        style: visualSettings.pieceStyle,
                        colorSet: visualSettings.pieceColorSet,
                        size: 18,
                        showShadow: false,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (advantage > 0)
            Container(
              margin: const EdgeInsets.only(right: 4, left: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '+$advantage',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: colors.accentStrong,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
