import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/haptics/haptics_service.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/sound/sound_service.dart';
import '../../../core/stats/stats_service.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dice_widget.dart';
import '../engine/snakes_engine.dart';
import 'snakes_board_widget.dart';
import 'snakes_pacing.dart';

export 'snakes_lobby_screen.dart';
export 'snakes_pacing.dart';

/// Active portrait Snakes & Ladders game screen with natural human-readable
/// pacing: dice tumble animation, step-by-step square hopping, smooth snake
/// and ladder gliding, and delayed Challenge Mode board shift highlights.
class SnakesGameScreen extends StatefulWidget {
  const SnakesGameScreen({
    super.key,
    required this.controller,
  });

  final SnakesGameController controller;

  @override
  State<SnakesGameScreen> createState() => _SnakesGameScreenState();
}

class _SnakesGameScreenState extends State<SnakesGameScreen>
    with SingleTickerProviderStateMixin {
  final SoundService _sound = SoundService.instance;
  final Random _uiRandom = Random();

  Timer? _aiTimer;
  Timer? _diceTimer;
  late final AnimationController _glideController;

  int _animEpoch = 0;
  bool _isAnimating = false;
  int? _rollingDieValue;
  late List<int> _displayPositions;
  late List<BoardLink> _displayLinks;
  int _displayShiftGen = 0;
  int? _hoppingPlayerId;
  int _hopTick = 0;
  SnakesLinkGlide? _activeGlide;
  int? _activeTurnHighlight;
  String? _statusMessage;

  SnakesGameController get _game => widget.controller;

  @override
  void initState() {
    super.initState();
    _syncVisualStateFromEngine();
    _glideController = AnimationController(
      vsync: this,
      duration: SnakesPacing.linkSlideDuration,
    );
    _scheduleAiIfNeeded();
  }

  @override
  void dispose() {
    _cancelAllAnimations();
    _glideController.dispose();
    super.dispose();
  }

  void _syncVisualStateFromEngine() {
    _displayPositions = [for (final p in _game.players) p.position];
    _displayLinks = List<BoardLink>.from(_game.links);
    _displayShiftGen = _game.shiftGeneration;
    _activeTurnHighlight = _game.currentPlayerIndex;
    _hoppingPlayerId = null;
    _activeGlide = null;
    _rollingDieValue = null;
  }

  void _cancelAllAnimations() {
    _animEpoch++;
    _aiTimer?.cancel();
    _aiTimer = null;
    _diceTimer?.cancel();
    _diceTimer = null;
    if (_glideController.isAnimating) {
      _glideController.stop();
    }
    _isAnimating = false;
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
    if (!mounted || _game.isGameOver || _isAnimating) return;
    if (!_game.currentPlayer.isAi) return;
    _aiTimer = Timer(SnakesPacing.aiPreRollDelay, () {
      if (!mounted ||
          _game.isGameOver ||
          _isAnimating ||
          !_game.currentPlayer.isAi) {
        return;
      }
      _performAnimatedRoll();
    });
  }

  Future<bool> _delayAlive(Duration duration, int epoch) async {
    await Future<void>.delayed(duration);
    return mounted && epoch == _animEpoch;
  }

  double _snakeWaveSignFor(List<BoardLink> linkList, BoardLink target) {
    var idx = 0;
    for (final l in linkList) {
      if (!l.isSnake) continue;
      if (l.from == target.from && l.to == target.to) {
        return idx.isEven ? 1.0 : -1.0;
      }
      idx++;
    }
    return 1.0;
  }

  Future<void> _performAnimatedRoll() async {
    if (_game.isGameOver || _isAnimating) return;
    final en = AppL10n.isEn(context);
    final epoch = ++_animEpoch;
    _aiTimer?.cancel();

    final prevLinks = List<BoardLink>.from(_displayLinks);
    final actingIndex = _game.currentPlayerIndex;
    final actor = _game.players[actingIndex];

    // Pre-compute the engine result while keeping displayed state untouched
    // until each animated stage completes.
    final outcome = _game.roll();
    _persist();

    setState(() {
      _isAnimating = true;
      _activeTurnHighlight = actingIndex;
      _rollingDieValue = _uiRandom.nextInt(6) + 1;
      _statusMessage = en
          ? '${actor.name} is rolling...'
          : '${actor.name} در حال تاس انداختن...';
    });

    _sound.play(GameSound.dice);
    HapticsService.instance.lightTap();

    // 1. Dice tumble animation (~660ms)
    _diceTimer?.cancel();
    _diceTimer = Timer.periodic(SnakesPacing.diceFrameInterval, (_) {
      if (!mounted || epoch != _animEpoch) {
        _diceTimer?.cancel();
        return;
      }
      setState(() => _rollingDieValue = _uiRandom.nextInt(6) + 1);
    });

    if (!await _delayAlive(SnakesPacing.diceRollDuration, epoch)) {
      _diceTimer?.cancel();
      return;
    }
    _diceTimer?.cancel();

    setState(() {
      _rollingDieValue = outcome.die;
      _statusMessage = en
          ? '${actor.name} rolled ${outcome.die}'
          : '${actor.name} عدد ${outcome.die} آورد';
    });

    // 2. Brief readable pause after die lands (~400ms)
    if (!await _delayAlive(SnakesPacing.postRollPause, epoch)) return;

    // 3. Step-by-step square hopping animation (~250ms per square with bounce)
    if (outcome.landedSquare > outcome.fromSquare) {
      final target = outcome.landedSquare;
      var currentSq = outcome.fromSquare;

      if (currentSq == 0 && target == 1) {
        currentSq = 1;
        setState(() {
          _displayPositions[actingIndex] = 1;
          _hoppingPlayerId = actor.id;
          _hopTick++;
        });
        _sound.play(GameSound.move);
        if (!await _delayAlive(SnakesPacing.stepDuration, epoch)) return;
      } else {
        while (currentSq < target) {
          currentSq++;
          setState(() {
            _displayPositions[actingIndex] = currentSq;
            _hoppingPlayerId = actor.id;
            _hopTick++;
          });
          _sound.play(GameSound.move);
          if (!await _delayAlive(SnakesPacing.stepDuration, epoch)) return;
        }
      }
      setState(() => _hoppingPlayerId = null);
    }

    // 4. Pause & smooth glide along snake curve or ladder rail
    if ((outcome.climbedLadder || outcome.bittenBySnake) &&
        outcome.finalSquare != outcome.landedSquare) {
      final link = BoardLink(outcome.landedSquare, outcome.finalSquare);
      setState(() {
        _statusMessage = outcome.climbedLadder
            ? (en
                ? '${actor.name} found a ladder! ${link.from} → ${link.to}'
                : '${actor.name} روی نردبان افتاد! ${link.from} → ${link.to}')
            : (en
                ? 'Snake bite! ${actor.name} slides ${link.from} → ${link.to}'
                : 'مار! ${actor.name} از ${link.from} به ${link.to} سُر می‌خورد');
      });

      if (!await _delayAlive(SnakesPacing.linkPreSlidePause, epoch)) return;

      if (outcome.climbedLadder) {
        _sound.play(GameSound.bearOff);
      } else {
        _sound.play(GameSound.hit);
      }
      HapticsService.instance.impact();

      final waveSign =
          link.isSnake ? _snakeWaveSignFor(prevLinks, link) : 1.0;
      void onGlideTick() {
        if (!mounted || epoch != _animEpoch) return;
        final curved =
            Curves.easeInOutCubic.transform(_glideController.value);
        setState(() {
          _activeGlide = SnakesLinkGlide(
            playerId: actor.id,
            link: link,
            snakeWaveSign: waveSign,
            progress: curved,
          );
        });
      }

      _glideController.addListener(onGlideTick);
      try {
        await _glideController.forward(from: 0);
      } catch (_) {}
      _glideController.removeListener(onGlideTick);
      if (!mounted || epoch != _animEpoch) return;

      setState(() {
        _activeGlide = null;
        _displayPositions[actingIndex] = outcome.finalSquare;
      });
    }

    // 5. Build clear outcome status message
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
      msg = en
          ? '${actor.name} climbed ladder ${outcome.landedSquare} → ${outcome.finalSquare}!'
          : '${actor.name} از نردبان ${outcome.landedSquare} به ${outcome.finalSquare} رفت!';
    } else if (outcome.bittenBySnake) {
      msg = en
          ? 'Snake! ${actor.name} slid ${outcome.landedSquare} → ${outcome.finalSquare}'
          : 'مار! ${actor.name} از ${outcome.landedSquare} به ${outcome.finalSquare} برگشت';
    } else if (outcome.bonusTurn) {
      msg = en
          ? '${actor.name} rolled 6! Bonus roll'
          : '${actor.name} شش آورد! تاس جایزه دارد';
    } else {
      msg = en
          ? '${actor.name} moved to ${outcome.finalSquare}'
          : '${actor.name} به خانه ${outcome.finalSquare} رفت';
    }

    // 6. Challenge Mode: reveal the shifted board clearly AFTER the move finishes
    if (outcome.boardShifted && !outcome.isWin) {
      msg = en
          ? '$msg  •  Snakes & ladders shifted!'
          : '$msg  •  جای مارها و نردبان‌ها تغییر کرد!';
      setState(() {
        _displayLinks = List<BoardLink>.from(_game.links);
        _displayShiftGen = _game.shiftGeneration;
        _statusMessage = msg;
      });
      if (!await _delayAlive(SnakesPacing.challengeShiftDuration, epoch)) {
        return;
      }
    } else {
      setState(() => _statusMessage = msg);
    }

    setState(() {
      _isAnimating = false;
      _activeTurnHighlight = _game.currentPlayerIndex;
    });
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
    _cancelAllAnimations();
    PrefsService.instance.clearSnakesSession();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final isHumanTurn =
        !_game.isGameOver && !_isAnimating && !_game.currentPlayer.isAi;
    final displayDie = _rollingDieValue ?? _game.lastDie;
    final turnIdx = _activeTurnHighlight ?? _game.currentPlayerIndex;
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
                    icon: Icon(
                      Icons.exit_to_app_rounded,
                      size: 16,
                      color: c.danger,
                    ),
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
                  for (var i = 0; i < _game.players.length; i++)
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _game.players[i].id == turnIdx &&
                                  !_game.isGameOver
                              ? c.accent.withValues(alpha: 0.18)
                              : c.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _game.players[i].id == turnIdx &&
                                    !_game.isGameOver
                                ? c.accentStrong
                                : c.border,
                            width: _game.players[i].id == turnIdx ? 1.5 : 1,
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
                                        _game.players[i].id %
                                            snakesPlayerColors.length],
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    _game.players[i].name,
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
                                  ? 'Sq ${_displayPositions[i]}'
                                  : 'خانه ${_displayPositions[i]}',
                              style: TextStyle(
                                fontSize: 10,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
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
                    links: _displayLinks,
                    currentPlayerIndex: turnIdx,
                    displayPositions: _displayPositions,
                    activeGlide: _activeGlide,
                    hoppingPlayerId: _hoppingPlayerId,
                    hopTick: _hopTick,
                    shiftGeneration: _displayShiftGen,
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
                        if (displayDie != null)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 10),
                            child: DieWidget(
                              value: displayDie,
                              size: 46,
                            ),
                          ),
                        Expanded(
                          child: SizedBox(
                            height: 46,
                            child: _game.isGameOver && !_isAnimating
                                ? ElevatedButton.icon(
                                    key: const ValueKey(
                                      'snakes_play_again_button',
                                    ),
                                    onPressed: () {
                                      _cancelAllAnimations();
                                      setState(() {
                                        _game.reset();
                                        _syncVisualStateFromEngine();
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
                                    onPressed: isHumanTurn
                                        ? _performAnimatedRoll
                                        : null,
                                    icon: const Icon(Icons.casino_rounded),
                                    label: Text(
                                      _isAnimating
                                          ? (en
                                              ? 'Moving...'
                                              : 'در حال حرکت...')
                                          : isHumanTurn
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
