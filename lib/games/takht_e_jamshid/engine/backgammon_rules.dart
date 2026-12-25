import 'dart:math';

import 'board_state.dart';
import 'move.dart';
import 'player.dart';
import 'win_type.dart';

/// Pure rule engine for Persian Backgammon.
class BackgammonRules {
  const BackgammonRules._();

  /// Returns true if all of [player]'s remaining checkers are in their home board
  /// and none are on the bar.
  static bool canBearOff(BoardState board, Player player) {
    if (board.barCount(player) > 0) return false;

    if (player == Player.white) {
      // White home is 0..5; check 6..23 for any white checker.
      for (int i = 6; i < 24; i++) {
        if (board.countAt(i, Player.white) > 0) return false;
      }
      return true;
    } else {
      // Black home is 18..23; check 0..17 for any black checker.
      for (int i = 0; i < 18; i++) {
        if (board.countAt(i, Player.black) > 0) return false;
      }
      return true;
    }
  }

  /// Generates all legal single-die moves for [player] using [die] (`1..6`).
  static List<BackgammonMove> singleDieMoves(
    BoardState board,
    Player player,
    int die,
  ) {
    assert(die >= 1 && die <= 6, 'Die must be between 1 and 6');
    final moves = <BackgammonMove>[];

    // Mandatory bar re-entry before any other move.
    if (board.barCount(player) > 0) {
      final entryPoint = player == Player.white ? 24 - die : die - 1;
      if (!board.isBlockedFor(entryPoint, player)) {
        moves.add(
          BackgammonMove(
            from: barIndex,
            to: entryPoint,
            dieUsed: die,
            isHit: board.hasBlotOfOpponent(entryPoint, player),
          ),
        );
      }
      return moves;
    }

    final bearingOffAllowed = canBearOff(board, player);

    for (int from = 0; from < 24; from++) {
      if (board.countAt(from, player) == 0) continue;

      if (player == Player.white) {
        final target = from - die;
        if (target >= 0) {
          if (!board.isBlockedFor(target, Player.white)) {
            moves.add(
              BackgammonMove(
                from: from,
                to: target,
                dieUsed: die,
                isHit: board.hasBlotOfOpponent(target, Player.white),
              ),
            );
          }
        } else if (bearingOffAllowed) {
          // Exact bear-off: target == -1 (die == from + 1)
          // Overshoot bear-off: allowed only if no white checker on higher home points (from+1 .. 5)
          if (target == -1 || !_hasFurtherHomeChecker(board, Player.white, from)) {
            moves.add(
              BackgammonMove(
                from: from,
                to: bearOffIndex,
                dieUsed: die,
              ),
            );
          }
        }
      } else {
        final target = from + die;
        if (target <= 23) {
          if (!board.isBlockedFor(target, Player.black)) {
            moves.add(
              BackgammonMove(
                from: from,
                to: target,
                dieUsed: die,
                isHit: board.hasBlotOfOpponent(target, Player.black),
              ),
            );
          }
        } else if (bearingOffAllowed) {
          // Exact bear-off: target == 24 (die == 24 - from)
          // Overshoot bear-off: allowed only if no black checker on further home points (18 .. from-1)
          if (target == 24 || !_hasFurtherHomeChecker(board, Player.black, from)) {
            moves.add(
              BackgammonMove(
                from: from,
                to: bearOffIndex,
                dieUsed: die,
              ),
            );
          }
        }
      }
    }

    return moves;
  }

  static bool _hasFurtherHomeChecker(
    BoardState board,
    Player player,
    int from,
  ) {
    if (player == Player.white) {
      for (int i = from + 1; i <= 5; i++) {
        if (board.countAt(i, Player.white) > 0) return true;
      }
      return false;
    } else {
      for (int i = 18; i < from; i++) {
        if (board.countAt(i, Player.black) > 0) return true;
      }
      return false;
    }
  }

  /// Applies [move] to [board] for [player] and returns the updated immutable [BoardState].
  static BoardState applyMove(
    BoardState board,
    Player player,
    BackgammonMove move,
  ) {
    final pts = List<int>.from(board.points);
    var whiteBar = board.whiteBar;
    var blackBar = board.blackBar;
    var whiteBorneOff = board.whiteBorneOff;
    var blackBorneOff = board.blackBorneOff;

    // 1. Remove checker from source.
    if (move.isEnterFromBar) {
      if (player == Player.white) {
        whiteBar -= 1;
      } else {
        blackBar -= 1;
      }
    } else {
      pts[move.from] -= player.sign;
    }

    // 2. Place checker at destination.
    if (move.isBearOff) {
      if (player == Player.white) {
        whiteBorneOff += 1;
      } else {
        blackBorneOff += 1;
      }
    } else {
      // Check for hitting an opponent blot.
      if (board.hasBlotOfOpponent(move.to, player)) {
        pts[move.to] = 0;
        if (player == Player.white) {
          blackBar += 1;
        } else {
          whiteBar += 1;
        }
      }
      pts[move.to] += player.sign;
    }

    return BoardState(
      points: pts,
      whiteBar: whiteBar,
      blackBar: blackBar,
      whiteBorneOff: whiteBorneOff,
      blackBorneOff: blackBorneOff,
    );
  }

  /// Returns all legal immediate moves for [player] given [remainingDice].
  ///
  /// Enforces official Backgammon turn legality:
  /// 1. Players must use the maximum number of dice possible.
  /// 2. If two distinct dice remain and only one can be played (never both),
  ///    the higher die must be played if it has a legal move.
  static List<BackgammonMove> legalFirstMoves(
    BoardState board,
    Player player,
    List<int> remainingDice,
  ) {
    if (remainingDice.isEmpty || checkWinner(board) != null) {
      return const [];
    }

    final uniqueDice = remainingDice.toSet().toList()..sort();
    final scoredMoves = <_ScoredMove>[];
    final memo = <String, int>{};
    var maxDiceUsable = 0;

    for (final die in uniqueDice) {
      final candidates = singleDieMoves(board, player, die);
      if (candidates.isEmpty) continue;

      final nextRemaining = _removeOne(remainingDice, die);
      for (final move in candidates) {
        final nextBoard = applyMove(board, player, move);
        final further = _maxUsableDice(nextBoard, player, nextRemaining, memo);
        final totalUsed = 1 + further;
        if (totalUsed > maxDiceUsable) {
          maxDiceUsable = totalUsed;
        }
        scoredMoves.add(_ScoredMove(move, totalUsed));
      }
    }

    if (scoredMoves.isEmpty) return const [];

    var bestMoves = scoredMoves
        .where((s) => s.totalDiceUsed == maxDiceUsable)
        .map((s) => s.move)
        .toList();

    // Higher-die rule: if 2 distinct dice remain and at most 1 die can be used,
    // the player must use the larger die if possible.
    if (maxDiceUsable == 1 && uniqueDice.length == 2) {
      final higherDie = max(uniqueDice[0], uniqueDice[1]);
      final higherDieMoves =
          bestMoves.where((m) => m.dieUsed == higherDie).toList();
      if (higherDieMoves.isNotEmpty) {
        bestMoves = higherDieMoves;
      }
    }

    // Deduplicate while preserving order.
    final seen = <BackgammonMove>{};
    return bestMoves.where(seen.add).toList();
  }

  /// Computes the maximum number of dice from [remainingDice] that [player]
  /// can legally play starting from [board], using memoization to avoid
  /// redundant sub-tree exploration on blocked doubles.
  static int maxUsableDice(
    BoardState board,
    Player player,
    List<int> remainingDice,
  ) {
    return _maxUsableDice(board, player, remainingDice, <String, int>{});
  }

  static String _memoKey(BoardState board, List<int> remainingDice) {
    final sortedDice = List<int>.from(remainingDice)..sort();
    final buf = StringBuffer();
    for (int i = 0; i < 24; i++) {
      if (i > 0) buf.write(',');
      buf.write(board.points[i]);
    }
    buf
      ..write('|')
      ..write(board.whiteBar)
      ..write(',')
      ..write(board.blackBar)
      ..write(',')
      ..write(board.whiteBorneOff)
      ..write(',')
      ..write(board.blackBorneOff)
      ..write('|');
    for (int i = 0; i < sortedDice.length; i++) {
      if (i > 0) buf.write(',');
      buf.write(sortedDice[i]);
    }
    return buf.toString();
  }

  static int _maxUsableDice(
    BoardState board,
    Player player,
    List<int> remainingDice,
    Map<String, int> memo,
  ) {
    if (remainingDice.isEmpty || checkWinner(board) != null) return 0;

    final key = _memoKey(board, remainingDice);
    final cached = memo[key];
    if (cached != null) return cached;

    final uniqueDice = remainingDice.toSet();
    var best = 0;
    for (final die in uniqueDice) {
      final moves = singleDieMoves(board, player, die);
      if (moves.isEmpty) continue;

      final nextRemaining = _removeOne(remainingDice, die);
      for (final move in moves) {
        final nextBoard = applyMove(board, player, move);
        final count = 1 + _maxUsableDice(nextBoard, player, nextRemaining, memo);
        if (count > best) {
          best = count;
          // Early exit if we can already use all remaining dice.
          if (best == remainingDice.length) {
            memo[key] = best;
            return best;
          }
        }
      }
    }
    memo[key] = best;
    return best;
  }

  static List<int> _removeOne(List<int> dice, int value) {
    final copy = List<int>.from(dice);
    copy.remove(value);
    return copy;
  }

  /// Checks whether the game has ended and classifies the win type:
  /// - [WinType.normal]: برد عادی
  /// - [WinType.gammon]: مارس
  /// - [WinType.backgammon]: سگ‌مارس
  static GameResult? checkWinner(BoardState board) {
    if (board.whiteBorneOff >= 15) {
      return _classifyWin(board, Player.white);
    }
    if (board.blackBorneOff >= 15) {
      return _classifyWin(board, Player.black);
    }
    return null;
  }

  static GameResult _classifyWin(BoardState board, Player winner) {
    final loser = winner.opponent;
    if (board.borneOffCount(loser) > 0) {
      return GameResult(winner: winner, winType: WinType.normal);
    }

    final loserOnBar = board.barCount(loser) > 0;
    final loserInWinnerHome = board.hasCheckerInHomeOf(loser, winner);
    if (loserOnBar || loserInWinnerHome) {
      return GameResult(winner: winner, winType: WinType.backgammon);
    }

    return GameResult(winner: winner, winType: WinType.gammon);
  }
}

class _ScoredMove {
  const _ScoredMove(this.move, this.totalDiceUsed);

  final BackgammonMove move;
  final int totalDiceUsed;
}
