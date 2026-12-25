import 'dart:math';

import 'backgammon_rules.dart';
import 'board_state.dart';
import 'move.dart';
import 'player.dart';
import 'win_type.dart';

/// Offline AI difficulty levels for single-player mode.
enum AiDifficulty {
  easy('easy', 'ساده'),
  medium('medium', 'متوسط');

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

/// Pure Dart heuristic AI for Persian Backgammon.
/// Completely decoupled from Flutter UI and zero external dependencies.
class BackgammonAi {
  const BackgammonAi._();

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

    final rng = random ?? Random();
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

    if (difficulty == AiDifficulty.medium || scored.length == 1) {
      return scored.first.candidate.moves;
    }

    // Easy mode: choose randomly among the top ~40% of legal turns (at least 2).
    final poolSize = max(2, (scored.length * 0.4).ceil()).clamp(1, scored.length);
    return scored[rng.nextInt(poolSize)].candidate.moves;
  }

  /// Heuristic evaluation of [board] from [player]'s perspective.
  /// Higher is better for [player].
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

    // 1. Pip count race (advancing & escaping back checkers).
    final myPips = _pipCount(board, player);
    final oppPips = _pipCount(board, opponent);
    score += (oppPips - myPips) * 0.55;

    // 2. Borne-off checkers.
    score += board.borneOffCount(player) * 14.0;
    score -= board.borneOffCount(opponent) * 10.0;

    // 3. Bar pressure (hitting opponent blots & avoiding being hit).
    final myBar = board.barCount(player);
    final oppBar = board.barCount(opponent);
    final myHomeMadeCount = _homeMadePointsCount(board, player);
    score += oppBar * (22.0 + myHomeMadeCount * 3.5);
    score -= myBar * 26.0;

    // 4. Made points, prime streaks, blot risk, and back-checker escape.
    final hasContact = _hasContact(board, player);
    int consecutiveMade = 0;

    for (int i = 0; i < 24; i++) {
      final myCount = board.countAt(i, player);
      final distToBearOff = _distanceToBearOff(i, player); // 1..24

      if (myCount >= 2) {
        consecutiveMade++;
        // Safe made point bonus; strongest in home board & bar/golden points (4..8).
        final isHome = distToBearOff <= 6;
        final isGolden = distToBearOff >= 4 && distToBearOff <= 8;
        score += 7.0;
        if (isHome) score += 5.5;
        if (isGolden) score += 3.0;
        if (consecutiveMade >= 3) {
          score += consecutiveMade * 2.4; // Prime blockade bonus
        }
        // Slight penalty for over-stacking (>5 checkers on one point).
        if (myCount > 5) {
          score -= (myCount - 5) * 2.2;
        }
      } else {
        consecutiveMade = 0;
        if (myCount == 1) {
          // Blot risk penalty when opponent can still hit it.
          if (hasContact && _opponentCanHit(board, player, i)) {
            final vulnerability = 10.0 + (24 - distToBearOff) * 0.55;
            score -= vulnerability;
          } else {
            score -= 1.5;
          }
        }
      }

      // Encourage escaping back checkers trapped in opponent's home board.
      if (myCount > 0 && distToBearOff >= 19) {
        score -= myCount * 3.2;
      }
    }

    return score;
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
      // Opponent enters into player's home board.
      if (player == Player.white && pointIndex <= 5) return true;
      if (player == Player.black && pointIndex >= 18) return true;
    }
    if (player == Player.white) {
      // Black moves upward (0 -> 23), so black checkers at < pointIndex can hit.
      for (int i = 0; i < pointIndex; i++) {
        if (board.countAt(i, Player.black) > 0) return true;
      }
    } else {
      // White moves downward (23 -> 0), so white checkers at > pointIndex can hit.
      for (int i = pointIndex + 1; i < 24; i++) {
        if (board.countAt(i, Player.white) > 0) return true;
      }
    }
    return false;
  }
}
