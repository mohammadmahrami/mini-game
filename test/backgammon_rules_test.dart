import 'package:flutter_test/flutter_test.dart';
import 'package:persian_backgammon/games/takht_e_jamshid/engine/engine.dart';

void main() {
  group('Standard initial setup', () {
    test('has 15 white and 15 black checkers in standard Persian Backgammon positions', () {
      final board = BoardState.initial();
      expect(board.totalCheckers(Player.white), 15);
      expect(board.totalCheckers(Player.black), 15);

      // White: 24(2), 13(5), 8(3), 6(5) -> indices 23, 12, 7, 5
      expect(board.points[23], 2);
      expect(board.points[12], 5);
      expect(board.points[7], 3);
      expect(board.points[5], 5);

      // Black: 1(2), 12(5), 17(3), 19(5) -> indices 0, 11, 16, 18
      expect(board.points[0], -2);
      expect(board.points[11], -5);
      expect(board.points[16], -3);
      expect(board.points[18], -5);
    });
  });

  group('Doubles and turn management', () {
    test('double roll grants 4 moves and switches turn after 4th move', () {
      final controller = BackgammonGameController();
      controller.rollDice(die1: 3, die2: 3);

      expect(controller.phase, GamePhase.moving);
      expect(controller.isDoubleRoll, isTrue);
      expect(controller.remainingDice, [3, 3, 3, 3]);

      // Play 4 legal moves (e.g. from point 8 (idx 7) -> idx 4 three times, plus idx 5 -> idx 2)
      for (int i = 0; i < 4; i++) {
        expect(controller.currentPlayer, Player.white);
        expect(controller.legalMoves, isNotEmpty);
        expect(controller.playMove(controller.legalMoves.first), isTrue);
      }

      expect(controller.currentPlayer, Player.black);
      expect(controller.phase, GamePhase.waitingForRoll);
      expect(controller.remainingDice, isEmpty);
    });
  });

  group('Blocked points, hitting blots, and Bar rules', () {
    test('cannot land on point with 2+ opponent checkers', () {
      final pts = List<int>.filled(24, 0);
      pts[10] = 1; // White
      pts[7] = -2; // Black blocked point at distance 3
      final board = BoardState(points: pts);

      final moves = BackgammonRules.singleDieMoves(board, Player.white, 3);
      expect(moves, isEmpty);
    });

    test('hitting opponent blot sends opponent to bar', () {
      final pts = List<int>.filled(24, 0);
      pts[10] = 1; // White
      pts[7] = -1; // Black blot
      final board = BoardState(points: pts);

      final moves = BackgammonRules.singleDieMoves(board, Player.white, 3);
      expect(moves, hasLength(1));
      expect(moves.first.isHit, isTrue);

      final after = BackgammonRules.applyMove(board, Player.white, moves.first);
      expect(after.points[10], 0);
      expect(after.points[7], 1);
      expect(after.blackBar, 1);
    });

    test('player on bar MUST enter from bar before any other move', () {
      final pts = List<int>.filled(24, 0);
      pts[10] = 2; // White checkers on board
      pts[21] = -2; // Blocks White entry for die=3 (24-3=21)
      pts[20] = -1; // Blot for die=4 (24-4=20)
      final board = BoardState(points: pts, whiteBar: 1);

      final moves3 = BackgammonRules.singleDieMoves(board, Player.white, 3);
      expect(moves3, isEmpty);

      final moves4 = BackgammonRules.singleDieMoves(board, Player.white, 4);
      expect(moves4, hasLength(1));
      expect(moves4.first.from, barIndex);
      expect(moves4.first.to, 20);
      expect(moves4.first.isHit, isTrue);

      final after = BackgammonRules.applyMove(board, Player.white, moves4.first);
      expect(after.whiteBar, 0);
      expect(after.blackBar, 1);
      expect(after.points[20], 1);
    });

    test('completely blocked bar entry passes turn automatically', () {
      final pts = List<int>.filled(24, 0);
      // Block White entry points 24-5=19 and 24-6=18
      pts[18] = -2;
      pts[19] = -2;
      final board = BoardState(points: pts, whiteBar: 1);

      final controller = BackgammonGameController(initialBoard: board);
      controller.rollDice(die1: 5, die2: 6);

      expect(controller.lastBlockedPlayer, Player.white);
      expect(controller.currentPlayer, Player.black);
      expect(controller.phase, GamePhase.waitingForRoll);
    });
  });

  group('Bearing off rules', () {
    test('bearing off is disallowed while any checker is outside home board', () {
      final pts = List<int>.filled(24, 0);
      pts[2] = 14; // White in home
      pts[6] = 1; // White outside home (point 7)
      final board = BoardState(points: pts);

      expect(BackgammonRules.canBearOff(board, Player.white), isFalse);
      final moves = BackgammonRules.singleDieMoves(board, Player.white, 5);
      expect(moves.any((m) => m.isBearOff), isFalse);
    });

    test('bearing off exact and overshoot rules work accurately', () {
      final pts = List<int>.filled(24, 0);
      pts[3] = 1; // Point 4
      pts[1] = 1; // Point 2
      final board = BoardState(points: pts, whiteBorneOff: 13);

      expect(BackgammonRules.canBearOff(board, Player.white), isTrue);

      // Die 6: Point 4 (idx 3) is the furthest checker, so it CAN bear off with 6.
      // Point 2 (idx 1) CANNOT bear off with 6 because idx 3 has a checker!
      final moves6 = BackgammonRules.singleDieMoves(board, Player.white, 6);
      expect(moves6, hasLength(1));
      expect(moves6.first.from, 3);
      expect(moves6.first.isBearOff, isTrue);

      // Die 2: Point 2 (idx 1) has exact bear-off, Point 4 (idx 3) moves to idx 1.
      final moves2 = BackgammonRules.singleDieMoves(board, Player.white, 2);
      expect(
        moves2.any((m) => m.from == 1 && m.isBearOff),
        isTrue,
      );
      expect(
        moves2.any((m) => m.from == 3 && m.to == 1),
        isTrue,
      );
    });
  });

  group('Full-dice and higher-die enforcement', () {
    test('when only one of two distinct dice is playable, higher die is mandatory', () {
      final pts = List<int>.filled(24, 0);
      pts[10] = 1; // Single White checker
      // Block 10-2-5=3 so cannot use both 2 and 5
      pts[3] = -2;
      final board = BoardState(points: pts);

      final legal = BackgammonRules.legalFirstMoves(board, Player.white, [2, 5]);
      // Moving by 5 -> idx 5 (then die 2 -> idx 3 blocked): uses 1 die (5).
      // Moving by 2 -> idx 8 (then die 5 -> idx 3 blocked): uses 1 die (2).
      // Higher-die rule requires playing die 5!
      expect(legal, hasLength(1));
      expect(legal.first.dieUsed, 5);
      expect(legal.first.to, 5);
    });
  });

  group('Endgame win classification (Normal, Gammon, Backgammon)', () {
    test('detects normal win (برد عادی) when loser bore off >= 1 checker', () {
      final pts = List<int>.filled(24, 0);
      pts[20] = -14;
      final board = BoardState(
        points: pts,
        whiteBorneOff: 15,
        blackBorneOff: 1,
      );

      final result = BackgammonRules.checkWinner(board);
      expect(
        result,
        const GameResult(winner: Player.white, winType: WinType.normal),
      );
    });

    test('detects gammon (مارس) when loser bore off 0 and has no checker on bar or winner home', () {
      final pts = List<int>.filled(24, 0);
      pts[10] = -15; // Black in outer board, not in White home (0..5)
      final board = BoardState(
        points: pts,
        whiteBorneOff: 15,
        blackBorneOff: 0,
      );

      final result = BackgammonRules.checkWinner(board);
      expect(
        result,
        const GameResult(winner: Player.white, winType: WinType.gammon),
      );
    });

    test('detects backgammon (سگ‌مارس) when loser has 0 borne off and checker in winner home', () {
      final pts = List<int>.filled(24, 0);
      pts[10] = -14;
      pts[2] = -1; // Inside White's home board (0..5)
      final board = BoardState(
        points: pts,
        whiteBorneOff: 15,
        blackBorneOff: 0,
      );

      final result = BackgammonRules.checkWinner(board);
      expect(
        result,
        const GameResult(winner: Player.white, winType: WinType.backgammon),
      );
    });

    test('detects backgammon (سگ‌مارس) when loser has 0 borne off and checker on bar', () {
      final pts = List<int>.filled(24, 0);
      pts[20] = -14;
      final board = BoardState(
        points: pts,
        whiteBorneOff: 15,
        blackBorneOff: 0,
        blackBar: 1,
      );

      final result = BackgammonRules.checkWinner(board);
      expect(
        result,
        const GameResult(winner: Player.white, winType: WinType.backgammon),
      );
    });
  });

  group('Multi-step turn undo', () {
    test('undoes a hit move and restores hit opponent checker from bar and consumed die', () {
      final pts = List<int>.filled(24, 0);
      pts[10] = 2; // White
      pts[7] = -1; // Black blot at distance 3
      final controller = BackgammonGameController(
        initialBoard: BoardState(points: pts),
      );

      controller.rollDice(die1: 3, die2: 2);
      expect(controller.canUndo, isFalse);

      final hitMove = controller.legalMoves
          .firstWhere((m) => m.from == 10 && m.to == 7 && m.isHit);
      expect(controller.playMove(hitMove), isTrue);

      expect(controller.board.points[10], 1);
      expect(controller.board.points[7], 1);
      expect(controller.board.blackBar, 1);
      expect(controller.remainingDice, [2]);
      expect(controller.canUndo, isTrue);

      final undone = controller.undoLastMove();
      expect(undone, hitMove);
      expect(controller.board.points[10], 2);
      expect(controller.board.points[7], -1);
      expect(controller.board.blackBar, 0);
      expect(controller.remainingDice, [3, 2]);
      expect(controller.canUndo, isFalse);
    });

    test('undoes a bear-off move and restores borne-off checker and die', () {
      final pts = List<int>.filled(24, 0);
      pts[2] = 2; // White point 3
      final controller = BackgammonGameController(
        initialBoard: BoardState(points: pts, whiteBorneOff: 13),
      );

      controller.rollDice(die1: 3, die2: 1);
      final bearOffMove = controller.legalMoves
          .firstWhere((m) => m.from == 2 && m.isBearOff && m.dieUsed == 3);
      expect(controller.playMove(bearOffMove), isTrue);

      expect(controller.board.whiteBorneOff, 14);
      expect(controller.board.points[2], 1);
      expect(controller.remainingDice, [1]);

      final undone = controller.undoLastMove();
      expect(undone, bearOffMove);
      expect(controller.board.whiteBorneOff, 13);
      expect(controller.board.points[2], 2);
      expect(controller.remainingDice, [3, 1]);
    });

    test('supports multi-step undo one-by-one on doubles before turn ends', () {
      final controller = BackgammonGameController();
      controller.rollDice(die1: 3, die2: 3);

      final initialPoints = List<int>.from(controller.board.points);

      // Play 3 of the 4 double moves.
      for (int i = 0; i < 3; i++) {
        expect(controller.playMove(controller.legalMoves.first), isTrue);
      }
      expect(controller.undoCount, 3);
      expect(controller.remainingDice, [3]);

      // Undo all 3 moves one by one.
      expect(controller.undoLastMove(), isNotNull);
      expect(controller.undoCount, 2);
      expect(controller.remainingDice, [3, 3]);

      expect(controller.undoLastMove(), isNotNull);
      expect(controller.undoCount, 1);
      expect(controller.remainingDice, [3, 3, 3]);

      expect(controller.undoLastMove(), isNotNull);
      expect(controller.undoCount, 0);
      expect(controller.canUndo, isFalse);
      expect(controller.remainingDice, [3, 3, 3, 3]);
      expect(controller.board.points, initialPoints);
    });

    test('can undo BOTH moves even after completing the 2nd (final) move of the turn', () {
      final controller = BackgammonGameController();
      final initialPoints = List<int>.from(controller.board.points);

      controller.rollDice(die1: 3, die2: 5);
      // Play 1st move
      expect(controller.playMove(controller.legalMoves.first), isTrue);
      expect(controller.phase, GamePhase.moving);
      expect(controller.undoCount, 1);

      // Play 2nd (final) move -> turn finishes and waits for confirm or opponent roll
      expect(controller.playMove(controller.legalMoves.first), isTrue);
      expect(controller.phase, GamePhase.waitingForRoll);
      expect(controller.currentPlayer, Player.black);
      expect(controller.canUndo, isTrue);
      expect(controller.canConfirmTurn, isTrue);
      expect(controller.undoCount, 2);

      // Undo 2nd move -> returns turn to White in moving phase with 1 die remaining
      expect(controller.undoLastMove(), isNotNull);
      expect(controller.currentPlayer, Player.white);
      expect(controller.phase, GamePhase.moving);
      expect(controller.remainingDice, hasLength(1));
      expect(controller.undoCount, 1);

      // Undo 1st move -> restores exact starting board and both dice
      expect(controller.undoLastMove(), isNotNull);
      expect(controller.currentPlayer, Player.white);
      expect(controller.phase, GamePhase.moving);
      expect(controller.remainingDice, [3, 5]);
      expect(controller.board.points, initialPoints);
      expect(controller.canUndo, isFalse);
    });

    test('turn is finalized when confirmTurn is called or next player rolls dice', () {
      final controller = BackgammonGameController();
      controller.rollDice(die1: 2, die2: 4);
      expect(controller.playMove(controller.legalMoves.first), isTrue);
      expect(controller.playMove(controller.legalMoves.first), isTrue);

      expect(controller.canConfirmTurn, isTrue);
      expect(controller.canUndo, isTrue);

      // Confirming turn locks undo immediately
      controller.confirmTurn();
      expect(controller.canConfirmTurn, isFalse);
      expect(controller.canUndo, isFalse);

      // Next player plays both moves, then next player rolling also locks undo
      controller.rollDice(die1: 1, die2: 3);
      expect(controller.playMove(controller.legalMoves.first), isTrue);
      expect(controller.playMove(controller.legalMoves.first), isTrue);
      expect(controller.canUndo, isTrue);

      controller.rollDice(die1: 5, die2: 6);
      expect(controller.canUndo, isFalse);
      expect(controller.currentPlayer, Player.white);
    });
  });
}
