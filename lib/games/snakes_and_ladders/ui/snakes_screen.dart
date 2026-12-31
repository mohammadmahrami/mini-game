import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/ai/ai_pacing.dart';
import '../../../core/haptics/haptics_service.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/sound/sound_service.dart';
import '../../../core/stats/stats_service.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dice_widget.dart';
import '../engine/snakes_engine.dart';
import 'snakes_board_widget.dart';

export 'snakes_lobby_screen.dart';

/// Active portrait Snakes & Ladders game screen with maximum-width board,
/// one-handed bottom controls, haptics, and bilingual FA/EN support.
class SnakesGameScreen extends StatefulWidget {
  const SnakesGameScreen({
    super.key,
    required this.controller,
  });

  final SnakesGameController controller;

  @override
  State<SnakesGameScreen> createState() => _SnakesGameScreenState();
}

class _SnakesGameScreenState extends State<SnakesGameScreen> {
  final SoundService _sound = SoundService.instance;
  Timer? _aiTimer;
  String? _statusMessage;

  SnakesGameController get _game => widget.controller;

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
      PrefsService.instance.clearSnakesSession();
    } else {
      PrefsService.instance.saveSnakesSessionJson(_game.encodeJson());
    }
  }

  void _scheduleAiIfNeeded() {
    _aiTimer?.cancel();
    if (!mounted || _game.isGameOver) return;
    if (!_game.currentPlayer.isAi) return;
    _aiTimer = Timer(AiPacing.snakesRoll(), () {
      if (!mounted || _game.isGameOver || !_game.currentPlayer.isAi) return;
      _performRoll();
    });
  }

  void _performRoll() {
    if (_game.isGameOver) return;
    final en = AppL10n.isEn(context);
    _sound.play(GameSound.dice);
    HapticsService.instance.lightTap();
    final outcome = _game.roll();
    final actor = _game.players[outcome.playerIndex];

    String msg;
    if (outcome.isWin) {
      _sound.play(GameSound.win);
      HapticsService.instance.win();
      StatsService.instance.recordGame(
        'snakes_and_ladders',
        won: !actor.isAi,
      );
      msg = en
          ? '${actor.name} reached 100 and won!'
          : '${actor.name} به خانه 100 رسید و برنده شد!';
    } else if (outcome.neededSixToStart) {
      msg = en
          ? '${actor.name} rolled ${outcome.die} (need 6 to start)'
          : '${actor.name} عدد ${outcome.die} آورد (برای شروع 6 لازم است)';
    } else if (outcome.overshot100) {
      msg = en
          ? '${actor.name} rolled ${outcome.die} — exact roll needed for 100'
          : '${actor.name} عدد ${outcome.die} آورد — برای خانه 100 عدد دقیق لازم است';
    } else if (outcome.climbedLadder) {
      _sound.play(GameSound.bearOff);
      HapticsService.instance.impact();
      msg = en
          ? '${actor.name} climbed ladder ${outcome.landedSquare} → ${outcome.finalSquare}!'
          : '${actor.name} از نردبان ${outcome.landedSquare} به ${outcome.finalSquare} رفت!';
    } else if (outcome.bittenBySnake) {
      _sound.play(GameSound.hit);
      HapticsService.instance.impact();
      msg = en
          ? 'Snake! ${actor.name} slid ${outcome.landedSquare} → ${outcome.finalSquare}'
          : 'مار! ${actor.name} از ${outcome.landedSquare} به ${outcome.finalSquare} برگشت';
    } else if (outcome.bonusTurn) {
      _sound.play(GameSound.move);
      msg = en
          ? '${actor.name} rolled 6! Bonus roll'
          : '${actor.name} شش آورد! تاس جایزه دارد';
    } else {
      _sound.play(GameSound.move);
      msg = en
          ? '${actor.name} moved to ${outcome.finalSquare}'
          : '${actor.name} به خانه ${outcome.finalSquare} رفت';
    }

    if (outcome.boardShifted && !outcome.isWin) {
      msg = en
          ? '$msg  •  Snakes & ladders shifted!'
          : '$msg  •  جای مارها و نردبان‌ها تغییر کرد!';
    }

    setState(() => _statusMessage = msg);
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
        title: Text(
          en ? 'End Game & Start New' : 'پایان بازی و شروع جدید',
          style: TextStyle(color: c.textPrimary, fontSize: 16),
        ),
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
            key: const ValueKey('snakes_confirm_end_button'),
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
    PrefsService.instance.clearSnakesSession();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final isHumanTurn = !_game.isGameOver && !_game.currentPlayer.isAi;
    final defaultMsg = en
        ? 'Roll the dice to begin!'
        : 'تاس بیندازید تا بازی شروع شود!';

    return Scaffold(
      backgroundColor: c.bgBottom,
      body: SafeArea(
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
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            en ? 'Snakes & Ladders' : 'مار و پله',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        if (_game.challengeMode) ...[
                          const SizedBox(width: 6),
                          Container(
                            key: const ValueKey('snakes_challenge_badge'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: c.accent.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: c.accentStrong.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 11,
                                  color: c.accentStrong,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  en ? 'Challenge' : 'چالشی',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: c.accentStrong,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: _sound.isMuted
                        ? (en ? 'Unmute' : 'روشن کردن صدا')
                        : (en ? 'Mute' : 'بی‌صدا'),
                    onPressed: () => setState(() => _sound.toggleMute()),
                    icon: Icon(
                      _sound.isMuted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      color: c.accentStrong,
                    ),
                  ),
                  TextButton.icon(
                    key: const ValueKey('snakes_end_game_button'),
                    onPressed: _confirmEndGame,
                    icon: Icon(Icons.exit_to_app_rounded,
                        size: 16, color: c.danger),
                    label: Text(
                      en ? 'End' : 'پایان و جدید',
                      style: TextStyle(fontSize: 12, color: c.danger),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // Compact players strip
              Row(
                children: [
                  for (final p in _game.players)
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 5),
                        decoration: BoxDecoration(
                          color: p.id == _game.currentPlayerIndex &&
                                  !_game.isGameOver
                              ? c.accent.withValues(alpha: 0.18)
                              : c.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: p.id == _game.currentPlayerIndex &&
                                    !_game.isGameOver
                                ? c.accentStrong
                                : c.border,
                            width: p.id == _game.currentPlayerIndex ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 9,
                                  height: 9,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: snakesPlayerColors[
                                        p.id % snakesPlayerColors.length],
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    p.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              en ? 'Sq ${p.position}' : 'خانه ${p.position}',
                              style: TextStyle(
                                fontSize: 10,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                                color: c.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),

              // Maximized 10x10 board using full screen width
              Expanded(
                child: Center(
                  child: SnakesBoardWidget(
                    players: _game.players,
                    links: _game.links,
                    currentPlayerIndex: _game.currentPlayerIndex,
                    shiftGeneration: _game.shiftGeneration,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Bottom one-handed dice controls
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: c.borderStrong),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _statusMessage ?? defaultMsg,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _game.isGameOver ? c.success : c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (_game.lastDie != null)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 10),
                            child: DieWidget(
                              value: _game.lastDie!,
                              size: 46,
                            ),
                          ),
                        Expanded(
                          child: SizedBox(
                            height: 46,
                            child: _game.isGameOver
                                ? ElevatedButton.icon(
                                    key: const ValueKey(
                                        'snakes_play_again_button'),
                                    onPressed: () {
                                      setState(() {
                                        _game.reset();
                                        _statusMessage = en
                                            ? 'New game started! Roll the dice'
                                            : 'بازی جدید شروع شد! تاس بیندازید';
                                      });
                                      _persist();
                                      _scheduleAiIfNeeded();
                                    },
                                    icon: const Icon(Icons.replay_rounded),
                                    label: Text(
                                      en ? 'Play Again' : 'بازی دوباره',
                                    ),
                                  )
                                : ElevatedButton.icon(
                                    key: const ValueKey('snakes_roll_button'),
                                    onPressed:
                                        isHumanTurn ? _performRoll : null,
                                    icon: const Icon(Icons.casino_rounded),
                                    label: Text(
                                      isHumanTurn
                                          ? (en
                                              ? 'Roll (${_game.currentPlayer.name})'
                                              : 'انداختن تاس (${_game.currentPlayer.name})')
                                          : (en
                                              ? '${_game.currentPlayer.name}...'
                                              : 'نوبت ${_game.currentPlayer.name}...'),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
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
    );
  }
}
