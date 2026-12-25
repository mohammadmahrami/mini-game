/// Special index representing the bar (source of re-entry moves).
const int barIndex = -1;

/// Special index representing bearing off (destination of bear-off moves).
const int bearOffIndex = 24;

/// A single-die atomic move in Backgammon.
class BackgammonMove {
  const BackgammonMove({
    required this.from,
    required this.to,
    required this.dieUsed,
    this.isHit = false,
  });

  /// Source point index `0..23`, or [barIndex] (`-1`) when entering from bar.
  final int from;

  /// Destination point index `0..23`, or [bearOffIndex] (`24`) when bearing off.
  final int to;

  /// The die value (`1..6`) consumed by this move.
  final int dieUsed;

  /// Whether this move hits an opponent's blot (single checker).
  final bool isHit;

  bool get isEnterFromBar => from == barIndex;
  bool get isBearOff => to == bearOffIndex;

  Map<String, dynamic> toJson() => {
        'from': from,
        'to': to,
        'dieUsed': dieUsed,
        'isHit': isHit,
      };

  factory BackgammonMove.fromJson(Map<String, dynamic> json) {
    return BackgammonMove(
      from: (json['from'] as num).toInt(),
      to: (json['to'] as num).toInt(),
      dieUsed: (json['dieUsed'] as num).toInt(),
      isHit: (json['isHit'] as bool?) ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BackgammonMove &&
          runtimeType == other.runtimeType &&
          from == other.from &&
          to == other.to &&
          dieUsed == other.dieUsed &&
          isHit == other.isHit;

  @override
  int get hashCode => Object.hash(from, to, dieUsed, isHit);

  @override
  String toString() =>
      'BackgammonMove(from: $from, to: $to, die: $dieUsed, hit: $isHit)';
}
