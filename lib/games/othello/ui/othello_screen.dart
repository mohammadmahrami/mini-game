import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/ai/ai_pacing.dart';
import '../../../core/haptics/haptics_service.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/sound/sound_service.dart';
import '../../../core/stats/stats_service.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/win_confetti.dart';
import '../engine/othello_engine.dart';
import 'othello_board_widget.dart';

export 'othello_lobby_screen.dart';

/// Active portrait Othello / Reversi screen with live disc counters (0-9),
/// smooth flip animations, auto-skip feedback, haptics, and local stats.
class OthelloGameScreen extends StatefulWidget {
  const OthelloGameScreen({
    super.key,
    required this.controller,
    this.showFlipPreview = true,
  });

  final OthelloController controller;
  final bool showFlipPreview;

  @override
  State<OthelloGameScreen> createState() => _OthelloGameScreenState();
}

class _OthelloGameScreenState extends State<OthelloGameScreen> {
  final SoundService _sound = SoundService.instance;
  Timer? _aiTimer;
  bool _aiThinking = false;
  OthelloCell? _hintCell;

  OthelloController get _game => widget.controller;

  @override
  void initState() {
    super.initState();
    _scheduleAiIfNeeded();
  }

  @override
  void dispose() {
    _aiTimer?.cancel();
    super.dispose();
  }

  void _persist() {
    if (_game.isGameOver) {
      PrefsService.instance.clearOthelloSession();
    } else {
      PrefsService.instance.saveOthelloSessionJson(_game.encodeJson());
    }
  }

  void _scheduleAiIfNeeded() {
    _aiTimer?.cancel();
    if (!mounted || !_game.vsAi || _game.isGameOver) return;
    if (_game.currentPlayer != OthelloPlayer.white) return;
    setState(() => _aiThinking = true);
    _aiTimer = Timer(AiPacing.othelloMove(), () {
      if (!mounted ||
          _game.isGameOver ||
          _game.currentPlayer != OthelloPlayer.white) {
        return;
      }
      final cell = OthelloAi.chooseMove(_game);
      _aiThinking = false;
      _playCell(cell.row, cell.col, isAiMove: true);
    });
  }

  void _playCell(int row, int col, {bool isAiMove = false}) {
    if (_game.isGameOver || (_aiThinking && !isAiMove)) return;
    final outcome = _game.playMove(row, col);
    if (outcome == null) return;
    _hintCell = null;

    if (outcome.isGameOver) {
      _sound.play(GameSound.win);
      HapticsService.instance.win();
      StatsService.instance.recordGame(
        'othello',
        won: _game.winner == OthelloPlayer.black,
      );
    } else {
      _sound.play(GameSound.move);
      HapticsService.instance.lightTap();
    }

    setState(() {});
    _persist();
    _scheduleAiIfNeeded();
  }

  Future<void> _confirmEndGame() async {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        title: Text(en ? 'End Game & Start New' : 'پایان بازی و شروع جدید',
            style: TextStyle(color: c.textPrimary, fontSize: 16)),
        content: Text(
          en
              ? 'This will close the current game and clear its saved progress.'
              : 'بازی فعلی بسته می‌شود و ذخیره آن پاک خواهد شد. مطمئن هستید؟',
          style: TextStyle(color: c.textMuted, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(en ? 'Cancel' : 'انصراف'),
          ),
          ElevatedButton(
            key: const ValueKey('othello_confirm_end_button'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: c.danger,
              foregroundColor: Colors.white,
            ),
            child: Text(en ? 'End Game' : 'پایان بازی'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _aiTimer?.cancel();
    PrefsService.instance.clearOthelloSession();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final isBlackTurn = _game.currentPlayer == OthelloPlayer.black;
    final bCount = _game.blackCount;
    final wCount = _game.whiteCount;

    String status;
    if (_game.isGameOver) {
      final w = _game.winner;
      if (w == null) {
        status = en ? 'Draw ($bCount - $wCount)!' : 'مساوی ($bCount - $wCount)!';
      } else if (w == OthelloPlayer.black) {
        status = en
            ? 'Black wins ($bCount - $wCount)!'
            : 'مشکی برنده شد ($bCount - $wCount)!';
      } else {
        status = en
            ? 'White wins ($wCount - $bCount)!'
            : 'سفید برنده شد ($wCount - $bCount)!';
      }
    } else if (_aiThinking) {
      status = en ? 'AI thinking...' : 'هوش مصنوعی در حال فکر...';
    } else if (_game.lastSkippedPlayer != null) {
      status = en
          ? 'No legal move — turn skipped!'
          : 'حریف حرکتی نداشت — نوبت دوباره شماست!';
    } else {
      status = isBlackTurn
          ? (en ? 'Black turn' : 'نوبت مشکی')
          : (en ? 'White turn' : 'نوبت سفید');
    }

    return Scaffold(
      backgroundColor: c.bgBottom,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
              Row(
                children: [
                  IconButton(
                    tooltip: en ? 'Back' : 'بازگشت',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.arrow_back_rounded, color: c.accentStrong),
                  ),
                  Expanded(
                    child: Text(
                      en ? 'Othello (Reversi)' : 'اتللو',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('othello_hint_button'),
                    tooltip: en ? 'Hint' : 'راهنما',
                    onPressed: _game.isGameOver || _aiThinking
                        ? null
                        : () {
                            final best = OthelloAi.chooseMove(
                              _game,
                              difficulty: OthelloDifficulty.hard,
                            );
                            HapticsService.instance.lightTap();
                            setState(() => _hintCell = best);
                          },
                    icon: Icon(Icons.lightbulb_outline_rounded,
                        color: c.accentStrong),
                  ),
                  IconButton(
                    tooltip: _sound.isMuted ? 'Unmute' : 'Mute',
                    onPressed: () => setState(() => _sound.toggleMute()),
                    icon: Icon(
                      _sound.isMuted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      color: c.accentStrong,
                    ),
                  ),
                  TextButton.icon(
                    key: const ValueKey('othello_end_game_button'),
                    onPressed: _confirmEndGame,
                    icon: Icon(Icons.exit_to_app_rounded,
                        size: 16, color: c.danger),
                    label: Text(
                      en ? 'End' : 'پایان',
                      style: TextStyle(fontSize: 12, color: c.danger),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _OthelloScoreChip(
                      isBlack: true,
                      label: en ? 'Black' : 'مشکی',
                      count: bCount,
                      active: !_game.isGameOver && isBlackTurn,
                      colors: c,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _OthelloScoreChip(
                      isBlack: false,
                      label: _game.vsAi
                          ? (en ? 'AI (White)' : 'هوش (سفید)')
                          : (en ? 'White' : 'سفید'),
                      count: wCount,
                      active: !_game.isGameOver && !isBlackTurn,
                      colors: c,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Center(
                  child: OthelloBoardWidget(
                    game: _game,
                    inputEnabled: !_aiThinking,
                    showFlipPreview: widget.showFlipPreview,
                    onTapCell: (r, col) => _playCell(r, col),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: c.borderStrong),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _hintCell != null && !_game.isGameOver
                          ? (en
                              ? 'Hint: row ${_hintCell!.row + 1}, col ${_hintCell!.col + 1}'
                              : 'راهنما: ردیف ${_hintCell!.row + 1}، ستون ${_hintCell!.col + 1}')
                          : status,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _game.isGameOver ? c.success : c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        key: const ValueKey('othello_play_again_button'),
                        onPressed: () {
                          _aiTimer?.cancel();
                          _aiThinking = false;
                          setState(() => _game.reset());
                          _persist();
                        },
                        icon: const Icon(Icons.replay_rounded, size: 18),
                        label: Text(en ? 'New Game' : 'بازی دوباره'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
          WinConfettiOverlay(
            active: _game.isGameOver && _game.winner == OthelloPlayer.black,
          ),
        ],
      ),
    );
  }
}

class _OthelloScoreChip extends StatelessWidget {
  const _OthelloScoreChip({
    required this.isBlack,
    required this.label,
    required this.count,
    required this.active,
    required this.colors,
  });

  final bool isBlack;
  final String label;
  final int count;
  final bool active;
  final AppResolvedColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: active
            ? colors.accent.withValues(alpha: colors.isDark ? 0.2 : 0.14)
            : colors.surface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: active ? colors.accentStrong : colors.border,
          width: active ? 1.8 : 1.0,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isBlack ? const Color(0xFF1A1A1A) : Colors.white,
              border: Border.all(
                color: isBlack ? Colors.grey.shade600 : Colors.grey.shade400,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$count',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 14,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: colors.accentStrong,
            ),
          ),
        ],
      ),
    );
  }
}
