import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/sound/sound_service.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/persian_text.dart';
import '../../../core/widgets/dice_widget.dart';
import '../engine/snakes_engine.dart';
import 'snakes_board_widget.dart';

/// Portrait entry/lobby screen for offline Snakes & Ladders («مار و پله»).
class SnakesEntryScreen extends StatefulWidget {
  const SnakesEntryScreen({super.key});

  @override
  State<SnakesEntryScreen> createState() => _SnakesEntryScreenState();
}

class _SnakesEntryScreenState extends State<SnakesEntryScreen> {
  int _playerCount = 2;
  final List<bool> _isAiFlags = [false, true, true, true];
  bool _requireSixToStart = false;
  SnakesGameController? _savedSession;

  static const _defaultNames = [
    'بازیکن ۱',
    'بازیکن ۲',
    'بازیکن ۳',
    'بازیکن ۴',
  ];

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final raw = await PrefsService.instance.loadSnakesSessionJson();
    final restored = SnakesGameController.tryDecodeJson(raw);
    if (!mounted) return;
    setState(() => _savedSession = restored);
  }

  Future<void> _openGame(SnakesGameController controller) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SnakesGameScreen(controller: controller),
      ),
    );
    if (mounted) _loadSaved();
  }

  void _startNewGame() {
    final players = [
      for (var i = 0; i < _playerCount; i++)
        SnakesPlayer(
          id: i,
          name: i == 0
              ? 'شما'
              : (_isAiFlags[i]
                  ? 'هوش مصنوعی ${toPersianDigits(i)}'
                  : _defaultNames[i]),
          isAi: i == 0 ? false : _isAiFlags[i],
        ),
    ];
    final ctrl = SnakesGameController(
      players: players,
      requireSixToStart: _requireSixToStart,
    );
    PrefsService.instance.saveSnakesSessionJson(ctrl.encodeJson());
    _openGame(ctrl);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    return Scaffold(
      backgroundColor: c.bgBottom,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          key: const ValueKey('snakes_back_button'),
          tooltip: 'بازگشت',
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back_rounded, color: c.accentStrong),
        ),
        title: Text(
          'مار و پله',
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
                            'بازی نیمه‌تمام ذخیره شده',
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
                      key: const ValueKey('snakes_resume_button'),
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
                              color: snakesPlayerColors[i],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              i == 0 ? 'بازیکن ۱ (شما)' : _defaultNames[i],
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
                              'شروع فقط با آوردن ۶',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              'بازیکنان تا وقتی ۶ نیاورند وارد خانه ۱ نمی‌شوند',
                              style:
                                  TextStyle(fontSize: 11.5, color: c.textMuted),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _requireSixToStart,
                        onChanged: (v) =>
                            setState(() => _requireSixToStart = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      key: const ValueKey('snakes_start_button'),
                      onPressed: _startNewGame,
                      icon: const Icon(Icons.casino_rounded),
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

/// Active portrait Snakes & Ladders game screen with bottom one-handed controls.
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
  String _statusMessage = 'تاس بیندازید تا بازی شروع شود!';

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
    _aiTimer = Timer(const Duration(milliseconds: 560), () {
      if (!mounted || _game.isGameOver || !_game.currentPlayer.isAi) return;
      _performRoll();
    });
  }

  void _performRoll() {
    if (_game.isGameOver) return;
    _sound.play(GameSound.dice);
    final outcome = _game.roll();
    final actor = _game.players[outcome.playerIndex];

    String msg;
    if (outcome.isWin) {
      _sound.play(GameSound.win);
      msg = '${actor.name} به خانه ۱۰۰ رسید و برنده شد!';
    } else if (outcome.neededSixToStart) {
      msg = '${actor.name} عدد ${toPersianDigits(outcome.die)} آورد (برای شروع ۶ لازم است)';
    } else if (outcome.overshot100) {
      msg = '${actor.name} عدد ${toPersianDigits(outcome.die)} آورد — برای خانه ۱۰۰ عدد دقیق لازم است';
    } else if (outcome.climbedLadder) {
      _sound.play(GameSound.bearOff);
      msg = '${actor.name} از نردبان ${toPersianDigits(outcome.landedSquare)} به ${toPersianDigits(outcome.finalSquare)} رفت!';
    } else if (outcome.bittenBySnake) {
      _sound.play(GameSound.hit);
      msg = 'مار! ${actor.name} از ${toPersianDigits(outcome.landedSquare)} به ${toPersianDigits(outcome.finalSquare)} برگشت';
    } else if (outcome.bonusTurn) {
      _sound.play(GameSound.move);
      msg = '${actor.name} شش آورد! تاس جایزه دارد';
    } else {
      _sound.play(GameSound.move);
      msg = '${actor.name} به خانه ${toPersianDigits(outcome.finalSquare)} رفت';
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
            key: const ValueKey('snakes_confirm_end_button'),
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
    PrefsService.instance.clearSnakesSession();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final isHumanTurn = !_game.isGameOver && !_game.currentPlayer.isAi;

    return Scaffold(
      backgroundColor: c.bgBottom,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top utility bar
              Row(
                children: [
                  IconButton(
                    tooltip: 'بازگشت',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.arrow_back_rounded, color: c.accentStrong),
                  ),
                  Expanded(
                    child: Text(
                      'مار و پله',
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
                    key: const ValueKey('snakes_end_game_button'),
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
                              ? c.accent.withValues(alpha: 0.18)
                              : c.surface,
                          borderRadius: BorderRadius.circular(11),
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
                                  width: 10,
                                  height: 10,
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
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'خانه ${toPersianDigits(p.position)}',
                              style: TextStyle(
                                fontSize: 10.5,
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

              // Centered square 10x10 board
              Expanded(
                child: Center(
                  child: SnakesBoardWidget(
                    players: _game.players,
                    links: _game.links,
                    currentPlayerIndex: _game.currentPlayerIndex,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Status bar + bottom one-handed dice controls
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
                                        'snakes_play_again_button'),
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
                                    key: const ValueKey('snakes_roll_button'),
                                    onPressed:
                                        isHumanTurn ? _performRoll : null,
                                    icon: const Icon(Icons.casino_rounded),
                                    label: Text(
                                      isHumanTurn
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
