import 'package:material_ui/material_ui.dart';

import '../../engine/engine.dart';
import '../board_theme.dart';
import '../persian_text.dart';
import '../sound/sound_service.dart';
import '../widgets/backgammon_board.dart';
import '../widgets/checker_widget.dart';
import '../widgets/dice_widget.dart';
import '../widgets/khatam_painter.dart';
import '../widgets/scoreboard_dialog.dart';

/// Landscape offline two-player Persian Backgammon screen ("تخت جمشید")
/// fully themed by [BoardThemeScope], with player names, scoreboard, 120Hz glide,
/// multi-step turn undo, and wooden sound effects.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    this.controller,
    this.matchController,
  });

  final BackgammonGameController? controller;
  final MatchController? matchController;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final BackgammonGameController _game;
  late final MatchController _match;
  final SoundService _sound = SoundService.instance;

  int? _selectedSource;
  int _rollSequence = 0;
  int _flightSequence = 0;
  CheckerFlight? _lastFlight;
  bool _scoreRecordedForCurrentRound = false;

  @override
  void initState() {
    super.initState();
    _game = widget.controller ?? BackgammonGameController();
    _match = widget.matchController ?? MatchController();
    _syncAutoSelection();
  }

  void _syncAutoSelection() {
    if (_game.phase != GamePhase.moving) {
      _selectedSource = null;
      return;
    }
    if (_game.board.barCount(_game.currentPlayer) > 0 &&
        _game.movableSources.contains(barIndex)) {
      _selectedSource = barIndex;
    } else if (_selectedSource != null &&
        !_game.movableSources.contains(_selectedSource)) {
      _selectedSource = null;
    }
  }

  Map<int, List<BackgammonMove>> _destinationMap() {
    final source = _selectedSource;
    if (source == null || _game.phase != GamePhase.moving) {
      return const {};
    }
    final map = <int, List<BackgammonMove>>{};
    for (final move in _game.legalMovesFrom(source)) {
      map.putIfAbsent(move.to, () => []).add(move);
    }
    return map;
  }

  void _handleRollDice() {
    if (_game.phase != GamePhase.waitingForRoll) return;
    _sound.play(GameSound.dice);
    setState(() {
      _game.rollDice();
      _rollSequence++;
      _selectedSource = null;
      _syncAutoSelection();
    });
  }

  void _handleTapPoint(int pointIndex) {
    if (_game.phase != GamePhase.moving) return;

    final destMap = _destinationMap();
    final movesToPoint = destMap[pointIndex];

    if (movesToPoint != null && movesToPoint.isNotEmpty) {
      _executePreferredMove(movesToPoint);
      return;
    }

    setState(() {
      if (_selectedSource == pointIndex) {
        _selectedSource = null;
      } else if (_game.movableSources.contains(pointIndex)) {
        _selectedSource = pointIndex;
      } else {
        _selectedSource = null;
      }
    });
  }

  void _handleTapBar() {
    if (_game.phase != GamePhase.moving) return;
    if (!_game.movableSources.contains(barIndex)) return;
    setState(() {
      _selectedSource = _selectedSource == barIndex ? null : barIndex;
    });
  }

  void _handleTapBearOff() {
    if (_game.phase != GamePhase.moving) return;
    final destMap = _destinationMap();
    final bearOffMoves = destMap[bearOffIndex];
    if (bearOffMoves != null && bearOffMoves.isNotEmpty) {
      _executePreferredMove(bearOffMoves);
    }
  }

  void _executePreferredMove(List<BackgammonMove> candidates) {
    final sorted = List<BackgammonMove>.from(candidates)
      ..sort((a, b) => a.dieUsed.compareTo(b.dieUsed));
    final chosen = sorted.first;
    final movingPlayer = _game.currentPlayer;

    setState(() {
      final applied = _game.playMove(chosen);
      if (applied) {
        _flightSequence++;
        _lastFlight = CheckerFlight(
          id: _flightSequence,
          from: chosen.from,
          to: chosen.to,
          player: movingPlayer,
          isHit: chosen.isHit,
          isBearOff: chosen.isBearOff,
        );
        if (_game.phase == GamePhase.gameOver &&
            _game.result != null &&
            !_scoreRecordedForCurrentRound) {
          _match.recordRound(_game.result!);
          _scoreRecordedForCurrentRound = true;
          _sound.play(GameSound.win);
        }
      }
      _selectedSource = null;
      _syncAutoSelection();
    });
  }

  void _handleFlightLanded(CheckerFlight flight) {
    if (flight.isUndo) return;
    if (flight.isBearOff) {
      _sound.play(GameSound.bearOff);
    } else if (flight.isHit) {
      _sound.play(GameSound.hit);
    } else {
      _sound.play(GameSound.move);
    }
  }

  void _handleUndo() {
    if (!_game.canUndo) return;
    final actingPlayer = _game.undoOwner ?? _game.currentPlayer;
    setState(() {
      final undone = _game.undoLastMove();
      if (undone != null) {
        _sound.play(GameSound.undo);
        _flightSequence++;
        _lastFlight = CheckerFlight(
          id: _flightSequence,
          from: undone.to,
          to: undone.from,
          player: actingPlayer,
          isUndo: true,
        );
      }
      _selectedSource = null;
      _syncAutoSelection();
    });
  }

  void _handleConfirmTurn() {
    if (!_game.canConfirmTurn) return;
    setState(() {
      _game.confirmTurn();
      _selectedSource = null;
    });
  }

  void _handleToggleMute() {
    setState(() {
      _sound.toggleMute();
    });
  }

  void _handleNextRound() {
    setState(() {
      _game.reset();
      _selectedSource = null;
      _lastFlight = null;
      _scoreRecordedForCurrentRound = false;
    });
  }

  void _handleNewMatch() {
    setState(() {
      _match.clearScores();
      _game.reset();
      _selectedSource = null;
      _lastFlight = null;
      _scoreRecordedForCurrentRound = false;
    });
  }

  void _handleClearScores() {
    setState(() {
      _match.clearScores();
      if (_game.phase == GamePhase.gameOver) {
        _game.reset();
        _selectedSource = null;
        _lastFlight = null;
        _scoreRecordedForCurrentRound = false;
      }
    });
  }

  void _openScoreboard() {
    showDialog<void>(
      context: context,
      builder: (_) => ScoreboardDialog(
        match: _match,
        onNewMatch: _handleNewMatch,
        onClearScores: _handleClearScores,
      ),
    );
  }

  String _statusHint() {
    if (_game.phase == GamePhase.gameOver && _game.result != null) {
      final res = _game.result!;
      final winnerName = _match.nameOf(res.winner);
      if (_match.isMatchOver) {
        return '$winnerName برنده کل مسابقه شد!';
      }
      return '$winnerName برنده شد — ${winTypeTitle(res.winType)}';
    }
    if (_game.lastBlockedPlayer != null) {
      return '${_match.nameOf(_game.lastBlockedPlayer!)} حرکت نداشت — نوبت ${_match.nameOf(_game.currentPlayer)}';
    }
    if (_game.canConfirmTurn) {
      return 'نوبت ${_match.nameOf(_game.currentPlayer)} (تاس یا برگشت)';
    }
    if (_game.phase == GamePhase.waitingForRoll) {
      return 'نوبت ${_match.nameOf(_game.currentPlayer)}: تاس بیندازید';
    }
    if (_game.board.barCount(_game.currentPlayer) > 0) {
      return 'مهره روی بار را وارد تخته کنید';
    }
    if (_selectedSource == null) {
      return 'مهره را انتخاب کنید';
    }
    return 'خانه مقصد را لمس کنید';
  }

  @override
  Widget build(BuildContext context) {
    final p = BoardThemeScope.of(context);
    final destMap = _destinationMap();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.15,
            colors: [p.backgroundWarm, p.backgroundDeep],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _TopHudBar(
                    palette: p,
                    game: _game,
                    match: _match,
                    statusText: _statusHint(),
                    rollSequence: _rollSequence,
                    isMuted: _sound.isMuted,
                    onBack: () => Navigator.of(context).pop(),
                    onToggleMute: _handleToggleMute,
                    onOpenScoreboard: _openScoreboard,
                    onRollDice: _handleRollDice,
                    onUndo: _handleUndo,
                    onConfirmTurn: _handleConfirmTurn,
                    onReset: _handleNewMatch,
                  ),
                  Expanded(
                    child: BackgammonBoard(
                      board: _game.board,
                      currentPlayer: _game.currentPlayer,
                      selectedSource: _selectedSource,
                      movableSources: _game.movableSources,
                      destinationMoves: destMap,
                      lastFlight: _lastFlight,
                      onFlightLanded: _handleFlightLanded,
                      onTapPoint: _handleTapPoint,
                      onTapBar: _handleTapBar,
                      onTapBearOff: _handleTapBearOff,
                    ),
                  ),
                ],
              ),
              if (_game.phase == GamePhase.gameOver && _game.result != null)
                _GameOverOverlay(
                  palette: p,
                  result: _game.result!,
                  match: _match,
                  onNextRound: _handleNextRound,
                  onNewMatch: _handleNewMatch,
                  onOpenScoreboard: _openScoreboard,
                  onBackHome: () => Navigator.of(context).pop(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopHudBar extends StatelessWidget {
  const _TopHudBar({
    required this.palette,
    required this.game,
    required this.match,
    required this.statusText,
    required this.rollSequence,
    required this.isMuted,
    required this.onBack,
    required this.onToggleMute,
    required this.onOpenScoreboard,
    required this.onRollDice,
    required this.onUndo,
    required this.onConfirmTurn,
    required this.onReset,
  });

  final BoardPalette palette;
  final BackgammonGameController game;
  final MatchController match;
  final String statusText;
  final int rollSequence;
  final bool isMuted;
  final VoidCallback onBack;
  final VoidCallback onToggleMute;
  final VoidCallback onOpenScoreboard;
  final VoidCallback onRollDice;
  final VoidCallback onUndo;
  final VoidCallback onConfirmTurn;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final canRoll = game.phase == GamePhase.waitingForRoll;
    final canUndo = game.canUndo;
    final canConfirmTurn = game.canConfirmTurn;
    final undoCount = game.undoCount;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: palette.woodDarkest.withValues(alpha: 0.92),
        border: Border(
          bottom: BorderSide(
            color: palette.goldAccent.withValues(alpha: 0.45),
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'صفحه اصلی',
            onPressed: onBack,
            icon: Icon(
              Icons.home_rounded,
              color: palette.goldBright,
              size: 19,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
          ),
          IconButton(
            key: const ValueKey('mute_sound_button'),
            tooltip: isMuted ? 'روشن کردن صدا' : 'بی‌صدا کردن',
            onPressed: onToggleMute,
            icon: Icon(
              isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              color: isMuted
                  ? palette.textMuted.withValues(alpha: 0.65)
                  : palette.goldBright,
              size: 19,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
          ),
          const SizedBox(width: 2),
          _PlayerScorePill(
            palette: palette,
            player: Player.white,
            name: match.whiteName,
            score: match.whiteScore,
            isActive: game.currentPlayer == Player.white &&
                game.phase != GamePhase.gameOver,
          ),
          const SizedBox(width: 4),
          _PlayerScorePill(
            palette: palette,
            player: Player.black,
            name: match.blackName,
            score: match.blackScore,
            isActive: game.currentPlayer == Player.black &&
                game.phase != GamePhase.gameOver,
          ),
          const SizedBox(width: 4),
          Tooltip(
            message: 'جدول امتیاز دست‌ها (هدف ${toPersianDigits(match.targetScore)})',
            child: InkWell(
              key: const ValueKey('scoreboard_button'),
              onTap: onOpenScoreboard,
              borderRadius: BorderRadius.circular(9),
              child: Container(
                height: 30,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: palette.woodFrameDark,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: palette.goldAccent.withValues(alpha: 0.7),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.leaderboard_rounded,
                      size: 14,
                      color: palette.goldBright,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'هدف ${toPersianDigits(match.targetScore)}',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: palette.goldBright,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          if (!canConfirmTurn) ...[
            Expanded(
              child: Center(
                child: Text(
                  statusText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: palette.textCream,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
          ],
          Flexible(
            flex: canConfirmTurn ? 1 : 0,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DiceTray(
                      rolledDice: game.rolledDice,
                      remainingDice: game.remainingDice,
                      rollSequence: rollSequence,
                    ),
                    const SizedBox(width: 5),
                    ElevatedButton.icon(
                      key: const ValueKey('roll_dice_button'),
                      onPressed: canRoll ? onRollDice : null,
                      style: ElevatedButton.styleFrom(
                        disabledBackgroundColor:
                            palette.woodFrameMid.withValues(alpha: 0.55),
                        disabledForegroundColor:
                            palette.textMuted.withValues(alpha: 0.8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        minimumSize: const Size(0, 31),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        elevation: canRoll ? 3 : 0,
                      ),
                      icon: const Icon(Icons.casino_rounded, size: 15),
                      label: const Text('تاس', style: TextStyle(fontSize: 11.5)),
                    ),
                    const SizedBox(width: 4),
                    if (canConfirmTurn) ...[
                      ElevatedButton.icon(
                        key: const ValueKey('confirm_turn_button'),
                        onPressed: onConfirmTurn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: palette.emeraldHighlight,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 5,
                          ),
                          minimumSize: const Size(0, 31),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          elevation: 2,
                        ),
                        icon: const Icon(Icons.check_rounded, size: 14),
                        label: const Text(
                          'پایان نوبت',
                          style: TextStyle(fontSize: 11),
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    OutlinedButton.icon(
                      key: const ValueKey('undo_move_button'),
                      onPressed: canUndo ? onUndo : null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.goldBright,
                        disabledForegroundColor:
                            palette.textMuted.withValues(alpha: 0.45),
                        side: BorderSide(
                          color: canUndo
                              ? palette.goldBright
                              : palette.goldDark.withValues(alpha: 0.35),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 5,
                        ),
                        minimumSize: const Size(0, 31),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.undo_rounded, size: 14),
                      label: Text(
                        undoCount > 1
                            ? 'برگشت (${toPersianDigits(undoCount)})'
                            : 'برگشت',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Tooltip(
                      message: 'شروع مسابقه جدید',
                      child: InkWell(
                        key: const ValueKey('restart_game_button'),
                        onTap: onReset,
                        borderRadius: BorderRadius.circular(9),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: palette.goldAccent.withValues(alpha: 0.65),
                            ),
                          ),
                          child: Icon(
                            Icons.refresh_rounded,
                            size: 16,
                            color: palette.goldBright,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerScorePill extends StatelessWidget {
  const _PlayerScorePill({
    required this.palette,
    required this.player,
    required this.name,
    required this.score,
    required this.isActive,
  });

  final BoardPalette palette;
  final Player player;
  final String name;
  final int score;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      constraints: const BoxConstraints(maxWidth: 94),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      decoration: BoxDecoration(
        color: isActive
            ? palette.woodFrameMid
            : palette.woodDarkest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isActive
              ? palette.goldBright
              : palette.goldDark.withValues(alpha: 0.35),
          width: isActive ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CheckerWidget(player: player, size: 15),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive ? palette.goldBright : palette.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: isActive
                  ? palette.goldAccent
                  : palette.woodDarkest.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              toPersianDigits(score),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isActive ? palette.woodDarkest : palette.textCream,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GameOverOverlay extends StatelessWidget {
  const _GameOverOverlay({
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
        child: Container(
          constraints: const BoxConstraints(maxWidth: 460),
          margin: const EdgeInsets.all(16),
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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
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
                          size: 38,
                        )
                      else
                        const KhatamStarEmblem(size: 36),
                      const SizedBox(width: 10),
                      CheckerWidget(player: result.winner, size: 34),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isMatchOver
                        ? '$winnerName برنده کل مسابقه شد!'
                        : '$winnerName برنده دست ${toPersianDigits(match.rounds.length)} شد!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: palette.goldBright,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: palette.emeraldHighlight.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: palette.emeraldBright),
                    ),
                    child: Text(
                      '${winTypeTitle(result.winType)} (+${toPersianDigits(winTypePoints(result.winType))} امتیاز)',
                      style: const TextStyle(
                        fontSize: 14.5,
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
                      fontSize: 13,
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
                          icon: const Icon(Icons.play_arrow_rounded, size: 20),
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
    );
  }
}
