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
import '../engine/connect_four_engine.dart';
import 'connect_four_board_widget.dart';

export 'connect_four_lobby_screen.dart';

/// Active portrait Connect 4 game screen with smooth drops, undo, haptics,
/// local stats recording, and full FA/EN support.
class ConnectFourGameScreen extends StatefulWidget {
  const ConnectFourGameScreen({
    super.key,
    required this.controller,
  });

  final ConnectFourController controller;

  @override
  State<ConnectFourGameScreen> createState() => _ConnectFourGameScreenState();
}

class _ConnectFourGameScreenState extends State<ConnectFourGameScreen> {
  final SoundService _sound = SoundService.instance;
  Timer? _aiTimer;
  bool _aiThinking = false;
  int? _hintCol;

  ConnectFourController get _game => widget.controller;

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
      PrefsService.instance.clearConnectFourSession();
    } else {
      PrefsService.instance.saveConnectFourSessionJson(_game.encodeJson());
    }
  }

  void _scheduleAiIfNeeded() {
    _aiTimer?.cancel();
    if (!mounted || !_game.vsAi || _game.isGameOver) return;
    if (_game.currentPlayer != C4Player.two) return;
    setState(() => _aiThinking = true);
    _aiTimer = Timer(AiPacing.connectFourMove(), () {
      if (!mounted || _game.isGameOver || _game.currentPlayer != C4Player.two) {
        return;
      }
      final col = ConnectFourAi.chooseColumn(_game);
      _aiThinking = false;
      _playColumn(col, isAiMove: true);
    });
  }

  void _playColumn(int col, {bool isAiMove = false}) {
    if (_game.isGameOver || (_aiThinking && !isAiMove)) return;
    final rec = _game.dropInColumn(col);
    if (rec == null) return;
    _hintCol = null;

    if (_game.winner != null) {
      _sound.play(GameSound.win);
      HapticsService.instance.win();
      StatsService.instance.recordGame(
        'connect_four',
        won: _game.winner == C4Player.one,
      );
    } else if (_game.isDraw) {
      _sound.play(GameSound.move);
      HapticsService.instance.impact();
      StatsService.instance.recordGame('connect_four', won: false);
    } else {
      _sound.play(GameSound.move);
      HapticsService.instance.lightTap();
    }

    setState(() {});
    _persist();
    if (!isAiMove) _scheduleAiIfNeeded();
  }

  void _handleUndo() {
    _aiTimer?.cancel();
    _aiThinking = false;
    if (_game.undo()) {
      _sound.play(GameSound.undo);
      HapticsService.instance.lightTap();
      setState(() {});
      _persist();
    }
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
            key: const ValueKey('c4_confirm_end_button'),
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
    PrefsService.instance.clearConnectFourSession();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final p1Turn = _game.currentPlayer == C4Player.one;

    String status;
    if (_game.winner != null) {
      final w = _game.winner!;
      status = w == C4Player.one
          ? (en ? 'Red wins!' : 'قرمز برنده شد!')
          : (en
              ? (_game.vsAi ? 'AI (Yellow) wins!' : 'Yellow wins!')
              : (_game.vsAi ? 'هوش مصنوعی (زرد) برنده شد!' : 'زرد برنده شد!'));
    } else if (_game.isDraw) {
      status = en ? 'Draw!' : 'مساوی!';
    } else if (_aiThinking) {
      status = en ? 'AI thinking...' : 'هوش مصنوعی در حال فکر...';
    } else {
      status = p1Turn
          ? (en ? 'Red turn — tap a column' : 'نوبت قرمز — یک ستون را لمس کنید')
          : (en ? 'Yellow turn — tap a column' : 'نوبت زرد — یک ستون را لمس کنید');
    }

    return Scaffold(
      backgroundColor: c.bgBottom,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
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
                      en ? 'Connect 4' : 'چهار در یک',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('c4_hint_button'),
                    tooltip: en ? 'Hint' : 'راهنما',
                    onPressed: _game.isGameOver || _aiThinking
                        ? null
                        : () {
                            final col = ConnectFourAi.chooseColumn(
                              _game,
                              difficulty: C4Difficulty.hard,
                            );
                            HapticsService.instance.lightTap();
                            setState(() => _hintCol = col);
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
                    key: const ValueKey('c4_end_game_button'),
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
              // Player chips
              Row(
                children: [
                  Expanded(
                    child: _C4PlayerPill(
                      color: c4Red,
                      label: en ? 'Red' : 'قرمز',
                      active: !_game.isGameOver && p1Turn,
                      colors: c,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _C4PlayerPill(
                      color: c4Yellow,
                      label: _game.vsAi
                          ? (en ? 'AI (Yellow)' : 'هوش (زرد)')
                          : (en ? 'Yellow' : 'زرد'),
                      active: !_game.isGameOver && !p1Turn,
                      colors: c,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Center(
                  child: ConnectFourBoardWidget(
                    game: _game,
                    inputEnabled: !_aiThinking,
                    onTapColumn: (col) => _playColumn(col),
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
                      _hintCol != null && !_game.isGameOver
                          ? (en
                              ? 'Hint: drop in column ${_hintCol! + 1}'
                              : 'راهنما: ستون ${_hintCol! + 1}')
                          : status,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _game.winner != null ? c.success : c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const ValueKey('c4_undo_button'),
                            onPressed: _game.canUndo ? _handleUndo : null,
                            icon: const Icon(Icons.undo_rounded, size: 18),
                            label: Text(en ? 'Undo' : 'برگشت'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            key: const ValueKey('c4_play_again_button'),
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
          WinConfettiOverlay(
            active: _game.winner != null &&
                (!_game.vsAi || _game.winner == C4Player.one),
          ),
        ],
      ),
    );
  }
}

class _C4PlayerPill extends StatelessWidget {
  const _C4PlayerPill({
    required this.color,
    required this.label,
    required this.active,
    required this.colors,
  });

  final Color color;
  final String label;
  final bool active;
  final AppResolvedColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: active ? color.withValues(alpha: 0.16) : colors.surface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: active ? color : colors.border,
          width: active ? 1.8 : 1.0,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}
