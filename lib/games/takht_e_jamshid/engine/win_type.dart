import 'player.dart';

/// Victory classification in Persian Backgammon.
/// - [normal]: برد عادی (loser bore off at least 1 checker)
/// - [gammon]: مارس (loser bore off 0 checkers, none on bar or in winner's home)
/// - [backgammon]: سگ‌مارس (loser bore off 0 checkers and still has checker on bar or in winner's home)
enum WinType {
  normal,
  gammon,
  backgammon,
}

class GameResult {
  const GameResult({
    required this.winner,
    required this.winType,
  });

  final Player winner;
  final WinType winType;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameResult &&
          runtimeType == other.runtimeType &&
          winner == other.winner &&
          winType == other.winType;

  @override
  int get hashCode => Object.hash(winner, winType);

  @override
  String toString() => 'GameResult(winner: $winner, winType: $winType)';
}
