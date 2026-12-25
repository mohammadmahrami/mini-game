import 'player.dart';

/// Immutable representation of a Persian Backgammon board.
///
/// Points are indexed `0..23` (corresponding to Points 1..24):
/// - Positive values represent White checkers (`+1..+15`).
/// - Negative values represent Black checkers (`-1..-15`).
class BoardState {
  BoardState({
    required List<int> points,
    this.whiteBar = 0,
    this.blackBar = 0,
    this.whiteBorneOff = 0,
    this.blackBorneOff = 0,
  })  : assert(points.length == 24, 'Board must have exactly 24 points'),
        points = List<int>.unmodifiable(points);

  /// Standard starting setup for Persian / International Backgammon.
  factory BoardState.initial() {
    final pts = List<int>.filled(24, 0);
    // White checkers (15 total), moving 23 -> 0 (home 0..5)
    pts[23] = 2; // Point 24
    pts[12] = 5; // Point 13
    pts[7] = 3; // Point 8
    pts[5] = 5; // Point 6

    // Black checkers (15 total), moving 0 -> 23 (home 18..23)
    pts[0] = -2; // Point 1
    pts[11] = -5; // Point 12
    pts[16] = -3; // Point 17
    pts[18] = -5; // Point 19

    return BoardState(points: pts);
  }

  /// Empty board useful for unit tests and custom scenarios.
  factory BoardState.empty() => BoardState(points: List<int>.filled(24, 0));

  factory BoardState.fromJson(Map<String, dynamic> json) {
    final rawPoints = (json['points'] as List<dynamic>).cast<num>();
    return BoardState(
      points: rawPoints.map((n) => n.toInt()).toList(growable: false),
      whiteBar: (json['whiteBar'] as num?)?.toInt() ?? 0,
      blackBar: (json['blackBar'] as num?)?.toInt() ?? 0,
      whiteBorneOff: (json['whiteBorneOff'] as num?)?.toInt() ?? 0,
      blackBorneOff: (json['blackBorneOff'] as num?)?.toInt() ?? 0,
    );
  }

  final List<int> points;
  final int whiteBar;
  final int blackBar;
  final int whiteBorneOff;
  final int blackBorneOff;

  Map<String, dynamic> toJson() => {
        'points': points,
        'whiteBar': whiteBar,
        'blackBar': blackBar,
        'whiteBorneOff': whiteBorneOff,
        'blackBorneOff': blackBorneOff,
      };

  int barCount(Player player) =>
      player == Player.white ? whiteBar : blackBar;

  int borneOffCount(Player player) =>
      player == Player.white ? whiteBorneOff : blackBorneOff;

  int countAt(int pointIndex, Player player) {
    final val = points[pointIndex];
    if (player == Player.white) {
      return val > 0 ? val : 0;
    }
    return val < 0 ? -val : 0;
  }

  int opponentCountAt(int pointIndex, Player player) =>
      countAt(pointIndex, player.opponent);

  bool isBlockedFor(int pointIndex, Player player) =>
      opponentCountAt(pointIndex, player) >= 2;

  bool hasBlotOfOpponent(int pointIndex, Player player) =>
      opponentCountAt(pointIndex, player) == 1;

  bool hasCheckerInHomeOf(Player checkerOwner, Player homeOwner) {
    final start = homeOwner == Player.white ? 0 : 18;
    final end = homeOwner == Player.white ? 5 : 23;
    for (int i = start; i <= end; i++) {
      if (countAt(i, checkerOwner) > 0) return true;
    }
    return false;
  }

  int totalCheckers(Player player) {
    var total = barCount(player) + borneOffCount(player);
    for (int i = 0; i < 24; i++) {
      total += countAt(i, player);
    }
    return total;
  }

  BoardState copyWith({
    List<int>? points,
    int? whiteBar,
    int? blackBar,
    int? whiteBorneOff,
    int? blackBorneOff,
  }) {
    return BoardState(
      points: points ?? this.points,
      whiteBar: whiteBar ?? this.whiteBar,
      blackBar: blackBar ?? this.blackBar,
      whiteBorneOff: whiteBorneOff ?? this.whiteBorneOff,
      blackBorneOff: blackBorneOff ?? this.blackBorneOff,
    );
  }
}
