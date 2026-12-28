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
import '../engine/mensch_engine.dart';
import 'mensch_board_widget.dart';

export 'mensch_lobby_screen.dart';

/// Active portrait Mensch / Ludo screen with maximum-width board,
/// one-handed bottom controls, haptics, and bilingual FA/EN support.
class MenschGameScreen extends StatefulWidget {
  const MenschGameScreen({
    super.key,
    required this.controller,
  });

  final MenschGameController controller;

  @override
  State<MenschGameScreen> createState() => _MenschGameScreenState();
}

class _MenschGameScreenState extends State<MenschGameScreen> {
  final SoundService _sound = SoundService.instance;
  Timer? _aiTimer;
  String? _statusMessage;

  MenschGameController get _game => widget.controller;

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
      PrefsService.instance.clearMenschSession();
    } else {
      PrefsService.instance.saveMenschSessionJson(_game.encodeJson());
    }
  }

  void _scheduleAiIfNeeded() {
    _aiTimer?.cancel();
    if (!mounted || _game.isGameOver) return;
    if (!_game.currentPlayer.isAi) return;

    if (_game.phase == MenschPhase.waitingForRoll) {
      _aiTimer = Timer(AiPacing.menschRoll(), () {
        if (!mounted ||
            _game.isGameOver ||
            !_game.currentPlayer.isAi ||
            _game.phase != MenschPhase.waitingForRoll) {
          return;
        }
        _handleRoll();
      });
    } else if (_game.phase == MenschPhase.selectingPawn) {
      _aiTimer = Timer(AiPacing.menschMove(), () {
        if (!mounted ||
            _game.isGameOver ||
            !_game.currentPlayer.isAi ||
            _game.phase != MenschPhase.selectingPawn) {
          return;
        }
        final chosen = MenschAi.choosePawn(_game);
        _handleSelectPawn(chosen);
      });
    }
  }

  void _handleRoll() {
    if (_game.phase != MenschPhase.waitingForRoll) return;
    final en = AppL10n.isEn(context);
    final rollerName = _game.currentPlayer.name;
    _sound.play(GameSound.dice);
    HapticsService.instance.lightTap();
    final die = _game.rollDice();

    if (_game.lastTurnAutoSkipped) {
      setState(() {
        _statusMessage = en
            ? '$rollerName rolled $die — no move, ${_game.currentPlayer.name} turn'
            : '$rollerName عدد $die آورد — حرکتی نداشت، نوبت ${_game.currentPlayer.name}';
      });
    } else {
      setState(() {
        _statusMessage = en
            ? '$rollerName rolled $die — tap a glowing pawn'
            : '$rollerName عدد $die آورد — مهره را انتخاب کنید';
      });
    }
    _persist();
    _scheduleAiIfNeeded();
  }

  void _handleSelectPawn(int pawnIndex) {
    if (_game.phase != MenschPhase.selectingPawn) return;
    final en = AppL10n.isEn(context);
    final outcome = _game.movePawn(pawnIndex);
    if (outcome == null) return;
    final actor = _game.players[outcome.playerIndex];

    String msg;
    if (outcome.isWin) {
      _sound.play(GameSound.win);
      HapticsService.instance.win();
      StatsService.instance.recordGame('mensch', won: !actor.isAi);
      msg = en
          ? '${actor.name} brought all 4 pawns home and won!'
          : '${actor.name} هر 4 مهره را به خانه رساند و برنده شد!';
    } else if (outcome.capturedOpponent) {
      _sound.play(GameSound.hit);
      HapticsService.instance.impact();
      msg = outcome.bonusTurn
          ? (en
              ? '${actor.name} captured a pawn + bonus roll on 6!'
              : '${actor.name} مهره حریف را زد و با 6 تاس جایزه گرفت!')
          : (en
              ? '${actor.name} captured an opponent pawn!'
              : '${actor.name} مهره حریف را زد!');
    } else if (outcome.enteredHome) {
      _sound.play(GameSound.bearOff);
      HapticsService.instance.lightTap();
      msg = outcome.bonusTurn
          ? (en
              ? '${actor.name} entered home! Bonus roll'
              : '${actor.name} وارد خانه امن پایان شد! تاس جایزه')
          : (en
              ? '${actor.name} moved a pawn home'
              : '${actor.name} مهره را به خانه پایان رساند');
    } else if (outcome.enteredFromYard) {
      _sound.play(GameSound.move);
      msg = en
          ? '${actor.name} entered a new pawn — bonus roll!'
          : '${actor.name} مهره جدید وارد زمین کرد — تاس جایزه!';
    } else if (outcome.bonusTurn) {
      _sound.play(GameSound.move);
      msg = en
          ? '${actor.name} rolled 6! Roll again'
          : '${actor.name} شش آورد! دوباره تاس بیندازید';
    } else {
      _sound.play(GameSound.move);
      msg = en
          ? '${_game.currentPlayer.name} turn'
          : 'نوبت ${_game.currentPlayer.name}';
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
            key: const ValueKey('mensch_confirm_end_button'),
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
    PrefsService.instance.clearMenschSession();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final canHumanRoll = !_game.isGameOver &&
        !_game.currentPlayer.isAi &&
        _game.phase == MenschPhase.waitingForRoll;
    final defaultMsg = en
        ? 'Roll the dice! A 6 enters a pawn onto the track'
        : 'تاس بیندازید! با آوردن 6 مهره وارد زمین می‌شود';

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
                    child: Text(
                      en ? 'Mensch (Ludo)' : 'منچ',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                      ),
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
                    key: const ValueKey('mensch_end_game_button'),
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
                              ? menschColors[p.colorIndex]
                                  .withValues(alpha: 0.18)
                              : c.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: p.id == _game.currentPlayerIndex &&
                                    !_game.isGameOver
                                ? menschColors[p.colorIndex]
                                : c.border,
                            width: p.id == _game.currentPlayerIndex ? 1.6 : 1,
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
                                    color: menschColors[p.colorIndex],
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
                              en
                                  ? 'Home: ${p.finishedCount}/4'
                                  : 'پایان: ${p.finishedCount}/4',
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

              // Maximized 11x11 board
              Expanded(
                child: Center(
                  child: MenschBoardWidget(
                    game: _game,
                    onTapPawn: _handleSelectPawn,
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
                                        'mensch_play_again_button'),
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
                                    key: const ValueKey('mensch_roll_button'),
                                    onPressed:
                                        canHumanRoll ? _handleRoll : null,
                                    icon: const Icon(Icons.casino_rounded),
                                    label: Text(
                                      _game.phase == MenschPhase.selectingPawn &&
                                              !_game.currentPlayer.isAi
                                          ? (en
                                              ? 'Tap a glowing pawn'
                                              : 'یکی از مهره‌های درخشان را لمس کنید')
                                          : canHumanRoll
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
