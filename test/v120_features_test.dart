import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:persian_backgammon/core/storage/prefs_service.dart';
import 'package:persian_backgammon/games/takht_e_jamshid/engine/engine.dart';

void main() {
  group('v1.2.0 Undo Stack Persistence (_turnUndoStack)', () {
    tearDown(() async {
      await PrefsService.instance.clearSavedGameSession();
    });

    test('Preserves mid-turn undo stack across toJson/fromJson', () {
      final game = BackgammonGameController();
      game.rollDice(die1: 3, die2: 2);

      final firstMove = game.legalMoves.firstWhere(
        (m) => m.from == 5 && m.to == 2 && m.dieUsed == 3,
      );
      expect(game.playMove(firstMove), isTrue);
      expect(game.canUndo, isTrue);
      expect(game.undoCount, 1);

      final restored = BackgammonGameController.fromJson(game.toJson());
      expect(restored.canUndo, isTrue);
      expect(restored.undoCount, 1);
      expect(restored.undoOwner, Player.white);

      final undone = restored.undoLastMove();
      expect(undone, firstMove);
      expect(restored.board.points[5], 5);
      expect(restored.board.points[2], 0);
      expect(restored.remainingDice, [3, 2]);
      expect(restored.canUndo, isFalse);
    });

    test('Preserves completed-turn 2-step undo stack through PrefsService',
        () async {
      final game = BackgammonGameController();
      game.rollDice(die1: 3, die2: 2);

      final m1 = game.legalMoves.firstWhere(
        (m) => m.from == 5 && m.to == 2 && m.dieUsed == 3,
      );
      expect(game.playMove(m1), isTrue);
      final m2 = game.legalMoves.firstWhere(
        (m) => m.from == 5 && m.to == 3 && m.dieUsed == 2,
      );
      expect(game.playMove(m2), isTrue);

      expect(game.canConfirmTurn, isTrue);
      expect(game.undoCount, 2);

      final match = MatchController(whiteName: 'آرش', blackName: 'سهراب');
      await PrefsService.instance.saveGameSession(
        game,
        match,
        vsAi: true,
        aiDifficulty: AiDifficulty.easy,
      );

      final loaded = await PrefsService.instance.loadGameSession();
      expect(loaded, isNotNull);
      expect(loaded!.vsAi, isTrue);
      expect(loaded.aiDifficulty, AiDifficulty.easy);
      expect(loaded.game.canConfirmTurn, isTrue);
      expect(loaded.game.undoCount, 2);

      // Undo both moves one-by-one after reload.
      expect(loaded.game.undoLastMove(), m2);
      expect(loaded.game.undoLastMove(), m1);
      expect(loaded.game.canUndo, isFalse);
      expect(loaded.game.remainingDice, [3, 2]);
      expect(loaded.game.board.points[5], 5);
    });
  });

  group('v1.2.0 Memoized _maxUsableDice on Blocked Doubles', () {
    test('Computes exact usable dice quickly when double is partially blocked',
        () {
      // White has 2 checkers on point 10 (idx 9), rest safe on point 1 (idx 0).
      // Black builds a prime blocking points 8, 6, 4 (idx 7, 5, 3), leaving
      // only point 8 (idx 7) open and point 6 (idx 5) blocked -> on double 2s,
      // White can move at most 2 checkers from 9->7 (2 dice), never 4.
      final pts = List<int>.filled(24, 0);
      pts[9] = 2;
      pts[0] = 13;
      pts[5] = -2; // Blocks 7 -> 5
      pts[18] = -13;
      final board = BoardState(points: pts);

      final sw = Stopwatch()..start();
      final maxDice = BackgammonRules.maxUsableDice(
        board,
        Player.white,
        const [2, 2, 2, 2],
      );
      final moves = BackgammonRules.legalFirstMoves(
        board,
        Player.white,
        const [2, 2, 2, 2],
      );
      sw.stop();

      expect(maxDice, 2);
      expect(moves, isNotEmpty);
      expect(moves.every((m) => m.from == 9 && m.to == 7), isTrue);
      expect(sw.elapsedMilliseconds, lessThan(200));
    });
  });

  group('v1.2.0 Pure Dart Heuristic AI', () {
    test('Returns a valid playable turn sequence for both Easy and Medium', () {
      for (final difficulty in AiDifficulty.values) {
        final game = BackgammonGameController(startingPlayer: Player.black);
        game.rollDice(die1: 6, die2: 1);

        final turnMoves = BackgammonAi.chooseTurn(
          game.board,
          Player.black,
          game.remainingDice,
          difficulty: difficulty,
          random: Random(42),
        );

        expect(turnMoves, isNotEmpty);
        for (final move in turnMoves) {
          expect(game.playMove(move), isTrue);
        }
        expect(game.remainingDice, isEmpty);
      }
    });

    test('Medium AI prefers hitting an exposed opponent blot over passive play',
        () {
      final pts = List<int>.filled(24, 0);
      pts[10] = -2; // Black checkers at idx 10
      pts[19] = -13; // Black home
      pts[13] = 1; // White blot at idx 13 (exact distance 3 from idx 10)
      pts[2] = 14; // White home
      final board = BoardState(points: pts);

      final moves = BackgammonAi.chooseTurn(
        board,
        Player.black,
        const [3, 1],
        difficulty: AiDifficulty.medium,
        random: Random(7),
      );

      expect(moves.any((m) => m.isHit && m.to == 13), isTrue);
    });

    test('evaluateBoard ranks winning state highest and safe points above blots',
        () {
      final winBoard = BoardState(
        points: List<int>.filled(24, 0)..[0] = 15,
        blackBorneOff: 15,
      );
      final normalBoard = BoardState.initial();
      expect(
        BackgammonAi.evaluateBoard(winBoard, Player.black),
        greaterThan(BackgammonAi.evaluateBoard(normalBoard, Player.black)),
      );

      final safePts = List<int>.filled(24, 0);
      safePts[11] = -2; // Safe made point at same average pip as blots
      safePts[20] = -13;
      safePts[18] = 15; // Same opponent position in both boards

      final blotPts = List<int>.filled(24, 0);
      blotPts[10] = -1;
      blotPts[12] = -1;
      blotPts[20] = -13;
      blotPts[18] = 15; // White ahead of Black blots, so contact exists

      expect(
        BackgammonAi.evaluateBoard(BoardState(points: safePts), Player.black),
        greaterThan(
          BackgammonAi.evaluateBoard(BoardState(points: blotPts), Player.black),
        ),
      );
    });
  });

  group('v1.2.0 Tabletop Mode Preference Persistence', () {
    tearDown(() async {
      await PrefsService.instance.saveTabletopMode(false);
    });

    test('Persists and restores tabletopMode via PrefsService', () async {
      await PrefsService.instance.saveTabletopMode(true);
      expect(await PrefsService.instance.loadTabletopMode(), isTrue);

      final prefs = await PrefsService.instance.loadMatchPreferences();
      expect(prefs.tabletopMode, isTrue);

      await PrefsService.instance.saveTabletopMode(false);
      expect(await PrefsService.instance.loadTabletopMode(), isFalse);
    });
  });
}
