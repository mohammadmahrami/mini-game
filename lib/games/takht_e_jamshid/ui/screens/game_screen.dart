import 'package:material_ui/material_ui.dart';

import '../../../../core/haptics/haptics_service.dart';
import '../../../../core/l10n/app_l10n.dart';
import '../../../../core/sound/sound_service.dart';
import '../../../../core/stats/stats_service.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../core/theme/board_theme.dart';
import '../../engine/engine.dart';
import '../widgets/backgammon_board.dart';
import '../widgets/game/game_over_overlay.dart';
import '../widgets/game/game_side_panel.dart';
import '../widgets/scoreboard_dialog.dart';
import 'game_ai_runner.dart';
import 'game_status_formatter.dart';

/// Landscape offline Persian Backgammon screen ("تخت جمشید"):
/// - Supports both 2-player local (with optional Tabletop Mode 180° flip) and
///   single-player vs built-in AI (Easy / Medium / Hard on Isolate)
/// - On-board Tap-to-Roll pill & active-turn golden glow
/// - Narrow thumb-zone side control column + full-height responsive board
/// - Opening single-die roll, 120Hz glide animations, multi-step turn undo,
///   sound effects, and automatic unfinished-game persistence.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    this.controller,
    this.matchController,
    this.requireOpeningRoll = true,
    this.vsAi = false,
    this.aiDifficulty = AiDifficulty.medium,
    this.tabletopMode = false,
    this.autoMoveSingle = false,
  });

  final BackgammonGameController? controller;
  final MatchController? matchController;
  final bool requireOpeningRoll;
  final bool vsAi;
  final AiDifficulty aiDifficulty;
  final bool tabletopMode;
  final bool autoMoveSingle;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final BackgammonGameController _game;
  late final MatchController _match;
  late final GameAiRunner _aiRunner;
  final SoundService _sound = SoundService.instance;

  int? _selectedSource;
  int _rollSequence = 0;
  int _flightSequence = 0;
  CheckerFlight? _lastFlight;
  bool _scoreRecordedForCurrentRound = false;

  bool get _isAiActive => _aiRunner.isAiControllingTurn;

  bool get _useOpeningRollOnReset =>
      widget.controller == null ? widget.requireOpeningRoll : false;

  @override
  void initState() {
    super.initState();
    _game = widget.controller ??
        BackgammonGameController(requireOpeningRoll: widget.requireOpeningRoll);
    _match = widget.matchController ?? MatchController();
    _scoreRecordedForCurrentRound = _game.phase == GamePhase.gameOver;
    _aiRunner = GameAiRunner(
      vsAi: widget.vsAi,
      difficulty: widget.aiDifficulty,
      game: _game,
      isMounted: () => mounted,
      onRollOpening: _performAiOpeningRoll,
      onRollForAi: _performAiDiceRoll,
      onApplyAiMove: _performAiMove,
      onConfirmAiTurn: _performAiConfirmTurn,
    );
    _syncAutoSelection();
    _aiRunner.scheduleIfNeeded();
  }

  @override
  void dispose() {
    _aiRunner.dispose();
    super.dispose();
  }

  void _persistSession() {
    if (_match.isMatchOver) {
      PrefsService.instance.clearSavedGameSession();
    } else {
      PrefsService.instance.saveGameSession(
        _game,
        _match,
        vsAi: widget.vsAi,
        aiDifficulty: widget.aiDifficulty,
      );
    }
  }

  void _syncAutoSelection() {
    if (_game.phase != GamePhase.moving || _isAiActive) {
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

  void _performOpeningRoll() {
    _sound.play(GameSound.dice);
    HapticsService.instance.lightTap();
    setState(() {
      if (widget.vsAi) {
        _game.rollHumanOpeningDie();
      } else {
        _game.rollOpeningDice();
      }
      _rollSequence++;
      _selectedSource = null;
      _syncAutoSelection();
    });
    _persistSession();
  }

  void _performAiOpeningRoll() {
    _sound.play(GameSound.dice);
    HapticsService.instance.lightTap();
    setState(() {
      _game.resolveAiOpeningDie();
      _rollSequence++;
      _selectedSource = null;
      _syncAutoSelection();
    });
    _persistSession();
  }

  void _performAiDiceRoll() {
    _sound.play(GameSound.dice);
    HapticsService.instance.lightTap();
    setState(() {
      if (_game.canConfirmTurn) {
        _game.confirmTurn();
      }
      _game.rollDice();
      _rollSequence++;
      _selectedSource = null;
    });
    _persistSession();
  }

  void _performAiMove(BackgammonMove nextMove) {
    setState(() {
      final applied = _game.playMove(nextMove);
      if (applied) {
        _flightSequence++;
        _lastFlight = CheckerFlight(
          id: _flightSequence,
          from: nextMove.from,
          to: nextMove.to,
          player: Player.black,
          isHit: nextMove.isHit,
          isBearOff: nextMove.isBearOff,
        );
        if (_game.phase == GamePhase.gameOver &&
            _game.result != null &&
            !_scoreRecordedForCurrentRound) {
          _match.recordRound(_game.result!);
          _scoreRecordedForCurrentRound = true;
          _sound.play(GameSound.win);
          HapticsService.instance.win();
          StatsService.instance.recordGame(
            'takht_e_jamshid',
            won: _game.result!.winner == Player.white,
          );
        } else if (_game.canConfirmTurn && _game.undoOwner == Player.black) {
          _game.confirmTurn();
        }
      }
      _selectedSource = null;
      _syncAutoSelection();
    });
    _persistSession();
  }

  void _performAiConfirmTurn() {
    setState(() {
      _game.confirmTurn();
      _syncAutoSelection();
    });
    _persistSession();
  }

  Map<int, List<BackgammonMove>> _destinationMap() {
    final source = _selectedSource;
    if (source == null || _game.phase != GamePhase.moving || _isAiActive) {
      return const {};
    }
    final map = <int, List<BackgammonMove>>{};
    for (final move in _game.legalMovesFrom(source)) {
      map.putIfAbsent(move.to, () => []).add(move);
    }
    return map;
  }

  void _handleOpeningRoll() {
    if (_game.phase != GamePhase.openingRoll || _isAiActive) return;
    _performOpeningRoll();
    _aiRunner.scheduleIfNeeded();
  }

  void _handleRollDice() {
    if (_game.phase != GamePhase.waitingForRoll || _isAiActive) return;
    _sound.play(GameSound.dice);
    HapticsService.instance.lightTap();
    setState(() {
      _game.rollDice();
      _rollSequence++;
      _selectedSource = null;
      _syncAutoSelection();
    });
    _persistSession();
    _aiRunner.scheduleIfNeeded();
  }

  void _handleTapPoint(int pointIndex) {
    if (_game.phase != GamePhase.moving || _isAiActive) return;

    final destMap = _destinationMap();
    final movesToPoint = destMap[pointIndex];

    if (movesToPoint != null && movesToPoint.isNotEmpty) {
      _executePreferredMove(movesToPoint);
      return;
    }

    // By default (autoMoveSingle == false), ALWAYS select the checker and show
    // the crisp green legal destination highlight(s) first so the player can
    // preview & confirm by tapping the target point (or bear-off tray).
    if (widget.autoMoveSingle && _game.movableSources.contains(pointIndex)) {
      final fromMoves = _game.legalMovesFrom(pointIndex);
      if (fromMoves.length == 1) {
        _executePreferredMove(fromMoves);
        return;
      }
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
    if (_game.phase != GamePhase.moving || _isAiActive) return;
    if (!_game.movableSources.contains(barIndex)) return;
    if (widget.autoMoveSingle) {
      final fromBar = _game.legalMovesFrom(barIndex);
      if (fromBar.length == 1) {
        _executePreferredMove(fromBar);
        return;
      }
    }
    setState(() {
      _selectedSource = _selectedSource == barIndex ? null : barIndex;
    });
  }

  void _handleTapBearOff() {
    if (_game.phase != GamePhase.moving || _isAiActive) return;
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
          HapticsService.instance.win();
          StatsService.instance.recordGame(
            'takht_e_jamshid',
            won: _game.result!.winner == Player.white,
          );
        }
      }
      _selectedSource = null;
      _syncAutoSelection();
    });
    _persistSession();
    _aiRunner.scheduleIfNeeded();
  }

  void _handleFlightLanded(CheckerFlight flight) {
    if (flight.isUndo) return;
    if (flight.isBearOff) {
      _sound.play(GameSound.bearOff);
      HapticsService.instance.lightTap();
    } else if (flight.isHit) {
      _sound.play(GameSound.hit);
      HapticsService.instance.impact();
    } else {
      _sound.play(GameSound.move);
    }
  }

  void _handleUndo() {
    if (!_game.canUndo || _isAiActive) return;
    _aiRunner.cancel();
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
    _persistSession();
  }

  void _handleConfirmTurn() {
    if (!_game.canConfirmTurn || _isAiActive) return;
    _aiRunner.cancel();
    setState(() {
      _game.confirmTurn();
      _selectedSource = null;
    });
    _persistSession();
    _aiRunner.scheduleIfNeeded();
  }

  void _handleToggleMute() {
    setState(() => _sound.toggleMute());
  }

  void _handleNextRound() {
    _aiRunner.cancel();
    setState(() {
      _game.reset(requireOpeningRoll: _useOpeningRollOnReset);
      _selectedSource = null;
      _lastFlight = null;
      _scoreRecordedForCurrentRound = false;
    });
    _persistSession();
    _aiRunner.scheduleIfNeeded();
  }

  void _handleNewMatch() {
    _aiRunner.cancel();
    setState(() {
      _match.clearScores();
      _game.reset(requireOpeningRoll: _useOpeningRollOnReset);
      _selectedSource = null;
      _lastFlight = null;
      _scoreRecordedForCurrentRound = false;
    });
    PrefsService.instance.clearSavedGameSession();
    _aiRunner.scheduleIfNeeded();
  }

  void _handleClearScores() {
    _aiRunner.cancel();
    setState(() {
      _match.clearScores();
      if (_game.phase == GamePhase.gameOver) {
        _game.reset(requireOpeningRoll: _useOpeningRollOnReset);
        _selectedSource = null;
        _lastFlight = null;
        _scoreRecordedForCurrentRound = false;
      }
    });
    _persistSession();
  }

  Future<void> _confirmEndGameAndExit() async {
    final p = BoardThemeScope.of(context);
    final en = AppL10n.isEn(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.woodDarkest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.goldAccent.withValues(alpha: 0.5)),
        ),
        title: Text(
          en ? 'End Game & Start New' : 'پایان بازی و شروع جدید',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: p.goldBright,
          ),
        ),
        content: Text(
          en
              ? 'This will end the current match and clear its saved progress. Are you sure?'
              : 'بازی فعلی به پایان می‌رسد و ذخیره آن پاک می‌شود تا بتوانید بازی جدیدی شروع کنید. مطمئن هستید؟',
          style: TextStyle(fontSize: 12.5, height: 1.5, color: p.textCream),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              en ? 'Cancel' : 'انصراف',
              style: TextStyle(color: p.textMuted),
            ),
          ),
          ElevatedButton(
            key: const ValueKey('confirm_end_game_button'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent.shade700,
              foregroundColor: Colors.white,
            ),
            child: Text(en ? 'End Game' : 'پایان بازی'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _aiRunner.cancel();
    PrefsService.instance.clearSavedGameSession();
    Navigator.of(context).pop();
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

  @override
  Widget build(BuildContext context) {
    final p = BoardThemeScope.of(context);
    final destMap = _destinationMap();
    final effectiveTabletop = widget.tabletopMode && !widget.vsAi;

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
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GameSidePanel(
                    palette: p,
                    game: _game,
                    match: _match,
                    statusText: formatBackgammonStatusHint(
                      game: _game,
                      match: _match,
                      isAiActive: _isAiActive,
                      vsAi: widget.vsAi,
                      selectedSource: _selectedSource,
                      isEn: AppL10n.isEn(context),
                    ),
                    rollSequence: _rollSequence,
                    isMuted: _sound.isMuted,
                    tabletopMode: effectiveTabletop,
                    isAiTurn: _isAiActive,
                    onBack: () => Navigator.of(context).pop(),
                    onToggleMute: _handleToggleMute,
                    onOpenScoreboard: _openScoreboard,
                    onOpeningRoll: _handleOpeningRoll,
                    onRollDice: _handleRollDice,
                    onUndo: _handleUndo,
                    onConfirmTurn: _handleConfirmTurn,
                    onReset: _handleNewMatch,
                    onEndGame: _confirmEndGameAndExit,
                  ),
                  Expanded(
                    child: BackgammonBoard(
                      board: _game.board,
                      currentPlayer: _game.currentPlayer,
                      selectedSource: _selectedSource,
                      movableSources:
                          _isAiActive ? const {} : _game.movableSources,
                      destinationMoves: destMap,
                      lastFlight: _lastFlight,
                      phase: _game.phase,
                      rolledDice: _game.rolledDice,
                      remainingDice: _game.remainingDice,
                      rollSequence: _rollSequence,
                      tabletopMode: effectiveTabletop,
                      isAiTurn: _isAiActive,
                      onTapRollDice: _handleRollDice,
                      onTapOpeningRoll: _handleOpeningRoll,
                      onFlightLanded: _handleFlightLanded,
                      onTapPoint: _handleTapPoint,
                      onTapBar: _handleTapBar,
                      onTapBearOff: _handleTapBearOff,
                    ),
                  ),
                ],
              ),
              if (_game.phase == GamePhase.gameOver && _game.result != null)
                GameOverOverlay(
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
