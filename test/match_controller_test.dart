import 'package:flutter_test/flutter_test.dart';
import 'package:persian_backgammon/games/takht_e_jamshid/engine/engine.dart';

void main() {
  group('MatchController', () {
    test('sanitizes empty player names to defaults and stores custom names', () {
      final match = MatchController(
        whiteName: '  علی  ',
        blackName: '   ',
        targetScore: 5,
      );

      expect(match.whiteName, 'علی');
      expect(match.blackName, MatchController.defaultBlackName);
      expect(match.targetScore, 5);
      expect(match.whiteScore, 0);
      expect(match.blackScore, 0);
      expect(match.isMatchOver, isFalse);
    });

    test('records rounds with exact points (normal=1, gammon=2, backgammon=3) and declares match winner', () {
      final match = MatchController(
        whiteName: 'آرش',
        blackName: 'سهراب',
        targetScore: 5,
      );

      final r1 = match.recordRound(
        const GameResult(winner: Player.white, winType: WinType.normal),
      );
      expect(r1.roundNumber, 1);
      expect(r1.pointsAwarded, 1);
      expect(r1.whiteTotalAfter, 1);
      expect(r1.blackTotalAfter, 0);
      expect(match.matchWinner, isNull);

      final r2 = match.recordRound(
        const GameResult(winner: Player.black, winType: WinType.gammon),
      );
      expect(r2.roundNumber, 2);
      expect(r2.pointsAwarded, 2);
      expect(match.whiteScore, 1);
      expect(match.blackScore, 2);
      expect(match.isMatchOver, isFalse);

      // Backgammon gives +3 -> Black reaches 5/5 and wins the match!
      final r3 = match.recordRound(
        const GameResult(winner: Player.black, winType: WinType.backgammon),
      );
      expect(r3.roundNumber, 3);
      expect(r3.pointsAwarded, 3);
      expect(match.blackScore, 5);
      expect(match.isMatchOver, isTrue);
      expect(match.matchWinner, Player.black);
      expect(match.rounds, hasLength(3));
    });

    test('clearScores and startNewMatch reset scores and rounds properly', () {
      final match = MatchController(
        whiteName: 'سارا',
        blackName: 'نگار',
        targetScore: 3,
      );

      match.recordRound(
        const GameResult(winner: Player.white, winType: WinType.backgammon),
      );
      expect(match.isMatchOver, isTrue);
      expect(match.matchWinner, Player.white);

      match.clearScores();
      expect(match.whiteScore, 0);
      expect(match.blackScore, 0);
      expect(match.rounds, isEmpty);
      expect(match.isMatchOver, isFalse);
      expect(match.whiteName, 'سارا');
      expect(match.targetScore, 3);

      match.startNewMatch(whiteName: 'مریم', targetScore: 7);
      expect(match.whiteName, 'مریم');
      expect(match.blackName, 'نگار');
      expect(match.targetScore, 7);
    });
  });
}
