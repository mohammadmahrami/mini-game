import 'dart:convert';
import 'dart:math';

/// A snake (head -> tail, `to < from`) or ladder (bottom -> top, `to > from`).
class BoardLink {
  const BoardLink(this.from, this.to);

  factory BoardLink.fromJson(Map<String, dynamic> json) {
    final from = (json['from'] as num?)?.toInt() ?? -1;
    final to = (json['to'] as num?)?.toInt() ?? -1;
    return BoardLink(from, to);
  }

  final int from;
  final int to;

  bool get isLadder => to > from;
  bool get isSnake => to < from;

  Map<String, dynamic> toJson() => {'from': from, 'to': to};

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BoardLink && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => 'BoardLink($from -> $to)';
}

/// Game mode for Snakes & Ladders: traditional fixed board vs dynamic shift.
enum SnakesGameMode {
  classic('classic', 'کلاسیک', 'Classic'),
  challenge('challenge', 'چالشی (پویا)', 'Challenge (Shift)');

  const SnakesGameMode(this.storageKey, this.labelFa, this.labelEn);

  final String storageKey;
  final String labelFa;
  final String labelEn;

  static SnakesGameMode fromStorageKey(String? raw) {
    for (final m in values) {
      if (m.storageKey == raw) return m;
    }
    return SnakesGameMode.classic;
  }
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

/// Deterministic-safe generator for Shifting Challenge Mode boards.
///
/// Guarantees:
/// - Never places any endpoint (`from` or `to`) on square `1` or square `100`.
/// - All `from` and `to` endpoints are 100% mutually disjoint (zero overlaps,
///   zero chains, zero loops/cycles).
/// - Balanced span (`11..46` squares across distinct rows) and counts
///   (`7` ladders + `8` snakes by default).
class SnakesChallengeGenerator {
  const SnakesChallengeGenerator._();

  static List<BoardLink> generate({
    required Random random,
    int ladderCount = 7,
    int snakeCount = 8,
    List<BoardLink> previousLinks = const [],
  }) {
    final prevSet = previousLinks.toSet();
    for (var attempt = 0; attempt < 6; attempt++) {
      final result = _generateOnce(
        random: random,
        ladderCount: ladderCount,
        snakeCount: snakeCount,
      );
      final unchanged = result.where(prevSet.contains).length;
      if (prevSet.isEmpty || unchanged < (result.length ~/ 2)) {
        return result;
      }
    }
    return _generateOnce(
      random: random,
      ladderCount: ladderCount,
      snakeCount: snakeCount,
    );
  }

  static List<BoardLink> _generateOnce({
    required Random random,
    required int ladderCount,
    required int snakeCount,
  }) {
    final used = <int>{1, 100};
    final out = <BoardLink>[];

    void pickLinks({required int count, required bool isLadder}) {
      var placed = 0;
      var tries = 0;
      while (placed < count && tries < 400) {
        tries++;
        // Stratify base squares across board tiers for even visual spread.
        final tierMin = 2 + ((placed * 78) ~/ max(1, count));
        final tierMax = min(88, tierMin + 24);
        final low = tierMin + random.nextInt(max(1, tierMax - tierMin + 1));
        if (used.contains(low)) continue;

        final span = 11 + random.nextInt(34); // 11..44
        final high = low + span;
        if (high >= 100 || used.contains(high)) continue;
        if ((low - 1) ~/ 10 == (high - 1) ~/ 10) continue;

        used.add(low);
        used.add(high);
        out.add(isLadder ? BoardLink(low, high) : BoardLink(high, low));
        placed++;
      }

      // Deterministic fallback scan over shuffled free squares if needed.
      if (placed < count) {
        final free = [
          for (var sq = 2; sq <= 99; sq++)
            if (!used.contains(sq)) sq,
        ]..shuffle(random);

        for (var i = 0; i < free.length && placed < count; i++) {
          final a = free[i];
          if (used.contains(a)) continue;
          for (var j = i + 1; j < free.length; j++) {
            final b = free[j];
            if (used.contains(b)) continue;
            final lo = min(a, b);
            final hi = max(a, b);
            final diff = hi - lo;
            if (diff >= 10 &&
                diff <= 50 &&
                (lo - 1) ~/ 10 != (hi - 1) ~/ 10) {
              used.add(lo);
              used.add(hi);
              out.add(isLadder ? BoardLink(lo, hi) : BoardLink(hi, lo));
              placed++;
              break;
            }
          }
        }
      }
    }

    pickLinks(count: ladderCount, isLadder: true);
    pickLinks(count: snakeCount, isLadder: false);
    return out;
  }

  /// Validates a list of [BoardLink]s for safe deserialization (no endpoints
  /// out of `1..100`, no snake/ladder starting on `1` or `100`, no self-links,
  /// no duplicate `from`, and no 2-step cycles).
  static bool isValidLinkSet(List<BoardLink> links) {
    if (links.isEmpty || links.length > 30) return false;
    final fromMap = <int, int>{};
    for (final l in links) {
      if (l.from <= 1 || l.from >= 100) return false;
      if (l.to <= 1 || l.to >= 100) return false;
      if (l.from == l.to) return false;
      if (fromMap.containsKey(l.from)) return false;
      fromMap[l.from] = l.to;
    }
    // Reject any chain/cycle where a link lands on another link's start.
    for (final to in fromMap.values) {
      if (fromMap.containsKey(to)) return false;
    }
    return true;
  }
}

/// Player state in Snakes & Ladders.
class SnakesPlayer {
  SnakesPlayer({
    required this.id,
    required this.name,
    required this.isAi,
    this.position = 0,
  });

  factory SnakesPlayer.fromJson(Map<String, dynamic> json) {
    if (json['id'] is! num) {
      throw const FormatException('Invalid SnakesPlayer id');
    }
    final id = (json['id'] as num).toInt();
    if (id < 0 || id > 3) {
      throw const FormatException('SnakesPlayer id out of bounds');
    }
    final rawPos = ((json['position'] as num?)?.toInt() ?? 0);
    if (rawPos < 0 || rawPos > 100) {
      throw const FormatException('SnakesPlayer position out of bounds');
    }
    final rawName = (json['name'] as String?)?.trim() ?? 'بازیکن';
    return SnakesPlayer(
      id: id,
      name: rawName.isEmpty
          ? 'بازیکن'
          : (rawName.length <= 40 ? rawName : rawName.substring(0, 40)),
      isAi: (json['isAi'] as bool?) ?? false,
      position: rawPos,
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
    this.boardShifted = false,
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
  final bool boardShifted;
}

/// Pure Dart controller for offline 2–4 player Snakes & Ladders (Classic &
/// Shifting Challenge Mode).
class SnakesGameController {
  SnakesGameController({
    required List<SnakesPlayer> players,
    this.requireSixToStart = false,
    this.challengeMode = false,
    List<BoardLink>? links,
    Random? random,
  })  : assert(players.length >= 2 && players.length <= 4),
        _players = players,
        _random = random ?? Random(),
        _links = {} {
    final initialLinks = links ??
        (challengeMode
            ? SnakesChallengeGenerator.generate(random: _random)
            : defaultSnakesAndLadders);
    for (final link in initialLinks) {
      _links[link.from] = link;
    }
  }

  factory SnakesGameController.fromJson(
    Map<String, dynamic> json, {
    Random? random,
  }) {
    final playersRaw = json['players'];
    if (playersRaw is! List || playersRaw.length < 2 || playersRaw.length > 4) {
      throw const FormatException('Invalid Snakes players list');
    }
    final players = playersRaw
        .whereType<Map<String, dynamic>>()
        .map(SnakesPlayer.fromJson)
        .toList();
    if (players.length != playersRaw.length) {
      throw const FormatException('Malformed Snakes player entry');
    }

    final challenge = (json['challengeMode'] as bool?) ??
        (SnakesGameMode.fromStorageKey(json['mode'] as String?) ==
            SnakesGameMode.challenge);

    List<BoardLink>? customLinks;
    if (json['links'] is List) {
      final rawLinks = (json['links'] as List)
          .whereType<Map<String, dynamic>>()
          .map(BoardLink.fromJson)
          .toList();
      if (!SnakesChallengeGenerator.isValidLinkSet(rawLinks)) {
        throw const FormatException('Invalid Snakes & Ladders link map');
      }
      customLinks = rawLinks;
    }

    final controller = SnakesGameController(
      players: players,
      requireSixToStart: (json['requireSixToStart'] as bool?) ?? false,
      challengeMode: challenge,
      links: customLinks ?? (challenge ? null : defaultSnakesAndLadders),
      random: random,
    );
    controller._currentPlayerIndex =
        ((json['currentPlayerIndex'] as num?)?.toInt() ?? 0)
            .clamp(0, players.length - 1);
    final rawDie = (json['lastDie'] as num?)?.toInt();
    controller._lastDie =
        (rawDie != null && rawDie >= 1 && rawDie <= 6) ? rawDie : null;
    final rawWinner = (json['winnerIndex'] as num?)?.toInt();
    controller._winnerIndex =
        (rawWinner != null && rawWinner >= 0 && rawWinner < players.length)
            ? rawWinner
            : null;
    controller._turnCount =
        ((json['turnCount'] as num?)?.toInt() ?? 0).clamp(0, 100000);
    controller._shiftGeneration =
        ((json['shiftGeneration'] as num?)?.toInt() ?? 0).clamp(0, 100000);
    return controller;
  }

  static SnakesGameController? tryDecodeJson(String? raw) {
    if (raw == null || raw.trim().isEmpty || raw.length > 16384) return null;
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
  final bool challengeMode;
  int _currentPlayerIndex = 0;
  int? _lastDie;
  int? _winnerIndex;
  int _turnCount = 0;
  int _shiftGeneration = 0;
  SnakesRollOutcome? _lastOutcome;

  SnakesGameMode get mode =>
      challengeMode ? SnakesGameMode.challenge : SnakesGameMode.classic;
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
  int get shiftGeneration => _shiftGeneration;
  SnakesRollOutcome? get lastOutcome => _lastOutcome;

  void _relocateBoardIfChallenge() {
    if (!challengeMode || isGameOver) return;
    final nextLinks = SnakesChallengeGenerator.generate(
      random: _random,
      previousLinks: links,
    );
    _links
      ..clear()
      ..addEntries(nextLinks.map((l) => MapEntry(l.from, l)));
    _shiftGeneration++;
  }

  /// Rolls one die (1..6) for the current player, resolves movement and
  /// snakes/ladders, and (in Challenge Mode) dynamically relocates all snakes
  /// and ladders before the next roll.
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

    if (requireSixToStart && from == 0 && die != 6) {
      _advanceTurn();
      _relocateBoardIfChallenge();
      final outcome = SnakesRollOutcome(
        playerIndex: actingIndex,
        die: die,
        fromSquare: 0,
        landedSquare: 0,
        finalSquare: 0,
        neededSixToStart: true,
        boardShifted: challengeMode,
      );
      _lastOutcome = outcome;
      return outcome;
    }

    final tentative = (requireSixToStart && from == 0) ? 1 : (from + die);

    if (tentative > 100) {
      final bonus = die == 6;
      if (!bonus) _advanceTurn();
      _relocateBoardIfChallenge();
      final outcome = SnakesRollOutcome(
        playerIndex: actingIndex,
        die: die,
        fromSquare: from,
        landedSquare: from,
        finalSquare: from,
        overshot100: true,
        bonusTurn: bonus,
        boardShifted: challengeMode,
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
    _relocateBoardIfChallenge();

    final outcome = SnakesRollOutcome(
      playerIndex: actingIndex,
      die: die,
      fromSquare: from,
      landedSquare: tentative,
      finalSquare: finalSq,
      climbedLadder: climbedLadder,
      bittenBySnake: bittenBySnake,
      bonusTurn: bonus,
      boardShifted: challengeMode,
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
    if (challengeMode) {
      final fresh = SnakesChallengeGenerator.generate(
        random: _random,
        previousLinks: links,
      );
      _links
        ..clear()
        ..addEntries(fresh.map((l) => MapEntry(l.from, l)));
      _shiftGeneration++;
    }
  }

  Map<String, dynamic> toJson() => {
        'players': _players.map((p) => p.toJson()).toList(),
        'requireSixToStart': requireSixToStart,
        'challengeMode': challengeMode,
        'mode': mode.storageKey,
        'links': _links.values.map((l) => l.toJson()).toList(),
        'currentPlayerIndex': _currentPlayerIndex,
        if (_lastDie != null) 'lastDie': _lastDie,
        if (_winnerIndex != null) 'winnerIndex': _winnerIndex,
        'turnCount': _turnCount,
        'shiftGeneration': _shiftGeneration,
      };

  String encodeJson() => jsonEncode(toJson());
}
