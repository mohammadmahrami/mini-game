import 'dart:async';

import 'package:flutter/foundation.dart' show compute;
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

/// Landscape offline Persian Backgammon screen ("تخت جمشید"):
/// - Supports both 2-player local (with optional Tabletop Mode 180° flip) and
///   single-player vs built-in heuristic AI (Easy / Medium)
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
  });

  final BackgammonGameController? controller;
  final MatchController? matchController;

  /// When [controller] is null, determines whether a fresh match starts with
  /// the opening single-die roll (قرعه تک‌تاس).
  final bool requireOpeningRoll;

  /// When true, [Player.black] is played automatically by [BackgammonAi].
  final bool vsAi;
  final AiDifficulty aiDifficulty;

  /// Rotates Black's score card, bear-off pocket, and on-board roll pill 180°
  /// for two players sitting across from each other.
  final bool tabletopMode;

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
  Timer? _aiTimer;
  List<BackgammonMove> _pendingAiMoves = const [];
  int _aiSessionToken = 0;

  bool get _isAiActive =>
      widget.vsAi &&
      _game.phase != GamePhase.gameOver &&
      (_game.phase == GamePhase.openingRoll ||
          (_game.currentPlayer == Player.black && !_game.canConfirmTurn));

  @override
  void initState() {
    super.initState();
    _game = widget.controller ??
        BackgammonGameController(requireOpeningRoll: widget.requireOpeningRoll);
    _match = widget.matchController ?? MatchController();
    _scoreRecordedForCurrentRound = _game.phase == GamePhase.gameOver;
    _syncAutoSelection();
    _maybeScheduleAiTurn();
  }

  @override
  void dispose() {
    _cancelAiTimer();
    super.dispose();
  }

  void _cancelAiTimer() {
    _aiSessionToken++;
    _aiTimer?.cancel();
    _aiTimer = null;
    _pendingAiMoves = const [];
  }

  bool get _useOpeningRollOnReset =>
      widget.controller == null ? widget.requireOpeningRoll : false;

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

  void _maybeScheduleAiTurn() {
    if (!widget.vsAi || !mounted || _game.phase == GamePhase.gameOver) return;
    if (_aiTimer != null && _aiTimer!.isActive) return;

    final token = _aiSessionToken;

    // 1. Auto-roll opening dice in single-player vs AI mode.
    if (_game.phase == GamePhase.openingRoll) {
      final delayMs = _game.lastOpeningRoll?.isTie == true ? 650 : 520;
      _aiTimer = Timer(Duration(milliseconds: delayMs), () {
        if (!mounted || token != _aiSessionToken) return;
        if (_game.phase != GamePhase.openingRoll) return;
        _sound.play(GameSound.dice);
        setState(() {
          _game.rollOpeningDice();
          _rollSequence++;
          _selectedSource = null;
          _syncAutoSelection();
        });
        _persistSession();
        _maybeScheduleAiTurn();
      });
      return;
    }

    if (_game.currentPlayer != Player.black) return;

    // 2. When it becomes AI's turn to roll (including right after the human's
    //    last move), wait a brief natural pause (600ms) and let AI roll itself.
    //    If the human taps Undo during this window, _cancelAiTimer() aborts it.
    if (_game.phase == GamePhase.waitingForRoll) {
      _aiTimer = Timer(const Duration(milliseconds: 600), () {
        if (!mounted || token != _aiSessionToken) return;
        if (_game.phase != GamePhase.waitingForRoll ||
            _game.currentPlayer != Player.black) {
          return;
        }
        _sound.play(GameSound.dice);
        setState(() {
          if (_game.canConfirmTurn) {
            _game.confirmTurn();
          }
          _game.rollDice();
          _rollSequence++;
          _selectedSource = null;
        });
        _persistSession();
        if (_game.phase == GamePhase.moving &&
            _game.currentPlayer == Player.black) {
          _planAndExecuteAiMoves(token);
        }
      });
    } else if (_game.phase == GamePhase.moving) {
      _planAndExecuteAiMoves(token);
    }
  }

  Future<void> _planAndExecuteAiMoves(int token) async {
    List<BackgammonMove> chosenMoves;
    if (widget.aiDifficulty == AiDifficulty.hard) {
      // Run 2-ply Expectiminimax on a background Isolate for zero UI frame drops.
      final rawMoves = await compute(computeAiTurnInIsolate, <String, dynamic>{
        'board': _game.board.toJson(),
        'player': Player.black.name,
        'remainingDice': _game.remainingDice,
        'difficulty': widget.aiDifficulty.storageKey,
      });
      if (!mounted || token != _aiSessionToken) return;
      chosenMoves = rawMoves.map(BackgammonMove.fromJson).toList();
    } else {
      chosenMoves = List<BackgammonMove>.from(
        BackgammonAi.chooseTurn(
          _game.board,
          Player.black,
          _game.remainingDice,
          difficulty: widget.aiDifficulty,
        ),
      );
    }

    if (!mounted || token != _aiSessionToken) return;
    _pendingAiMoves = chosenMoves;
    _scheduleNextAiMove(token);
  }

  void _scheduleNextAiMove(int token) {
    if (!mounted || token != _aiSessionToken) return;
    if (_game.currentPlayer != Player.black || _pendingAiMoves.isEmpty) {
      if (_game.canConfirmTurn && _game.undoOwner == Player.black) {
        setState(() {
          _game.confirmTurn();
          _syncAutoSelection();
        });
        _persistSession();
      }
      return;
    }

    _aiTimer = Timer(const Duration(milliseconds: 340), () {
      if (!mounted ||
          token != _aiSessionToken ||
          _game.phase != GamePhase.moving) {
        return;
      }
      final nextMove = _pendingAiMoves.removeAt(0);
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
          } else if (_game.canConfirmTurn &&
              _game.undoOwner == Player.black) {
            // Lock AI's turn automatically so White can roll immediately.
            _game.confirmTurn();
          }
        }
        _selectedSource = null;
        _syncAutoSelection();
      });
      _persistSession();

      if (_game.phase == GamePhase.moving &&
          _game.currentPlayer == Player.black &&
          _pendingAiMoves.isNotEmpty) {
        _scheduleNextAiMove(token);
      }
    });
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
    if (_game.phase != GamePhase.openingRoll) return;
    _sound.play(GameSound.dice);
    setState(() {
      _game.rollOpeningDice();
      _rollSequence++;
      _selectedSource = null;
      _syncAutoSelection();
    });
    _persistSession();
    _maybeScheduleAiTurn();
  }

  void _handleRollDice() {
    if (_game.phase != GamePhase.waitingForRoll || _isAiActive) return;
    _sound.play(GameSound.dice);
    setState(() {
      _game.rollDice();
      _rollSequence++;
      _selectedSource = null;
      _syncAutoSelection();
    });
    _persistSession();
    _maybeScheduleAiTurn();
  }

  void _handleTapPoint(int pointIndex) {
    if (_game.phase != GamePhase.moving || _isAiActive) return;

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
    if (_game.phase != GamePhase.moving || _isAiActive) return;
    if (!_game.movableSources.contains(barIndex)) return;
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
        }
      }
      _selectedSource = null;
      _syncAutoSelection();
    });
    _persistSession();
    _maybeScheduleAiTurn();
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
    if (!_game.canUndo || _isAiActive) return;
    _cancelAiTimer();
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
    _cancelAiTimer();
    setState(() {
      _game.confirmTurn();
      _selectedSource = null;
    });
    _persistSession();
    _maybeScheduleAiTurn();
  }

  void _handleToggleMute() {
    setState(() {
      _sound.toggleMute();
    });
  }

  void _handleNextRound() {
    _cancelAiTimer();
    setState(() {
      _game.reset(requireOpeningRoll: _useOpeningRollOnReset);
      _selectedSource = null;
      _lastFlight = null;
      _scoreRecordedForCurrentRound = false;
    });
    _persistSession();
    _maybeScheduleAiTurn();
  }

  void _handleNewMatch() {
    _cancelAiTimer();
    setState(() {
      _match.clearScores();
      _game.reset(requireOpeningRoll: _useOpeningRollOnReset);
      _selectedSource = null;
      _lastFlight = null;
      _scoreRecordedForCurrentRound = false;
    });
    PrefsService.instance.clearSavedGameSession();
    _maybeScheduleAiTurn();
  }

  void _handleClearScores() {
    _cancelAiTimer();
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
    if (_isAiActive) {
      return 'نوبت هوش مصنوعی...';
    }
    if (_game.lastBlockedPlayer != null) {
      return '${_match.nameOf(_game.lastBlockedPlayer!)} حرکت نداشت — نوبت ${_match.nameOf(_game.currentPlayer)}';
    }
    if (_game.canConfirmTurn) {
      if (widget.vsAi) {
        return 'برای نوبت هوش مصنوعی «پایان نوبت» بزنید یا برگشت بزنید';
      }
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
                    statusText: _statusHint(),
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
