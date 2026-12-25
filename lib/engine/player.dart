/// Represents the two players in Persian Backgammon.
enum Player {
  white,
  black,
}

extension PlayerX on Player {
  Player get opponent => this == Player.white ? Player.black : Player.white;

  /// +1 for white checkers, -1 for black checkers on board points.
  int get sign => this == Player.white ? 1 : -1;
}
