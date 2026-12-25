import 'dart:math';

import 'backgammon_rules.dart';
import 'board_state.dart';
import 'move.dart';
import 'player.dart';
import 'win_type.dart';

enum GamePhase {
  waitingForRoll,
  moving,
  gameOver,
}

class _TurnStepSnapshot {
  const _TurnStepSnapshot({
    required this.player,
    required this.board,
    required this.remainingDice,
    required this.move,
  });

  final Player player;
  final BoardState board;
  final List<int> remainingDice;
  final BackgammonMove move;
}

/// Pure Dart controller managing a Backgammon match state machine.
/// Completely decoupled from Flutter UI so online & AI layers can reuse it.
class BackgammonGameController {
  BackgammonGameController({
    BoardState? initialBoard,
    Player startingPlayer = Player.white,
    Random? random,
  })  : _board = initialBoard ?? BoardState.initial(),
        _currentPlayer = startingPlayer,
        _random = random ?? Random();

  final Random _random;

  BoardState _board;
  Player _currentPlayer;
  GamePhase _phase = GamePhase.waitingForRoll;
  List<int> _rolledDice = const [];
  List<int> _remainingDice = const [];
  GameResult? _result;
  Player? _lastBlockedPlayer;
  List<BackgammonMove> _cachedLegalMoves = const [];
  final List<_TurnStepSnapshot> _turnUndoStack = [];

  BoardState get board => _board;
  Player get currentPlayer => _currentPlayer;
  GamePhase get phase => _phase;
  List<int> get rolledDice => List.unmodifiable(_rolledDice);
  List<int> get remainingDice => List.unmodifiable(_remainingDice);
  GameResult? get result => _result;
  Player? get lastBlockedPlayer => _lastBlockedPlayer;

  /// True while one or more moves from the current/just-finished turn can be undone
  /// (remains true after the final move until the turn is confirmed or the next player rolls).
  bool get canUndo => _phase != GamePhase.gameOver && _turnUndoStack.isNotEmpty;

  /// Number of moves that can currently be undone one-by-one.
  int get undoCount => _phase != GamePhase.gameOver ? _turnUndoStack.length : 0;

  /// Player whose moves are currently on the undo stack, or `null` if empty.
  Player? get undoOwner =>
      _turnUndoStack.isNotEmpty ? _turnUndoStack.last.player : null;

  /// True when a player has finished moving all playable dice and can either
  /// undo their moves or explicitly confirm/end the turn (or let the next player roll).
  bool get canConfirmTurn =>
      _phase == GamePhase.waitingForRoll && _turnUndoStack.isNotEmpty;

  bool get isDoubleRoll =>
      _rolledDice.length == 2 && _rolledDice[0] == _rolledDice[1];

  List<BackgammonMove> get legalMoves =>
      _phase == GamePhase.moving ? _cachedLegalMoves : const [];

  /// Set of source points (or [barIndex]) that have at least one legal move.
  Set<int> get movableSources => legalMoves.map((m) => m.from).toSet();

  /// Legal moves originating from [from] (point index `0..23` or [barIndex]).
  List<BackgammonMove> legalMovesFrom(int from) =>
      legalMoves.where((m) => m.from == from).toList();

  /// Explicitly commits/finalizes the finished turn so previous moves can no longer be undone.
  void confirmTurn() {
    if (!canConfirmTurn) return;
    _turnUndoStack.clear();
  }

  /// Rolls two dice (or uses [die1]/[die2] for deterministic testing).
  /// Rolling commits any pending finished turn of the previous player.
  /// Doubles grant 4 moves. If no legal move exists, automatically passes turn.
  void rollDice({int? die1, int? die2}) {
    if (_phase != GamePhase.waitingForRoll) return;

    final d1 = die1 ?? (_random.nextInt(6) + 1);
    final d2 = die2 ?? (_random.nextInt(6) + 1);
    assert(d1 >= 1 && d1 <= 6 && d2 >= 1 && d2 <= 6);

    _rolledDice = [d1, d2];
    _remainingDice = d1 == d2 ? [d1, d1, d1, d1] : [d1, d2];
    _lastBlockedPlayer = null;
    _turnUndoStack.clear();

    _cachedLegalMoves =
        BackgammonRules.legalFirstMoves(_board, _currentPlayer, _remainingDice);

    if (_cachedLegalMoves.isEmpty) {
      // No legal moves for current player -> pass turn automatically.
      _lastBlockedPlayer = _currentPlayer;
      _remainingDice = const [];
      _currentPlayer = _currentPlayer.opponent;
      _phase = GamePhase.waitingForRoll;
    } else {
      _phase = GamePhase.moving;
    }
  }

  /// Executes [move] if it is currently legal. Returns true if applied.
  bool playMove(BackgammonMove move) {
    if (_phase != GamePhase.moving) return false;
    if (!_cachedLegalMoves.contains(move)) return false;

    final actingPlayer = _currentPlayer;

    // Save snapshot so the player can undo even after finishing all dice,
    // until either [confirmTurn] is tapped or the opponent rolls.
    _turnUndoStack.add(
      _TurnStepSnapshot(
        player: actingPlayer,
        board: _board,
        remainingDice: List<int>.unmodifiable(_remainingDice),
        move: move,
      ),
    );

    _board = BackgammonRules.applyMove(_board, actingPlayer, move);
    final updatedRemaining = List<int>.from(_remainingDice);
    updatedRemaining.remove(move.dieUsed);
    _remainingDice = updatedRemaining;
    _lastBlockedPlayer = null;

    // Check for win immediately.
    final winResult = BackgammonRules.checkWinner(_board);
    if (winResult != null) {
      _result = winResult;
      _remainingDice = const [];
      _cachedLegalMoves = const [];
      _turnUndoStack.clear();
      _phase = GamePhase.gameOver;
      return true;
    }

    if (_remainingDice.isEmpty) {
      _currentPlayer = actingPlayer.opponent;
      _cachedLegalMoves = const [];
      _phase = GamePhase.waitingForRoll;
      return true;
    }

    _cachedLegalMoves =
        BackgammonRules.legalFirstMoves(_board, actingPlayer, _remainingDice);

    if (_cachedLegalMoves.isEmpty) {
      // Remaining dice cannot be played -> pass turn (still undoable before next roll).
      _lastBlockedPlayer = actingPlayer;
      _remainingDice = const [];
      _currentPlayer = actingPlayer.opponent;
      _phase = GamePhase.waitingForRoll;
    }

    return true;
  }

  /// Undoes the most recent move — works both mid-turn AND after the final move
  /// of the turn (before [confirmTurn] or the next player's [rollDice]).
  /// Restores the acting player, board (including hit & borne-off checkers), and die.
  BackgammonMove? undoLastMove() {
    if (!canUndo) return null;

    final snapshot = _turnUndoStack.removeLast();
    _currentPlayer = snapshot.player;
    _board = snapshot.board;
    _remainingDice = List<int>.from(snapshot.remainingDice);
    _phase = GamePhase.moving;
    _lastBlockedPlayer = null;
    _cachedLegalMoves =
        BackgammonRules.legalFirstMoves(_board, _currentPlayer, _remainingDice);
    return snapshot.move;
  }

  /// Resets the match to the standard starting position.
  void reset({
    BoardState? initialBoard,
    Player startingPlayer = Player.white,
  }) {
    _board = initialBoard ?? BoardState.initial();
    _currentPlayer = startingPlayer;
    _phase = GamePhase.waitingForRoll;
    _rolledDice = const [];
    _remainingDice = const [];
    _result = null;
    _lastBlockedPlayer = null;
    _cachedLegalMoves = const [];
    _turnUndoStack.clear();
  }
}
