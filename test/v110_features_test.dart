import 'package:flutter_test/flutter_test.dart';
import 'package:persian_backgammon/core/sound/sound_service.dart';
import 'package:persian_backgammon/core/storage/prefs_service.dart';
import 'package:persian_backgammon/games/takht_e_jamshid/engine/engine.dart';

void main() {
  group('v1.1.0 Opening Single-Die Roll (قرعه تک‌تاس)', () {
    test('Starts in openingRoll when requireOpeningRoll is true', () {
      final game = BackgammonGameController(requireOpeningRoll: true);
      expect(game.phase, GamePhase.openingRoll);
      expect(game.rolledDice, isEmpty);
      expect(game.lastOpeningRoll, isNull);
    });

    test('Tie in opening roll keeps phase in openingRoll for re-roll', () {
      final game = BackgammonGameController(requireOpeningRoll: true);
      final tie = game.rollOpeningDice(whiteDie: 4, blackDie: 4);

      expect(tie.isTie, isTrue);
      expect(tie.starter, isNull);
      expect(game.phase, GamePhase.openingRoll);
      expect(game.rolledDice, [4, 4]);
      expect(game.remainingDice, isEmpty);
    });

    test('Higher white die starts White immediately using both opening dice',
        () {
      final game = BackgammonGameController(requireOpeningRoll: true);
      final res = game.rollOpeningDice(whiteDie: 6, blackDie: 2);

      expect(res.isTie, isFalse);
      expect(res.starter, Player.white);
      expect(game.currentPlayer, Player.white);
      expect(game.phase, GamePhase.moving);
      expect(game.rolledDice, [6, 2]);
      expect(game.remainingDice, [6, 2]);
      expect(game.legalMoves, isNotEmpty);
    });

    test('Higher black die starts Black immediately using both opening dice',
        () {
      final game = BackgammonGameController(requireOpeningRoll: true);
      final res = game.rollOpeningDice(whiteDie: 1, blackDie: 5);

      expect(res.isTie, isFalse);
      expect(res.starter, Player.black);
      expect(game.currentPlayer, Player.black);
      expect(game.phase, GamePhase.moving);
      expect(game.rolledDice, [1, 5]);
      expect(game.remainingDice, [1, 5]);
      expect(game.legalMoves, isNotEmpty);
    });
  });

  group('v1.1.0 State Serialization & PrefsService Persistence', () {
    tearDown(() async {
      await PrefsService.instance.clearSavedGameSession();
      await PrefsService.instance.saveIsMuted(false);
      SoundService.instance.setMuted(false, persist: false);
    });

    test('BoardState, GameController, and MatchController JSON round-trip', () {
      final game = BackgammonGameController(requireOpeningRoll: true);
      game.rollOpeningDice(whiteDie: 3, blackDie: 5); // Black starts
      final move = game.legalMoves.first;
      expect(game.playMove(move), isTrue);

      final match = MatchController(
        whiteName: 'فرهاد',
        blackName: 'شیرین',
        targetScore: 7,
      );
      match.recordRound(
        const GameResult(winner: Player.black, winType: WinType.gammon),
      );

      final restoredGame = BackgammonGameController.fromJson(game.toJson());
      expect(restoredGame.board.points, game.board.points);
      expect(restoredGame.board.whiteBar, game.board.whiteBar);
      expect(restoredGame.board.blackBar, game.board.blackBar);
      expect(restoredGame.board.whiteBorneOff, game.board.whiteBorneOff);
      expect(restoredGame.board.blackBorneOff, game.board.blackBorneOff);
      expect(restoredGame.currentPlayer, game.currentPlayer);
      expect(restoredGame.phase, game.phase);
      expect(restoredGame.rolledDice, game.rolledDice);
      expect(restoredGame.remainingDice, game.remainingDice);
      expect(restoredGame.lastOpeningRoll?.whiteDie, 3);
      expect(restoredGame.lastOpeningRoll?.blackDie, 5);

      final restoredMatch = MatchController.fromJson(match.toJson());
      expect(restoredMatch.whiteName, 'فرهاد');
      expect(restoredMatch.blackName, 'شیرین');
      expect(restoredMatch.targetScore, 7);
      expect(restoredMatch.blackScore, 2);
      expect(restoredMatch.rounds.length, 1);
      expect(restoredMatch.rounds.first.winType, WinType.gammon);
    });

    test('PrefsService saves, restores, and clears unfinished game session',
        () async {
      final game = BackgammonGameController();
      game.rollDice(die1: 6, die2: 3);
      final match = MatchController(
        whiteName: 'زال',
        blackName: 'رودابه',
        targetScore: 5,
      );
      match.recordRound(
        const GameResult(winner: Player.white, winType: WinType.normal),
      );

      await PrefsService.instance.saveGameSession(game, match);
      final loaded = await PrefsService.instance.loadGameSession();

      expect(loaded, isNotNull);
      expect(loaded!.game.board.points, game.board.points);
      expect(loaded.game.board.whiteBar, game.board.whiteBar);
      expect(loaded.game.board.blackBar, game.board.blackBar);
      expect(loaded.game.board.whiteBorneOff, game.board.whiteBorneOff);
      expect(loaded.game.board.blackBorneOff, game.board.blackBorneOff);
      expect(loaded.game.rolledDice, [6, 3]);
      expect(loaded.game.remainingDice, [6, 3]);
      expect(loaded.match.whiteName, 'زال');
      expect(loaded.match.blackName, 'رودابه');
      expect(loaded.match.whiteScore, 1);

      await PrefsService.instance.clearSavedGameSession();
      final cleared = await PrefsService.instance.loadGameSession();
      expect(cleared, isNull);
    });

    test('isMuted persists via PrefsService and restores into SoundService',
        () async {
      SoundService.instance.setMuted(true);
      expect(await PrefsService.instance.loadIsMuted(), isTrue);

      // Simulate fresh app launch where in-memory flag starts false.
      SoundService.instance.setMuted(false, persist: false);
      expect(SoundService.instance.isMuted, isFalse);

      await SoundService.instance.restoreMuteState();
      expect(SoundService.instance.isMuted, isTrue);

      SoundService.instance.setMuted(false);
      expect(await PrefsService.instance.loadIsMuted(), isFalse);
    });
  });
}
