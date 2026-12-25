import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/sound/sound_service.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/persian_text.dart';
import '../../../core/widgets/dice_widget.dart';
import '../engine/mensch_engine.dart';
import 'mensch_board_widget.dart';

/// Portrait entry/lobby screen for offline Mensch / Ludo («منچ»).
class MenschEntryScreen extends StatefulWidget {
  const MenschEntryScreen({super.key});

  @override
  State<MenschEntryScreen> createState() => _MenschEntryScreenState();
}

class _MenschEntryScreenState extends State<MenschEntryScreen> {
  int _playerCount = 2;
  final List<bool> _isAiFlags = [false, true, true, true];
  bool _safeSquaresEnabled = true;
  MenschGameController? _savedSession;

  static const _colorNames = ['قرمز', 'سبز', 'زرد', 'آبی'];

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final raw = await PrefsService.instance.loadMenschSessionJson();
    final restored = MenschGameController.tryDecodeJson(raw);
    if (!mounted) return;
    setState(() => _savedSession = restored);
  }

  Future<void> _openGame(MenschGameController controller) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MenschGameScreen(controller: controller),
      ),
    );
    if (mounted) _loadSaved();
  }

  void _startNewGame() {
    // For 2 players, place them on opposite corners (Red 0 & Yellow 2).
    final colorIndices =
        _playerCount == 2 ? [0, 2] : [for (var i = 0; i < _playerCount; i++) i];
    final players = [
      for (var i = 0; i < _playerCount; i++)
        MenschPlayer(
          id: i,
          colorIndex: colorIndices[i],
          name: i == 0
              ? 'شما (${_colorNames[colorIndices[i]]})'
              : (_isAiFlags[i]
                  ? 'هوش (${_colorNames[colorIndices[i]]})'
                  : 'بازیکن ${toPersianDigits(i + 1)}'),
          isAi: i == 0 ? false : _isAiFlags[i],
        ),
    ];
    final ctrl = MenschGameController(
      players: players,
      safeSquaresEnabled: _safeSquaresEnabled,
    );
    PrefsService.instance.saveMenschSessionJson(ctrl.encodeJson());
    _openGame(ctrl);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final previewColors =
        _playerCount == 2 ? [0, 2] : [for (var i = 0; i < _playerCount; i++) i];

    return Scaffold(
      backgroundColor: c.bgBottom,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          key: const ValueKey('mensch_back_button'),
          tooltip: 'بازگشت',
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back_rounded, color: c.accentStrong),
        ),
        title: Text(
          'منچ',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: c.textPrimary,
          ),
        ),
        iconTheme: IconThemeData(color: c.accentStrong),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            if (_savedSession != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.accentStrong, width: 1.4),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.play_circle_filled_rounded,
                            color: c.accentStrong),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'بازی منچ نیمه‌تمام ذخیره شده',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      key: const ValueKey('mensch_resume_button'),
                      onPressed: () => _openGame(_savedSession!),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('ادامه بازی قبلی'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'تعداد بازیکنان',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final count in [2, 3, 4])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Center(
                                child: Text('${toPersianDigits(count)} نفره'),
                              ),
                              selected: _playerCount == count,
                              onSelected: (_) =>
                                  setState(() => _playerCount = count),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'ترکیب بازیکنان (انسان / هوش مصنوعی)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < _playerCount; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: menschColors[previewColors[i]],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              i == 0
                                  ? 'شما (${_colorNames[previewColors[i]]})'
                                  : 'بازیکن ${toPersianDigits(i + 1)} (${_colorNames[previewColors[i]]})',
                              style: TextStyle(
                                color: c.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (i > 0)
                            SegmentedButton<bool>(
                              segments: const [
                                ButtonSegment(value: false, label: Text('انسان')),
                                ButtonSegment(value: true, label: Text('هوش')),
                              ],
                              selected: {_isAiFlags[i]},
                              onSelectionChanged: (sel) =>
                                  setState(() => _isAiFlags[i] = sel.first),
                            ),
                        ],
                      ),
                    ),
                  const Divider(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'خانه‌های امن (ستاره‌دار ★)',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              'در خانه‌های شروع هر رنگ، مهره‌ها زده نمی‌شوند',
                              style:
                                  TextStyle(fontSize: 11.5, color: c.textMuted),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _safeSquaresEnabled,
                        onChanged: (v) =>
                            setState(() => _safeSquaresEnabled = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      key: const ValueKey('mensch_start_button'),
                      onPressed: _startNewGame,
                      icon: const Icon(Icons.grid_view_rounded),
                      label: const Text(
                        'شروع بازی جدید',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Active portrait Mensch / Ludo screen with bottom one-handed controls.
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
  String _statusMessage = 'تاس بیندازید! با آوردن ۶ مهره وارد زمین می‌شود';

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
      _aiTimer = Timer(const Duration(milliseconds: 520), () {
        if (!mounted ||
            _game.isGameOver ||
            !_game.currentPlayer.isAi ||
            _game.phase != MenschPhase.waitingForRoll) {
          return;
        }
        _handleRoll();
      });
    } else if (_game.phase == MenschPhase.selectingPawn) {
      _aiTimer = Timer(const Duration(milliseconds: 420), () {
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
    final rollerName = _game.currentPlayer.name;
    _sound.play(GameSound.dice);
    final die = _game.rollDice();

    if (_game.lastTurnAutoSkipped) {
      setState(() {
        _statusMessage =
            '$rollerName عدد ${toPersianDigits(die)} آورد — حرکتی نداشت، نوبت ${_game.currentPlayer.name}';
      });
    } else {
      setState(() {
        _statusMessage =
            '$rollerName عدد ${toPersianDigits(die)} آورد — مهره را انتخاب کنید';
      });
    }
    _persist();
    _scheduleAiIfNeeded();
  }

  void _handleSelectPawn(int pawnIndex) {
    if (_game.phase != MenschPhase.selectingPawn) return;
    final outcome = _game.movePawn(pawnIndex);
    if (outcome == null) return;
    final actor = _game.players[outcome.playerIndex];

    String msg;
    if (outcome.isWin) {
      _sound.play(GameSound.win);
      msg = '${actor.name} هر ۴ مهره را به خانه رساند و برنده شد!';
    } else if (outcome.capturedOpponent) {
      _sound.play(GameSound.hit);
      msg = outcome.bonusTurn
          ? '${actor.name} مهره حریف را زد و با ۶ تاس جایزه گرفت!'
          : '${actor.name} مهره حریف را زد!';
    } else if (outcome.enteredHome) {
      _sound.play(GameSound.bearOff);
      msg = outcome.bonusTurn
          ? '${actor.name} وارد خانه امن پایان شد! تاس جایزه'
          : '${actor.name} مهره را به خانه پایان رساند';
    } else if (outcome.enteredFromYard) {
      _sound.play(GameSound.move);
      msg = '${actor.name} مهره جدید وارد زمین کرد — تاس جایزه!';
    } else if (outcome.bonusTurn) {
      _sound.play(GameSound.move);
      msg = '${actor.name} شش آورد! دوباره تاس بیندازید';
    } else {
      _sound.play(GameSound.move);
      msg = 'نوبت ${_game.currentPlayer.name}';
    }

    setState(() => _statusMessage = msg);
    _persist();
    _scheduleAiIfNeeded();
  }

  Future<void> _confirmEndGame() async {
    final c = AppThemeScope.colorsOf(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        title: Text('پایان بازی و شروع جدید',
            style: TextStyle(color: c.textPrimary, fontSize: 16)),
        content: Text(
          'بازی فعلی بسته می‌شود و ذخیره آن پاک خواهد شد. مطمئن هستید؟',
          style: TextStyle(color: c.textMuted, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('انصراف'),
          ),
          ElevatedButton(
            key: const ValueKey('mensch_confirm_end_button'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: c.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('پایان بازی'),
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
    final canHumanRoll = !_game.isGameOver &&
        !_game.currentPlayer.isAi &&
        _game.phase == MenschPhase.waitingForRoll;

    return Scaffold(
      backgroundColor: c.bgBottom,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top bar
              Row(
                children: [
                  IconButton(
                    tooltip: 'بازگشت',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.arrow_back_rounded, color: c.accentStrong),
                  ),
                  Expanded(
                    child: Text(
                      'منچ',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: _sound.isMuted ? 'روشن کردن صدا' : 'بی‌صدا',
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
                      'پایان و جدید',
                      style: TextStyle(fontSize: 12, color: c.danger),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Compact players strip
              Row(
                children: [
                  for (final p in _game.players)
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 6),
                        decoration: BoxDecoration(
                          color: p.id == _game.currentPlayerIndex &&
                                  !_game.isGameOver
                              ? menschColors[p.colorIndex]
                                  .withValues(alpha: 0.18)
                              : c.surface,
                          borderRadius: BorderRadius.circular(11),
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
                                  width: 10,
                                  height: 10,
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
                            const SizedBox(height: 2),
                            Text(
                              'پایان: ${toPersianDigits(p.finishedCount)}/۴',
                              style: TextStyle(
                                fontSize: 10,
                                color: c.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),

              // Centered 11x11 Mensch board
              Expanded(
                child: Center(
                  child: MenschBoardWidget(
                    game: _game,
                    onTapPawn: _handleSelectPawn,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Bottom one-handed dice controls
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.borderStrong),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _statusMessage,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _game.isGameOver ? c.success : c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (_game.lastDie != null)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 12),
                            child: DieWidget(
                              value: _game.lastDie!,
                              size: 46,
                            ),
                          ),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: _game.isGameOver
                                ? ElevatedButton.icon(
                                    key: const ValueKey(
                                        'mensch_play_again_button'),
                                    onPressed: () {
                                      setState(() {
                                        _game.reset();
                                        _statusMessage =
                                            'بازی جدید شروع شد! تاس بیندازید';
                                      });
                                      _persist();
                                      _scheduleAiIfNeeded();
                                    },
                                    icon: const Icon(Icons.replay_rounded),
                                    label: const Text('بازی دوباره'),
                                  )
                                : ElevatedButton.icon(
                                    key: const ValueKey('mensch_roll_button'),
                                    onPressed:
                                        canHumanRoll ? _handleRoll : null,
                                    icon: const Icon(Icons.casino_rounded),
                                    label: Text(
                                      _game.phase == MenschPhase.selectingPawn &&
                                              !_game.currentPlayer.isAi
                                          ? 'یکی از مهره‌های درخشان را لمس کنید'
                                          : canHumanRoll
                                              ? 'انداختن تاس (${_game.currentPlayer.name})'
                                              : 'نوبت ${_game.currentPlayer.name}...',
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
