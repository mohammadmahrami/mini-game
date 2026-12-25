import 'package:material_ui/material_ui.dart';

import '../../engine/engine.dart';
import '../board_theme.dart';
import '../persian_text.dart';
import '../sound/sound_service.dart';
import '../storage/prefs_service.dart';
import '../widgets/backgammon_board.dart';
import '../widgets/game/game_over_overlay.dart';
import '../widgets/game/game_side_panel.dart';
import '../widgets/scoreboard_dialog.dart';

/// Landscape offline two-player Persian Backgammon screen ("تخت جمشید")
/// with a narrow thumb-zone side control column, full-height responsive board,
/// opening single-die roll, 120Hz glide animations, multi-step turn undo,
/// sound effects, and automatic unfinished-game persistence.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    this.controller,
    this.matchController,
    this.requireOpeningRoll = true,
  });

  final BackgammonGameController? controller;
  final MatchController? matchController;

  /// When [controller] is null, determines whether a fresh match starts with
  /// the opening single-die roll (قرعه تک‌تاس).
  final bool requireOpeningRoll;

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
    _game = widget.controller ??
        BackgammonGameController(requireOpeningRoll: widget.requireOpeningRoll);
    _match = widget.matchController ?? MatchController();
    _scoreRecordedForCurrentRound = _game.phase == GamePhase.gameOver;
    _syncAutoSelection();
  }

  bool get _useOpeningRollOnReset =>
      widget.controller == null ? widget.requireOpeningRoll : false;

  void _persistSession() {
    if (_match.isMatchOver) {
      PrefsService.instance.clearSavedGameSession();
    } else {
      PrefsService.instance.saveGameSession(_game, _match);
    }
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

  void _handleOpeningRoll() {
    if (_game.phase != GamePhase.openingRoll) return;
    _sound.play(GameSound.dice);
    setState(() {
      _game.rollOpeningDice();
      _rollSequence++;
      _selectedSource = null;
      _syncAutoSelection();
    });
    _persistSession();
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
    _persistSession();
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
    _persistSession();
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
    _persistSession();
  }

  void _handleConfirmTurn() {
    if (!_game.canConfirmTurn) return;
    setState(() {
      _game.confirmTurn();
      _selectedSource = null;
    });
    _persistSession();
  }

  void _handleToggleMute() {
    setState(() {
      _sound.toggleMute();
    });
  }

  void _handleNextRound() {
    setState(() {
      _game.reset(requireOpeningRoll: _useOpeningRollOnReset);
      _selectedSource = null;
      _lastFlight = null;
      _scoreRecordedForCurrentRound = false;
    });
    _persistSession();
  }

  void _handleNewMatch() {
    setState(() {
      _match.clearScores();
      _game.reset(requireOpeningRoll: _useOpeningRollOnReset);
      _selectedSource = null;
      _lastFlight = null;
      _scoreRecordedForCurrentRound = false;
    });
    PrefsService.instance.clearSavedGameSession();
  }

  void _handleClearScores() {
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
    if (_game.phase == GamePhase.openingRoll) {
      final opening = _game.lastOpeningRoll;
      if (opening != null && opening.isTie) {
        return 'مساوی (${toPersianDigits(opening.whiteDie)})! دوباره قرعه بیندازید';
      }
      return 'قرعه تک‌تاس برای شروع بازی';
    }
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GameSidePanel(
                    palette: p,
                    game: _game,
                    match: _match,
                    statusText: _statusHint(),
                    rollSequence: _rollSequence,
                    isMuted: _sound.isMuted,
                    onBack: () => Navigator.of(context).pop(),
                    onToggleMute: _handleToggleMute,
                    onOpenScoreboard: _openScoreboard,
                    onOpeningRoll: _handleOpeningRoll,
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
