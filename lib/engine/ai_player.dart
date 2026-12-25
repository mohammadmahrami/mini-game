import 'dart:math';

import 'backgammon_rules.dart';
import 'board_state.dart';
import 'move.dart';
import 'player.dart';
import 'win_type.dart';

/// Offline AI difficulty levels for single-player mode.
enum AiDifficulty {
  easy('easy', 'ساده'),
  medium('medium', 'متوسط'),
  hard('hard', 'سخت');

  const AiDifficulty(this.storageKey, this.titleFa);

  final String storageKey;
  final String titleFa;

  static AiDifficulty fromStorageKey(String? raw) {
    for (final d in values) {
      if (d.storageKey == raw) return d;
    }
    return AiDifficulty.medium;
  }
}

class _TurnCandidate {
  const _TurnCandidate(this.moves, this.resultingBoard);

  final List<BackgammonMove> moves;
  final BoardState resultingBoard;
}

/// Top-level Isolate-friendly entry point for `compute()` so Hard AI never
/// drops frames on mid-range mobile devices.
List<Map<String, dynamic>> computeAiTurnInIsolate(
  Map<String, dynamic> request,
) {
  final board = BoardState.fromJson(request['board'] as Map<String, dynamic>);
  final player = Player.values.byName(request['player'] as String);
  final remainingDice = (request['remainingDice'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList();
  final difficulty =
      AiDifficulty.fromStorageKey(request['difficulty'] as String?);
  final seed = request['seed'] as int?;

  final moves = BackgammonAi.chooseTurn(
    board,
    player,
    remainingDice,
    difficulty: difficulty,
    random: seed != null ? Random(seed) : null,
  );
  return moves.map((m) => m.toJson()).toList();
}

/// Pure Dart heuristic + lightweight 2-ply Expectiminimax AI for Persian Backgammon.
/// Completely decoupled from Flutter UI and zero external dependencies.
class BackgammonAi {
  const BackgammonAi._();

  /// All 21 distinct dice rolls with their exact probability weights (`1/36` or `2/36`).
  static const List<(int, int, double)> _diceOutcomes = [
    (1, 1, 1 / 36),
    (2, 2, 1 / 36),
    (3, 3, 1 / 36),
    (4, 4, 1 / 36),
    (5, 5, 1 / 36),
    (6, 6, 1 / 36),
    (1, 2, 2 / 36),
    (1, 3, 2 / 36),
    (1, 4, 2 / 36),
    (1, 5, 2 / 36),
    (1, 6, 2 / 36),
    (2, 3, 2 / 36),
    (2, 4, 2 / 36),
    (2, 5, 2 / 36),
    (2, 6, 2 / 36),
    (3, 4, 2 / 36),
    (3, 5, 2 / 36),
    (3, 6, 2 / 36),
    (4, 5, 2 / 36),
    (4, 6, 2 / 36),
    (5, 6, 2 / 36),
  ];

  /// Chooses a complete legal sequence of moves for [player] given [remainingDice].
  /// Returns an empty list if no legal move exists.
  static List<BackgammonMove> chooseTurn(
    BoardState board,
    Player player,
    List<int> remainingDice, {
    AiDifficulty difficulty = AiDifficulty.medium,
    Random? random,
  }) {
    if (remainingDice.isEmpty || BackgammonRules.checkWinner(board) != null) {
      return const [];
    }

    final candidates = _generateTurnCandidates(board, player, remainingDice);
    if (candidates.isEmpty) return const [];
    if (candidates.length == 1) return candidates.first.moves;

    final rng = random ?? Random();

    if (difficulty == AiDifficulty.hard) {
      return _chooseHardTurn(candidates, player, rng);
    }

    final scored = candidates
        .map(
          (c) => (
            candidate: c,
            score: evaluateBoard(c.resultingBoard, player) +
                rng.nextDouble() * 0.05,
          ),
        )
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    if (difficulty == AiDifficulty.medium) {
      return scored.first.candidate.moves;
    }

    // Easy mode: choose randomly among the top ~40% of legal turns (at least 2).
    final poolSize =
        max(2, (scored.length * 0.4).ceil()).clamp(1, scored.length);
    return scored[rng.nextInt(poolSize)].candidate.moves;
  }

  /// Lightweight 2-ply Expectiminimax for Hard difficulty:
  /// 1. Ranks all legal turn candidates with [evaluateBoardAdvanced].
  /// 2. Evaluates the top 6 candidates across all 21 weighted opponent dice
  ///    outcomes assuming the opponent picks their best 1-ply reply.
  static List<BackgammonMove> _chooseHardTurn(
    List<_TurnCandidate> candidates,
    Player player,
    Random rng,
  ) {
    final preRanked = candidates
        .map(
          (c) => (
            candidate: c,
            baseScore: evaluateBoardAdvanced(c.resultingBoard, player),
          ),
        )
        .toList()
      ..sort((a, b) => b.baseScore.compareTo(a.baseScore));

    // Immediate winning turn needs no further lookahead.
    if (BackgammonRules.checkWinner(preRanked.first.candidate.resultingBoard)
            ?.winner ==
        player) {
      return preRanked.first.candidate.moves;
    }

    final topCandidates = preRanked.take(6).toList();
    final opponent = player.opponent;

    _TurnCandidate bestCandidate = topCandidates.first.candidate;
    double bestExpectedValue = double.negativeInfinity;

    for (final entry in topCandidates) {
      final afterMyMove = entry.candidate.resultingBoard;
      double expectedValue = 0.0;

      for (final (d1, d2, weight) in _diceOutcomes) {
        final oppDice = d1 == d2 ? [d1, d1, d1, d1] : [d1, d2];
        final oppReplies =
            _generateTurnCandidates(afterMyMove, opponent, oppDice);

        if (oppReplies.isEmpty) {
          // Opponent is danced/blocked — very strong position for us!
          expectedValue += weight * (entry.baseScore + 18.0);
          continue;
        }

        // Opponent minimizes our score (maximizes their own).
        double worstForMe = double.infinity;
        for (final reply in oppReplies) {
          final eval = evaluateBoardAdvanced(reply.resultingBoard, player);
          if (eval < worstForMe) {
            worstForMe = eval;
          }
        }
        expectedValue += weight * worstForMe;
      }

      expectedValue += rng.nextDouble() * 0.02;
      if (expectedValue > bestExpectedValue) {
        bestExpectedValue = expectedValue;
        bestCandidate = entry.candidate;
      }
    }

    return bestCandidate.moves;
  }

  /// Standard heuristic evaluation used by Easy and Medium levels.
  static double evaluateBoard(BoardState board, Player player) {
    final win = BackgammonRules.checkWinner(board);
    if (win != null) {
      final base = switch (win.winType) {
        WinType.normal => 10000.0,
        WinType.gammon => 12000.0,
        WinType.backgammon => 14000.0,
      };
      return win.winner == player ? base : -base;
    }

    final opponent = player.opponent;
    double score = 0.0;

    final myPips = _pipCount(board, player);
    final oppPips = _pipCount(board, opponent);
    score += (oppPips - myPips) * 0.55;

    score += board.borneOffCount(player) * 14.0;
    score -= board.borneOffCount(opponent) * 10.0;

    final myBar = board.barCount(player);
    final oppBar = board.barCount(opponent);
    final myHomeMadeCount = _homeMadePointsCount(board, player);
    score += oppBar * (22.0 + myHomeMadeCount * 3.5);
    score -= myBar * 26.0;

    final hasContact = _hasContact(board, player);
    int consecutiveMade = 0;

    for (int i = 0; i < 24; i++) {
      final myCount = board.countAt(i, player);
      final distToBearOff = _distanceToBearOff(i, player);

      if (myCount >= 2) {
        consecutiveMade++;
        final isHome = distToBearOff <= 6;
        final isGolden = distToBearOff >= 4 && distToBearOff <= 8;
        score += 7.0;
        if (isHome) score += 5.5;
        if (isGolden) score += 3.0;
        if (consecutiveMade >= 3) {
          score += consecutiveMade * 2.4;
        }
        if (myCount > 5) {
          score -= (myCount - 5) * 2.2;
        }
      } else {
        consecutiveMade = 0;
        if (myCount == 1) {
          if (hasContact && _opponentCanHit(board, player, i)) {
            final vulnerability = 10.0 + (24 - distToBearOff) * 0.55;
            score -= vulnerability;
          } else {
            score -= 1.5;
          }
        }
      }

      if (myCount > 0 && distToBearOff >= 19) {
        score -= myCount * 3.2;
      }
    }

    return score;
  }

  /// Advanced heuristic evaluation for Hard AI:
  /// Adds direct-shot blot risk weighting, opponent-home anchor strategy,
  /// trapped-checker prime valuation, and clean bear-off efficiency.
  static double evaluateBoardAdvanced(BoardState board, Player player) {
    final win = BackgammonRules.checkWinner(board);
    if (win != null) {
      final base = switch (win.winType) {
        WinType.normal => 10000.0,
        WinType.gammon => 12500.0,
        WinType.backgammon => 15000.0,
      };
      return win.winner == player ? base : -base;
    }

    final opponent = player.opponent;
    final hasContact = _hasContact(board, player);
    double score = 0.0;

    // 1. Pip race (heavier weight in pure race / bear-off).
    final myPips = _pipCount(board, player);
    final oppPips = _pipCount(board, opponent);
    score += (oppPips - myPips) * (hasContact ? 0.65 : 1.35);

    // 2. Bear-off progress.
    score += board.borneOffCount(player) * 18.0;
    score -= board.borneOffCount(opponent) * 14.0;

    // 3. Bar pressure amplified by closed home-board points.
    final myBar = board.barCount(player);
    final oppBar = board.barCount(opponent);
    final myHomeMade = _homeMadePointsCount(board, player);
    final oppHomeMade = _homeMadePointsCount(board, opponent);
    score += oppBar * (25.0 + myHomeMade * 4.5);
    score -= myBar * (28.0 + oppHomeMade * 4.2);

    // 4. Board structure: primes, anchors, direct-shot blots, and wastage.
    int myPrime = 0;
    int maxPrime = 0;
    int myAnchorsInOppHome = 0;

    for (int i = 0; i < 24; i++) {
      final myCount = board.countAt(i, player);
      final dist = _distanceToBearOff(i, player); // 1..24

      if (myCount >= 2) {
        myPrime++;
        if (myPrime > maxPrime) maxPrime = myPrime;

        final isHome = dist <= 6;
        final isGolden = dist == 5 || dist == 7; // 5-point & bar-point
        final isOppHomeAnchor = dist >= 19 && dist <= 23;

        score += 8.0;
        if (isHome) score += 6.5;
        if (isGolden) score += 5.0;
        if (hasContact && isOppHomeAnchor) {
          myAnchorsInOppHome++;
          // Strongest anchor on opponent's 5-point (dist 20) or 4-point (dist 21).
          score += (dist == 20 || dist == 21) ? 11.0 : 7.5;
        }
        if (myCount > 5 && hasContact) {
          score -= (myCount - 5) * 2.8;
        }
      } else {
        myPrime = 0;
        if (myCount == 1) {
          if (hasContact) {
            final directShooters = _directHitDistanceCount(board, player, i);
            if (directShooters > 0) {
              // Higher penalty for blots close to bearing off (lost pips).
              score -= directShooters * (4.5 + (24 - dist) * 0.25);
            } else if (_opponentCanHit(board, player, i)) {
              score -= 5.0;
            }
          } else {
            // In a pure race, stray single checkers on higher points slightly hurt.
            score -= 0.8;
          }
        }
      }

      // Penalty for unanchored back checkers stuck in opponent's home.
      if (myCount == 1 && dist >= 19) {
        score -= 5.5;
      }
    }

    // Prime blockade bonus (especially 4-to-6 point primes with contact).
    if (hasContact && maxPrime >= 4) {
      score += maxPrime * maxPrime * 1.4;
    }

    // Avoid over-anchoring (1 anchor is great; 2+ slows the race).
    if (myAnchorsInOppHome > 1) {
      score -= (myAnchorsInOppHome - 1) * 4.5;
    }

    return score;
  }

  static int _directHitDistanceCount(
    BoardState board,
    Player player,
    int pointIndex,
  ) {
    final opponent = player.opponent;
    int threats = 0;
    if (board.barCount(opponent) > 0) {
      if (player == Player.white && pointIndex <= 5) threats += 2;
      if (player == Player.black && pointIndex >= 18) threats += 2;
    }
    for (int d = 1; d <= 6; d++) {
      final src = player == Player.white ? pointIndex - d : pointIndex + d;
      if (src >= 0 && src < 24 && board.countAt(src, opponent) > 0) {
        threats++;
      }
    }
    return threats;
  }

  static List<_TurnCandidate> _generateTurnCandidates(
    BoardState board,
    Player player,
    List<int> remainingDice,
  ) {
    final results = <_TurnCandidate>[];
    final visitedFinalBoards = <String>{};
    final visitedPartial = <String>{};

    void dfs(
      BoardState currentBoard,
      List<int> diceLeft,
      List<BackgammonMove> path,
    ) {
      final moves = BackgammonRules.legalFirstMoves(
        currentBoard,
        player,
        diceLeft,
      );
      if (moves.isEmpty) {
        if (path.isNotEmpty) {
          final finalKey = _boardSignature(currentBoard);
          if (visitedFinalBoards.add(finalKey)) {
            results.add(
              _TurnCandidate(
                List<BackgammonMove>.unmodifiable(path),
                currentBoard,
              ),
            );
          }
        }
        return;
      }

      for (final move in moves) {
        final nextBoard = BackgammonRules.applyMove(currentBoard, player, move);
        final nextDice = List<int>.from(diceLeft)..remove(move.dieUsed);
        final stateKey = '${_boardSignature(nextBoard)}|${nextDice.join(",")}';
        if (!visitedPartial.add(stateKey)) continue;

        path.add(move);
        dfs(nextBoard, nextDice, path);
        path.removeLast();
      }
    }

    dfs(board, remainingDice, <BackgammonMove>[]);
    return results;
  }

  static String _boardSignature(BoardState b) =>
      '${b.points.join(",")}|${b.whiteBar},${b.blackBar},${b.whiteBorneOff},${b.blackBorneOff}';

  static int _distanceToBearOff(int pointIndex, Player player) =>
      player == Player.white ? pointIndex + 1 : 24 - pointIndex;

  static int _pipCount(BoardState board, Player player) {
    int total = board.barCount(player) * 25;
    for (int i = 0; i < 24; i++) {
      final count = board.countAt(i, player);
      if (count > 0) {
        total += count * _distanceToBearOff(i, player);
      }
    }
    return total;
  }

  static int _homeMadePointsCount(BoardState board, Player player) {
    int made = 0;
    final start = player == Player.white ? 0 : 18;
    for (int i = start; i < start + 6; i++) {
      if (board.countAt(i, player) >= 2) made++;
    }
    return made;
  }

  static bool _hasContact(BoardState board, Player player) {
    if (board.whiteBar > 0 || board.blackBar > 0) return true;
    int maxWhite = -1;
    int minBlack = 24;
    for (int i = 0; i < 24; i++) {
      if (board.countAt(i, Player.white) > 0 && i > maxWhite) maxWhite = i;
      if (board.countAt(i, Player.black) > 0 && i < minBlack) minBlack = i;
    }
    return maxWhite > minBlack;
  }

  static bool _opponentCanHit(BoardState board, Player player, int pointIndex) {
    final opponent = player.opponent;
    if (board.barCount(opponent) > 0) {
      if (player == Player.white && pointIndex <= 5) return true;
      if (player == Player.black && pointIndex >= 18) return true;
    }
    if (player == Player.white) {
      for (int i = 0; i < pointIndex; i++) {
        if (board.countAt(i, Player.black) > 0) return true;
      }
    } else {
      for (int i = pointIndex + 1; i < 24; i++) {
        if (board.countAt(i, Player.white) > 0) return true;
      }
    }
    return false;
  }
}
