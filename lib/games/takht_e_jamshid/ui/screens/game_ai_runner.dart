import 'dart:async';

import 'package:flutter/foundation.dart' show VoidCallback, compute;

import '../../../../core/ai/ai_pacing.dart';
import '../../engine/engine.dart';

/// Manages automated AI turn pacing, opening roll, Isolate computation for Hard
/// difficulty, and safe session-token cancellation when the user leaves, resets,
/// or undoes mid-turn.
class GameAiRunner {
  GameAiRunner({
    required this.vsAi,
    required this.difficulty,
    required this.game,
    required this.isMounted,
    required this.onRollOpening,
    required this.onRollForAi,
    required this.onApplyAiMove,
    required this.onConfirmAiTurn,
  });

  final bool vsAi;
  final AiDifficulty difficulty;
  final BackgammonGameController game;
  final bool Function() isMounted;
  final VoidCallback onRollOpening;
  final VoidCallback onRollForAi;
  final void Function(BackgammonMove move) onApplyAiMove;
  final VoidCallback onConfirmAiTurn;

  Timer? _timer;
  List<BackgammonMove> _pendingMoves = const [];
  int _sessionToken = 0;

  bool get isAiControllingTurn =>
      vsAi &&
      game.phase != GamePhase.gameOver &&
      ((game.phase == GamePhase.openingRoll &&
              game.pendingHumanOpeningDie != null) ||
          (game.phase != GamePhase.openingRoll &&
              game.currentPlayer == Player.black &&
              !game.canConfirmTurn));

  void cancel() {
    _sessionToken++;
    _timer?.cancel();
    _timer = null;
    _pendingMoves = const [];
  }

  void dispose() => cancel();

  void scheduleIfNeeded() {
    if (!vsAi || !isMounted() || game.phase == GamePhase.gameOver) return;
    if (_timer != null && _timer!.isActive) return;

    final token = _sessionToken;

    if (game.phase == GamePhase.openingRoll) {
      // Fair opening roll: wait until the human rolls first, then AI rolls
      // after a natural human-like pause (~1.25s - 1.65s).
      if (game.pendingHumanOpeningDie == null) return;
      _timer = Timer(AiPacing.backgammonOpeningRoll(), () {
        if (!isMounted() || token != _sessionToken) return;
        if (game.phase != GamePhase.openingRoll ||
            game.pendingHumanOpeningDie == null) {
          return;
        }
        onRollOpening();
        scheduleIfNeeded();
      });
      return;
    }

    if (game.currentPlayer != Player.black) return;

    if (game.phase == GamePhase.waitingForRoll) {
      _timer = Timer(AiPacing.backgammonRoll(), () {
        if (!isMounted() || token != _sessionToken) return;
        if (game.phase != GamePhase.waitingForRoll ||
            game.currentPlayer != Player.black) {
          return;
        }
        onRollForAi();
        if (game.phase == GamePhase.moving &&
            game.currentPlayer == Player.black) {
          _planAndExecuteMoves(token);
        }
      });
    } else if (game.phase == GamePhase.moving) {
      _planAndExecuteMoves(token);
    }
  }

  Future<void> _planAndExecuteMoves(int token) async {
    List<BackgammonMove> chosenMoves;
    if (difficulty == AiDifficulty.hard) {
      final rawMoves = await compute(computeAiTurnInIsolate, <String, dynamic>{
        'board': game.board.toJson(),
        'player': Player.black.name,
        'remainingDice': game.remainingDice,
        'difficulty': difficulty.storageKey,
      });
      if (!isMounted() || token != _sessionToken) return;
      chosenMoves = rawMoves.map(BackgammonMove.fromJson).toList();
    } else {
      chosenMoves = List<BackgammonMove>.from(
        BackgammonAi.chooseTurn(
          game.board,
          Player.black,
          game.remainingDice,
          difficulty: difficulty,
        ),
      );
    }

    if (!isMounted() || token != _sessionToken) return;
    _pendingMoves = chosenMoves;
    _scheduleNextMove(token);
  }

  void _scheduleNextMove(int token) {
    if (!isMounted() || token != _sessionToken) return;
    if (game.currentPlayer != Player.black || _pendingMoves.isEmpty) {
      if (game.canConfirmTurn && game.undoOwner == Player.black) {
        onConfirmAiTurn();
      }
      return;
    }

    _timer = Timer(AiPacing.backgammonMove(), () {
      if (!isMounted() ||
          token != _sessionToken ||
          game.phase != GamePhase.moving) {
        return;
      }
      final nextMove = _pendingMoves.removeAt(0);
      onApplyAiMove(nextMove);

      if (game.phase == GamePhase.moving &&
          game.currentPlayer == Player.black &&
          _pendingMoves.isNotEmpty) {
        _scheduleNextMove(token);
      }
    });
  }
}
