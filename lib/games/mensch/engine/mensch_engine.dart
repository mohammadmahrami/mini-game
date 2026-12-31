import 'dart:convert';
import 'dart:math';

/// Classic 40-square Mensch outer track length + 4-square home column per color.
const int menschTrackLength = 40;
const int menschHomeSlots = 4;
const int menschMaxProgress = menschTrackLength + menschHomeSlots - 1; // 43
const Set<int> menschSafeSquares = {0, 10, 20, 30};

/// Player state in Mensch / Ludo.
class MenschPlayer {
  MenschPlayer({
    required this.id,
    required this.colorIndex,
    required this.name,
    required this.isAi,
    List<int>? pawns,
  }) : pawns = pawns != null ? List<int>.from(pawns) : [-1, -1, -1, -1];

  factory MenschPlayer.fromJson(Map<String, dynamic> json) {
    final pawnsRaw = json['pawns'];
    if (pawnsRaw is! List || pawnsRaw.length != menschHomeSlots) {
      throw const FormatException('Mensch player must have 4 pawns');
    }
    final pawns = <int>[];
    for (final e in pawnsRaw) {
      if (e is! num) throw const FormatException('Invalid pawn progress');
      final p = e.toInt();
      if (p < -1 || p > menschMaxProgress) {
        throw const FormatException('Pawn progress out of bounds');
      }
      pawns.add(p);
    }
    final rawName = (json['name'] as String?)?.trim() ?? 'بازیکن';
    return MenschPlayer(
      id: ((json['id'] as num?)?.toInt() ?? 0).clamp(0, 3),
      colorIndex: ((json['colorIndex'] as num?)?.toInt() ?? 0).clamp(0, 3),
      name: rawName.length <= 40 ? rawName : rawName.substring(0, 40),
      isAi: (json['isAi'] as bool?) ?? false,
      pawns: pawns,
    );
  }

  final int id;

  /// Board corner color index `0..3` (0=Red, 1=Green, 2=Yellow, 3=Blue).
  final int colorIndex;
  final String name;
  final bool isAi;

  /// Progress of each of the 4 pawns:
  /// - `-1`: in yard (خانه شروع)
  /// - `0..39`: on outer track (global index = `(startOffset + progress) % 40`)
  /// - `40..43`: in home finish column (خانه‌های پایان)
  final List<int> pawns;

  int get startOffset => (colorIndex % 4) * 10;

  int globalTrackIndexOf(int progress) {
    assert(progress >= 0 && progress < menschTrackLength);
    return (startOffset + progress) % menschTrackLength;
  }

  int get finishedCount => pawns.where((p) => p >= menschTrackLength).length;
  bool get hasWon => finishedCount == menschHomeSlots;

  Map<String, dynamic> toJson() => {
        'id': id,
        'colorIndex': colorIndex,
        'name': name,
        'isAi': isAi,
        'pawns': pawns,
      };
}

enum MenschPhase {
  waitingForRoll,
  selectingPawn,
  gameOver,
}

/// Outcome of moving a pawn in Mensch.
class MenschMoveOutcome {
  const MenschMoveOutcome({
    required this.playerIndex,
    required this.pawnIndex,
    required this.die,
    required this.enteredFromYard,
    required this.capturedOpponent,
    required this.enteredHome,
    required this.bonusTurn,
    required this.isWin,
  });

  final int playerIndex;
  final int pawnIndex;
  final int die;
  final bool enteredFromYard;
  final bool capturedOpponent;
  final bool enteredHome;
  final bool bonusTurn;
  final bool isWin;
}

/// Pure Dart controller for 2–4 player offline Mensch / Ludo.
class MenschGameController {
  MenschGameController({
    required List<MenschPlayer> players,
    this.safeSquaresEnabled = true,
    Random? random,
  })  : assert(players.length >= 2 && players.length <= 4),
        _players = players,
        _random = random ?? Random();

  factory MenschGameController.fromJson(
    Map<String, dynamic> json, {
    Random? random,
  }) {
    final rawPlayers = (json['players'] as List<dynamic>?) ?? const [];
    final players = rawPlayers
        .whereType<Map<String, dynamic>>()
        .map(MenschPlayer.fromJson)
        .toList();
    if (players.length < 2 || players.length > 4) {
      throw const FormatException('Invalid Mensch players list');
    }
    final ctrl = MenschGameController(
      players: players,
      safeSquaresEnabled: (json['safeSquaresEnabled'] as bool?) ?? true,
      random: random,
    );
    ctrl._currentPlayerIndex =
        ((json['currentPlayerIndex'] as num?)?.toInt() ?? 0)
            .clamp(0, players.length - 1);
    ctrl._phase = MenschPhase.values.byName(
      (json['phase'] as String?) ?? MenschPhase.waitingForRoll.name,
    );
    final rawDie = (json['lastDie'] as num?)?.toInt();
    ctrl._lastDie = (rawDie != null && rawDie >= 1 && rawDie <= 6)
        ? rawDie
        : null;
    final rawWinner = (json['winnerIndex'] as num?)?.toInt();
    ctrl._winnerIndex =
        (rawWinner != null && rawWinner >= 0 && rawWinner < players.length)
            ? rawWinner
            : null;
    if (ctrl._phase == MenschPhase.selectingPawn && ctrl._lastDie != null) {
      ctrl._legalPawnIndices = ctrl._computeLegalPawns(
        ctrl._currentPlayerIndex,
        ctrl._lastDie!,
      );
      if (ctrl._legalPawnIndices.isEmpty) {
        ctrl._phase = MenschPhase.waitingForRoll;
      }
    }
    return ctrl;
  }

  static MenschGameController? tryDecodeJson(String? raw) {
    if (raw == null || raw.trim().isEmpty || raw.length > 16384) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final ctrl = MenschGameController.fromJson(decoded);
      if (ctrl.isGameOver) return null;
      return ctrl;
    } catch (_) {
      return null;
    }
  }

  final List<MenschPlayer> _players;
  final Random _random;
  final bool safeSquaresEnabled;

  int _currentPlayerIndex = 0;
  MenschPhase _phase = MenschPhase.waitingForRoll;
  int? _lastDie;
  int? _winnerIndex;
  bool _lastTurnAutoSkipped = false;
  List<int> _legalPawnIndices = const [];

  List<MenschPlayer> get players => List.unmodifiable(_players);
  int get currentPlayerIndex => _currentPlayerIndex;
  MenschPlayer get currentPlayer => _players[_currentPlayerIndex];
  MenschPhase get phase => _phase;
  int? get lastDie => _lastDie;
  int? get winnerIndex => _winnerIndex;
  MenschPlayer? get winner =>
      _winnerIndex != null ? _players[_winnerIndex!] : null;
  bool get isGameOver => _phase == MenschPhase.gameOver;
  bool get lastTurnAutoSkipped => _lastTurnAutoSkipped;
  List<int> get legalPawnIndices => List.unmodifiable(_legalPawnIndices);

  /// Computes which pawn indices (`0..3`) of [playerIndex] can legally move
  /// using [die].
  List<int> legalPawnsFor(int playerIndex, int die) =>
      _computeLegalPawns(playerIndex, die);

  List<int> _computeLegalPawns(int playerIndex, int die) {
    final player = _players[playerIndex];
    final legal = <int>[];
    for (var i = 0; i < player.pawns.length; i++) {
      final prog = player.pawns[i];
      if (prog == -1) {
        // Need a 6 to leave yard, and start square (progress 0) must not hold own pawn.
        if (die == 6 && !player.pawns.contains(0)) {
          legal.add(i);
        }
      } else {
        final target = prog + die;
        if (target > menschMaxProgress) continue;
        // Cannot land on own pawn (track or home column).
        if (player.pawns.contains(target)) continue;
        legal.add(i);
      }
    }
    return legal;
  }

  /// Rolls one die (1..6). If no legal moves exist, automatically skips the
  /// turn to the next player and sets [lastTurnAutoSkipped] to `true`.
  int rollDice({int? forcedDie}) {
    if (_phase != MenschPhase.waitingForRoll) return _lastDie ?? 1;
    final die = forcedDie ?? (_random.nextInt(6) + 1);
    assert(die >= 1 && die <= 6);
    _lastDie = die;
    _lastTurnAutoSkipped = false;

    final legal = _computeLegalPawns(_currentPlayerIndex, die);
    if (legal.isEmpty) {
      _legalPawnIndices = const [];
      _lastTurnAutoSkipped = true;
      _advanceTurn();
      _phase = MenschPhase.waitingForRoll;
    } else {
      _legalPawnIndices = legal;
      _phase = MenschPhase.selectingPawn;
    }
    return die;
  }

  /// Moves [pawnIndex] for the current player using the rolled [_lastDie].
  MenschMoveOutcome? movePawn(int pawnIndex) {
    if (_phase != MenschPhase.selectingPawn || _lastDie == null) return null;
    if (!_legalPawnIndices.contains(pawnIndex)) return null;

    final die = _lastDie!;
    final actingIndex = _currentPlayerIndex;
    final player = _players[actingIndex];
    final oldProgress = player.pawns[pawnIndex];
    final enteredFromYard = oldProgress == -1;
    final newProgress = enteredFromYard ? 0 : (oldProgress + die);
    final enteredHome =
        oldProgress < menschTrackLength && newProgress >= menschTrackLength;

    player.pawns[pawnIndex] = newProgress;

    var capturedOpponent = false;
    if (newProgress < menschTrackLength) {
      final globalPos = player.globalTrackIndexOf(newProgress);
      final isProtectedSafe =
          safeSquaresEnabled && menschSafeSquares.contains(globalPos);
      if (!isProtectedSafe) {
        for (var oi = 0; oi < _players.length; oi++) {
          if (oi == actingIndex) continue;
          final opp = _players[oi];
          for (var pi = 0; pi < opp.pawns.length; pi++) {
            final oppProg = opp.pawns[pi];
            if (oppProg >= 0 && oppProg < menschTrackLength) {
              if (opp.globalTrackIndexOf(oppProg) == globalPos) {
                opp.pawns[pi] = -1;
                capturedOpponent = true;
              }
            }
          }
        }
      }
    }

    _legalPawnIndices = const [];

    if (player.hasWon) {
      _winnerIndex = actingIndex;
      _phase = MenschPhase.gameOver;
      return MenschMoveOutcome(
        playerIndex: actingIndex,
        pawnIndex: pawnIndex,
        die: die,
        enteredFromYard: enteredFromYard,
        capturedOpponent: capturedOpponent,
        enteredHome: enteredHome,
        bonusTurn: false,
        isWin: true,
      );
    }

    final bonusTurn = die == 6;
    if (!bonusTurn) {
      _advanceTurn();
    }
    _phase = MenschPhase.waitingForRoll;

    return MenschMoveOutcome(
      playerIndex: actingIndex,
      pawnIndex: pawnIndex,
      die: die,
      enteredFromYard: enteredFromYard,
      capturedOpponent: capturedOpponent,
      enteredHome: enteredHome,
      bonusTurn: bonusTurn,
      isWin: false,
    );
  }

  void _advanceTurn() {
    _currentPlayerIndex = (_currentPlayerIndex + 1) % _players.length;
  }

  void reset() {
    for (final p in _players) {
      for (var i = 0; i < p.pawns.length; i++) {
        p.pawns[i] = -1;
      }
    }
    _currentPlayerIndex = 0;
    _phase = MenschPhase.waitingForRoll;
    _lastDie = null;
    _winnerIndex = null;
    _lastTurnAutoSkipped = false;
    _legalPawnIndices = const [];
  }

  Map<String, dynamic> toJson() => {
        'players': _players.map((p) => p.toJson()).toList(),
        'safeSquaresEnabled': safeSquaresEnabled,
        'currentPlayerIndex': _currentPlayerIndex,
        'phase': _phase.name,
        if (_lastDie != null) 'lastDie': _lastDie,
        if (_winnerIndex != null) 'winnerIndex': _winnerIndex,
      };

  String encodeJson() => jsonEncode(toJson());
}

/// Lightweight heuristic AI for Mensch that prioritizes captures, leaving the
/// yard on 6, entering home slots, and avoiding opponent capture zones.
class MenschAi {
  const MenschAi._();

  static int choosePawn(MenschGameController game) {
    final legal = game.legalPawnIndices;
    assert(legal.isNotEmpty);
    if (legal.length == 1) return legal.first;

    final die = game.lastDie!;
    final me = game.currentPlayer;

    int bestPawn = legal.first;
    double bestScore = double.negativeInfinity;

    for (final pawnIdx in legal) {
      final oldProg = me.pawns[pawnIdx];
      final newProg = oldProg == -1 ? 0 : oldProg + die;
      double score = 0;

      if (oldProg == -1) {
        score += 95; // Bringing a new pawn out on 6 is strong.
      }
      if (newProg >= menschTrackLength) {
        score += 88 + (newProg - menschTrackLength) * 4;
      }

      if (newProg < menschTrackLength) {
        final targetGlobal = me.globalTrackIndexOf(newProg);
        final targetIsSafe =
            game.safeSquaresEnabled && menschSafeSquares.contains(targetGlobal);
        if (targetIsSafe) {
          score += 32;
        }

        // Check if this move captures an opponent pawn.
        if (!targetIsSafe) {
          for (final opp in game.players) {
            if (opp.id == me.id) continue;
            for (final oppProg in opp.pawns) {
              if (oppProg >= 0 &&
                  oppProg < menschTrackLength &&
                  opp.globalTrackIndexOf(oppProg) == targetGlobal) {
                score += 130;
              }
            }
          }
        }

        // Check danger before & after move (opponent 1..6 steps behind).
        if (!targetIsSafe && _isInDanger(game, me, targetGlobal)) {
          score -= 26;
        }
        if (oldProg >= 0 && oldProg < menschTrackLength) {
          final oldGlobal = me.globalTrackIndexOf(oldProg);
          final oldSafe =
              game.safeSquaresEnabled && menschSafeSquares.contains(oldGlobal);
          if (!oldSafe && _isInDanger(game, me, oldGlobal)) {
            score += 28; // Escaping danger!
          }
        }
      }

      score += newProg * 0.45;
      if (score > bestScore) {
        bestScore = score;
        bestPawn = pawnIdx;
      }
    }

    return bestPawn;
  }

  static bool _isInDanger(
    MenschGameController game,
    MenschPlayer me,
    int myGlobalSquare,
  ) {
    for (final opp in game.players) {
      if (opp.id == me.id) continue;
      for (final oppProg in opp.pawns) {
        if (oppProg >= 0 && oppProg < menschTrackLength) {
          final oppGlobal = opp.globalTrackIndexOf(oppProg);
          final dist =
              (myGlobalSquare - oppGlobal + menschTrackLength) % menschTrackLength;
          if (dist >= 1 && dist <= 6) {
            return true;
          }
        }
      }
    }
    return false;
  }
}
