import 'dart:convert';
import 'dart:math';

/// A snake (head -> tail, `to < from`) or ladder (bottom -> top, `to > from`).
class BoardLink {
  const BoardLink(this.from, this.to);

  final int from;
  final int to;

  bool get isLadder => to > from;
  bool get isSnake => to < from;
}

/// Balanced classic 10×10 Persian Snakes & Ladders layout (squares 1..100).
const List<BoardLink> defaultSnakesAndLadders = [
  // Ladders (نردبان‌ها)
  BoardLink(4, 25),
  BoardLink(13, 46),
  BoardLink(33, 49),
  BoardLink(42, 63),
  BoardLink(50, 69),
  BoardLink(62, 81),
  BoardLink(74, 92),
  // Snakes (مارها)
  BoardLink(27, 5),
  BoardLink(40, 3),
  BoardLink(43, 18),
  BoardLink(54, 31),
  BoardLink(66, 45),
  BoardLink(76, 58),
  BoardLink(89, 53),
  BoardLink(99, 41),
];

/// Player state in Snakes & Ladders.
class SnakesPlayer {
  SnakesPlayer({
    required this.id,
    required this.name,
    required this.isAi,
    this.position = 0,
  });

  factory SnakesPlayer.fromJson(Map<String, dynamic> json) {
    return SnakesPlayer(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String?) ?? 'بازیکن',
      isAi: (json['isAi'] as bool?) ?? false,
      position: (json['position'] as num?)?.toInt() ?? 0,
    );
  }

  final int id;
  final String name;
  final bool isAi;
  int position; // 0 = before board start, 1..100 = on board

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isAi': isAi,
        'position': position,
      };
}

/// Outcome of a single dice roll in Snakes & Ladders.
class SnakesRollOutcome {
  const SnakesRollOutcome({
    required this.playerIndex,
    required this.die,
    required this.fromSquare,
    required this.landedSquare,
    required this.finalSquare,
    this.climbedLadder = false,
    this.bittenBySnake = false,
    this.bonusTurn = false,
    this.overshot100 = false,
    this.neededSixToStart = false,
    this.isWin = false,
  });

  final int playerIndex;
  final int die;
  final int fromSquare;
  final int landedSquare;
  final int finalSquare;
  final bool climbedLadder;
  final bool bittenBySnake;
  final bool bonusTurn;
  final bool overshot100;
  final bool neededSixToStart;
  final bool isWin;
}

/// Pure Dart controller for offline 2–4 player Snakes & Ladders.
class SnakesGameController {
  SnakesGameController({
    required List<SnakesPlayer> players,
    this.requireSixToStart = false,
    List<BoardLink> links = defaultSnakesAndLadders,
    Random? random,
  })  : assert(players.length >= 2 && players.length <= 4),
        _players = players,
        _links = {for (final link in links) link.from: link},
        _random = random ?? Random();

  factory SnakesGameController.fromJson(
    Map<String, dynamic> json, {
    Random? random,
  }) {
    final playersRaw = (json['players'] as List<dynamic>?) ?? const [];
    final players = playersRaw
        .whereType<Map<String, dynamic>>()
        .map(SnakesPlayer.fromJson)
        .toList();
    if (players.length < 2) {
      throw const FormatException('Invalid Snakes players list');
    }
    final controller = SnakesGameController(
      players: players,
      requireSixToStart: (json['requireSixToStart'] as bool?) ?? false,
      random: random,
    );
    controller._currentPlayerIndex =
        ((json['currentPlayerIndex'] as num?)?.toInt() ?? 0)
            .clamp(0, players.length - 1);
    controller._lastDie = (json['lastDie'] as num?)?.toInt();
    controller._winnerIndex = (json['winnerIndex'] as num?)?.toInt();
    controller._turnCount = (json['turnCount'] as num?)?.toInt() ?? 0;
    return controller;
  }

  static SnakesGameController? tryDecodeJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final ctrl = SnakesGameController.fromJson(decoded);
      if (ctrl.isGameOver) return null;
      return ctrl;
    } catch (_) {
      return null;
    }
  }

  final List<SnakesPlayer> _players;
  final Map<int, BoardLink> _links;
  final Random _random;

  final bool requireSixToStart;
  int _currentPlayerIndex = 0;
  int? _lastDie;
  int? _winnerIndex;
  int _turnCount = 0;
  SnakesRollOutcome? _lastOutcome;

  List<SnakesPlayer> get players => List.unmodifiable(_players);
  List<BoardLink> get links => List.unmodifiable(_links.values);
  int get currentPlayerIndex => _currentPlayerIndex;
  SnakesPlayer get currentPlayer => _players[_currentPlayerIndex];
  int? get lastDie => _lastDie;
  int? get winnerIndex => _winnerIndex;
  SnakesPlayer? get winner =>
      _winnerIndex != null ? _players[_winnerIndex!] : null;
  bool get isGameOver => _winnerIndex != null;
  int get turnCount => _turnCount;
  SnakesRollOutcome? get lastOutcome => _lastOutcome;

  /// Rolls one die (1..6) for the current player and applies Snakes & Ladders
  /// rules: optional start-with-6, exact-100 finish, ladders, snakes, and
  /// bonus roll on 6.
  SnakesRollOutcome roll({int? forcedDie}) {
    if (isGameOver) {
      final p = currentPlayer;
      return SnakesRollOutcome(
        playerIndex: _currentPlayerIndex,
        die: _lastDie ?? 1,
        fromSquare: p.position,
        landedSquare: p.position,
        finalSquare: p.position,
        isWin: true,
      );
    }

    final die = forcedDie ?? (_random.nextInt(6) + 1);
    assert(die >= 1 && die <= 6);
    _lastDie = die;
    _turnCount++;

    final actingIndex = _currentPlayerIndex;
    final player = _players[actingIndex];
    final from = player.position;

    // Optional rule: must roll a 6 to enter square 1 from off-board (0).
    if (requireSixToStart && from == 0 && die != 6) {
      _advanceTurn();
      final outcome = SnakesRollOutcome(
        playerIndex: actingIndex,
        die: die,
        fromSquare: 0,
        landedSquare: 0,
        finalSquare: 0,
        neededSixToStart: true,
      );
      _lastOutcome = outcome;
      return outcome;
    }

    // If starting from 0 with requireSixToStart, a 6 enters square 1 (or 6 if not required).
    final tentative = (requireSixToStart && from == 0) ? 1 : (from + die);

    // Exact 100 rule: cannot overshoot 100.
    if (tentative > 100) {
      final bonus = die == 6;
      if (!bonus) _advanceTurn();
      final outcome = SnakesRollOutcome(
        playerIndex: actingIndex,
        die: die,
        fromSquare: from,
        landedSquare: from,
        finalSquare: from,
        overshot100: true,
        bonusTurn: bonus,
      );
      _lastOutcome = outcome;
      return outcome;
    }

    var finalSq = tentative;
    var climbedLadder = false;
    var bittenBySnake = false;

    final link = _links[tentative];
    if (link != null) {
      finalSq = link.to;
      climbedLadder = link.isLadder;
      bittenBySnake = link.isSnake;
    }

    player.position = finalSq;

    if (finalSq == 100) {
      _winnerIndex = actingIndex;
      final outcome = SnakesRollOutcome(
        playerIndex: actingIndex,
        die: die,
        fromSquare: from,
        landedSquare: tentative,
        finalSquare: 100,
        climbedLadder: climbedLadder,
        bittenBySnake: bittenBySnake,
        isWin: true,
      );
      _lastOutcome = outcome;
      return outcome;
    }

    final bonus = die == 6;
    if (!bonus) {
      _advanceTurn();
    }

    final outcome = SnakesRollOutcome(
      playerIndex: actingIndex,
      die: die,
      fromSquare: from,
      landedSquare: tentative,
      finalSquare: finalSq,
      climbedLadder: climbedLadder,
      bittenBySnake: bittenBySnake,
      bonusTurn: bonus,
    );
    _lastOutcome = outcome;
    return outcome;
  }

  void _advanceTurn() {
    _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
  }

  void reset() {
    for (final p in _players) {
      p.position = 0;
    }
    _currentPlayerIndex = 0;
    _lastDie = null;
    _winnerIndex = null;
    _turnCount = 0;
    _lastOutcome = null;
  }

  Map<String, dynamic> toJson() => {
        'players': _players.map((p) => p.toJson()).toList(),
        'requireSixToStart': requireSixToStart,
        'currentPlayerIndex': _currentPlayerIndex,
        if (_lastDie != null) 'lastDie': _lastDie,
        if (_winnerIndex != null) 'winnerIndex': _winnerIndex,
        'turnCount': _turnCount,
      };

  String encodeJson() => jsonEncode(toJson());
}
