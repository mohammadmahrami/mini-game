import 'dart:math';

import 'backgammon_rules.dart';
import 'board_state.dart';
import 'move.dart';
import 'player.dart';
import 'win_type.dart';

enum GamePhase {
  openingRoll,
  waitingForRoll,
  moving,
  gameOver,
}

/// Result of the single-die opening roll (قرعه تاس اول) used to decide
/// which player moves first. Ties must be re-rolled.
class OpeningRollResult {
  const OpeningRollResult({
    required this.whiteDie,
    required this.blackDie,
  });

  factory OpeningRollResult.fromJson(Map<String, dynamic> json) {
    return OpeningRollResult(
      whiteDie: (json['whiteDie'] as num).toInt(),
      blackDie: (json['blackDie'] as num).toInt(),
    );
  }

  final int whiteDie;
  final int blackDie;

  bool get isTie => whiteDie == blackDie;

  Player? get starter {
    if (isTie) return null;
    return whiteDie > blackDie ? Player.white : Player.black;
  }

  Map<String, dynamic> toJson() => {
        'whiteDie': whiteDie,
        'blackDie': blackDie,
      };
}

class _TurnStepSnapshot {
  const _TurnStepSnapshot({
    required this.player,
    required this.board,
    required this.remainingDice,
    required this.move,
  });

  factory _TurnStepSnapshot.fromJson(Map<String, dynamic> json) {
    return _TurnStepSnapshot(
      player: Player.values.byName(json['player'] as String),
      board: BoardState.fromJson(json['board'] as Map<String, dynamic>),
      remainingDice: ((json['remainingDice'] as List<dynamic>?) ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
      move: BackgammonMove.fromJson(json['move'] as Map<String, dynamic>),
    );
  }

  final Player player;
  final BoardState board;
  final List<int> remainingDice;
  final BackgammonMove move;

  Map<String, dynamic> toJson() => {
        'player': player.name,
        'board': board.toJson(),
        'remainingDice': remainingDice,
        'move': move.toJson(),
      };
}

/// Pure Dart controller managing a Backgammon match state machine.
/// Completely decoupled from Flutter UI so online & AI layers can reuse it.
class BackgammonGameController {
  BackgammonGameController({
    BoardState? initialBoard,
    Player startingPlayer = Player.white,
    bool requireOpeningRoll = false,
    Random? random,
  })  : _board = initialBoard ?? BoardState.initial(),
        _currentPlayer = startingPlayer,
        _phase = requireOpeningRoll
            ? GamePhase.openingRoll
            : GamePhase.waitingForRoll,
        _random = random ?? Random();

  factory BackgammonGameController.fromJson(
    Map<String, dynamic> json, {
    Random? random,
  }) {
    final board = BoardState.fromJson(json['board'] as Map<String, dynamic>);
    final currentPlayer = Player.values.byName(
      (json['currentPlayer'] as String?) ?? Player.white.name,
    );
    final phase = GamePhase.values.byName(
      (json['phase'] as String?) ?? GamePhase.waitingForRoll.name,
    );
    final controller = BackgammonGameController(
      initialBoard: board,
      startingPlayer: currentPlayer,
      random: random,
    );
    List<int> parseDiceList(Object? raw, {int maxLen = 4}) {
      if (raw is! List) return const [];
      if (raw.length > maxLen) {
        throw const FormatException('Too many dice in saved state');
      }
      final out = <int>[];
      for (final item in raw) {
        if (item is! num) throw const FormatException('Invalid die');
        final d = item.toInt();
        if (d < 1 || d > 6) throw const FormatException('Die out of 1..6');
        out.add(d);
      }
      return out;
    }

    controller._phase = phase;
    controller._rolledDice = parseDiceList(json['rolledDice'], maxLen: 2);
    controller._remainingDice = parseDiceList(json['remainingDice'], maxLen: 4);
    if (json['lastOpeningRoll'] is Map<String, dynamic>) {
      final op = OpeningRollResult.fromJson(
        json['lastOpeningRoll'] as Map<String, dynamic>,
      );
      if (op.whiteDie >= 1 &&
          op.whiteDie <= 6 &&
          op.blackDie >= 1 &&
          op.blackDie <= 6) {
        controller._lastOpeningRoll = op;
      }
    }
    if (json['pendingHumanOpeningDie'] is num) {
      final hd = (json['pendingHumanOpeningDie'] as num).toInt();
      if (hd >= 1 && hd <= 6) {
        controller._pendingHumanOpeningDie = hd;
      }
    }
    if (json['result'] is Map<String, dynamic>) {
      final resJson = json['result'] as Map<String, dynamic>;
      controller._result = GameResult(
        winner: Player.values.byName(resJson['winner'] as String),
        winType: WinType.values.byName(resJson['winType'] as String),
      );
    }
    if (json['lastBlockedPlayer'] is String) {
      controller._lastBlockedPlayer =
          Player.values.byName(json['lastBlockedPlayer'] as String);
    }
    if (json['turnUndoStack'] is List<dynamic>) {
      for (final item in (json['turnUndoStack'] as List<dynamic>).take(8)) {
        if (item is Map<String, dynamic>) {
          controller._turnUndoStack.add(_TurnStepSnapshot.fromJson(item));
        }
      }
    }
    if (controller._phase == GamePhase.moving &&
        controller._remainingDice.isNotEmpty) {
      controller._cachedLegalMoves = BackgammonRules.legalFirstMoves(
        controller._board,
        controller._currentPlayer,
        controller._remainingDice,
      );
    }
    return controller;
  }

  final Random _random;

  BoardState _board;
  Player _currentPlayer;
  GamePhase _phase;
  List<int> _rolledDice = const [];
  List<int> _remainingDice = const [];
  GameResult? _result;
  Player? _lastBlockedPlayer;
  OpeningRollResult? _lastOpeningRoll;
  int? _pendingHumanOpeningDie;
  List<BackgammonMove> _cachedLegalMoves = const [];
  final List<_TurnStepSnapshot> _turnUndoStack = [];

  BoardState get board => _board;
  Player get currentPlayer => _currentPlayer;
  GamePhase get phase => _phase;
  List<int> get rolledDice => List.unmodifiable(_rolledDice);
  List<int> get remainingDice => List.unmodifiable(_remainingDice);
  GameResult? get result => _result;
  Player? get lastBlockedPlayer => _lastBlockedPlayer;
  OpeningRollResult? get lastOpeningRoll => _lastOpeningRoll;
  int? get pendingHumanOpeningDie => _pendingHumanOpeningDie;

  bool get canUndo => _phase != GamePhase.gameOver && _turnUndoStack.isNotEmpty;

  int get undoCount => _phase != GamePhase.gameOver ? _turnUndoStack.length : 0;

  Player? get undoOwner =>
      _turnUndoStack.isNotEmpty ? _turnUndoStack.last.player : null;

  bool get canConfirmTurn =>
      _phase == GamePhase.waitingForRoll && _turnUndoStack.isNotEmpty;

  bool get isDoubleRoll =>
      _rolledDice.length == 2 && _rolledDice[0] == _rolledDice[1];

  List<BackgammonMove> get legalMoves =>
      _phase == GamePhase.moving ? _cachedLegalMoves : const [];

  Set<int> get movableSources => legalMoves.map((m) => m.from).toSet();

  List<BackgammonMove> legalMovesFrom(int from) =>
      legalMoves.where((m) => m.from == from).toList();

  Map<String, dynamic> toJson() => {
        'board': _board.toJson(),
        'currentPlayer': _currentPlayer.name,
        'phase': _phase.name,
        'rolledDice': _rolledDice,
        'remainingDice': _remainingDice,
        if (_lastOpeningRoll != null)
          'lastOpeningRoll': _lastOpeningRoll!.toJson(),
        if (_pendingHumanOpeningDie != null)
          'pendingHumanOpeningDie': _pendingHumanOpeningDie,
        if (_lastBlockedPlayer != null)
          'lastBlockedPlayer': _lastBlockedPlayer!.name,
        if (_turnUndoStack.isNotEmpty)
          'turnUndoStack': _turnUndoStack.map((s) => s.toJson()).toList(),
        if (_result != null)
          'result': {
            'winner': _result!.winner.name,
            'winType': _result!.winType.name,
          },
      };

  /// Step 1 of a two-step fair opening roll (used vs AI): rolls ONLY the
  /// human player's die first and waits for [resolveAiOpeningDie].
  int rollHumanOpeningDie({int? whiteDie}) {
    final w = whiteDie ?? (_random.nextInt(6) + 1);
    assert(w >= 1 && w <= 6);
    _pendingHumanOpeningDie = w;
    _lastOpeningRoll = null;
    _rolledDice = [w];
    _remainingDice = const [];
    _cachedLegalMoves = const [];
    _lastBlockedPlayer = null;
    _turnUndoStack.clear();
    _phase = GamePhase.openingRoll;
    return w;
  }

  /// Step 2 of a two-step fair opening roll (used vs AI): rolls the AI's die
  /// against [pendingHumanOpeningDie] and determines who starts. If tied,
  /// [pendingHumanOpeningDie] resets to `null` so the human rolls first again.
  OpeningRollResult resolveAiOpeningDie({int? blackDie}) {
    final w = _pendingHumanOpeningDie ?? (_random.nextInt(6) + 1);
    _pendingHumanOpeningDie = null;
    return rollOpeningDice(whiteDie: w, blackDie: blackDie);
  }

  /// Performs the single-die opening roll (قرعه تاس اول) for both players.
  /// - If tied, stays in [GamePhase.openingRoll] so players re-roll.
  /// - Otherwise, the player with the higher die starts immediately using both rolled dice.
  OpeningRollResult rollOpeningDice({int? whiteDie, int? blackDie}) {
    final w = whiteDie ?? (_random.nextInt(6) + 1);
    final b = blackDie ?? (_random.nextInt(6) + 1);
    assert(w >= 1 && w <= 6 && b >= 1 && b <= 6);

    final roll = OpeningRollResult(whiteDie: w, blackDie: b);
    _pendingHumanOpeningDie = null;
    _lastOpeningRoll = roll;
    _rolledDice = [w, b];
    _lastBlockedPlayer = null;
    _turnUndoStack.clear();

    if (roll.isTie) {
      _remainingDice = const [];
      _cachedLegalMoves = const [];
      _phase = GamePhase.openingRoll;
      return roll;
    }

    _currentPlayer = roll.starter!;
    _remainingDice = [w, b];
    _cachedLegalMoves =
        BackgammonRules.legalFirstMoves(_board, _currentPlayer, _remainingDice);
    if (_cachedLegalMoves.isEmpty) {
      _lastBlockedPlayer = _currentPlayer;
      _remainingDice = const [];
      _currentPlayer = _currentPlayer.opponent;
      _phase = GamePhase.waitingForRoll;
    } else {
      _phase = GamePhase.moving;
    }
    return roll;
  }

  void confirmTurn() {
    if (!canConfirmTurn) return;
    _turnUndoStack.clear();
  }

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
      _lastBlockedPlayer = _currentPlayer;
      _remainingDice = const [];
      _currentPlayer = _currentPlayer.opponent;
      _phase = GamePhase.waitingForRoll;
    } else {
      _phase = GamePhase.moving;
    }
  }

  bool playMove(BackgammonMove move) {
    if (_phase != GamePhase.moving) return false;
    if (!_cachedLegalMoves.contains(move)) return false;

    final actingPlayer = _currentPlayer;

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
      _lastBlockedPlayer = actingPlayer;
      _remainingDice = const [];
      _currentPlayer = actingPlayer.opponent;
      _phase = GamePhase.waitingForRoll;
    }

    return true;
  }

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

  void reset({
    BoardState? initialBoard,
    Player startingPlayer = Player.white,
    bool requireOpeningRoll = false,
  }) {
    _board = initialBoard ?? BoardState.initial();
    _currentPlayer = startingPlayer;
    _phase = requireOpeningRoll
        ? GamePhase.openingRoll
        : GamePhase.waitingForRoll;
    _rolledDice = const [];
    _remainingDice = const [];
    _result = null;
    _lastBlockedPlayer = null;
    _lastOpeningRoll = null;
    _pendingHumanOpeningDie = null;
    _cachedLegalMoves = const [];
    _turnUndoStack.clear();
  }
}
