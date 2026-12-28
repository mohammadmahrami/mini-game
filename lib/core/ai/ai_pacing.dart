import 'dart:math';

/// Shared human-like AI thinking delay helper for all Mini Game titles.
///
/// Delays are intentionally slightly slower than instant/robotic timers and
/// include natural random variance so AI opponents feel thoughtful and organic.
class AiPacing {
  const AiPacing._();

  static final Random _defaultRng = Random();

  static Duration _between(int minMs, int maxMs, Random? random) {
    final rng = random ?? _defaultRng;
    if (maxMs <= minMs) return Duration(milliseconds: minMs);
    return Duration(milliseconds: minMs + rng.nextInt(maxMs - minMs + 1));
  }

  /// Human-like Chess AI think time, scaled by difficulty and position tension.
  ///
  /// - Easy: ~1.25s – 1.95s
  /// - Medium: ~1.55s – 2.55s
  /// - Hard: ~1.90s – 3.10s
  /// Slightly quicker in the first few opening moves, slightly slower when in
  /// check or facing tactical complexity (captures / high piece density).
  static Duration chessThinkDelay({
    required String difficultyKey,
    bool inCheck = false,
    bool isOpening = false,
    int legalMoveCount = 20,
    Random? random,
  }) {
    int minMs;
    int maxMs;
    switch (difficultyKey) {
      case 'easy':
        minMs = 1250;
        maxMs = 1950;
        break;
      case 'hard':
        minMs = 1900;
        maxMs = 3100;
        break;
      default:
        minMs = 1550;
        maxMs = 2550;
        break;
    }

    if (isOpening) {
      minMs -= 220;
      maxMs -= 320;
    }
    if (inCheck) {
      minMs += 260;
      maxMs += 380;
    } else if (legalMoveCount >= 30) {
      minMs += 180;
      maxMs += 280;
    }

    return _between(minMs.clamp(950, 4200), maxMs.clamp(1200, 4800), random);
  }

  /// Backgammon (Takht-e Jamshid) opening die roll pause (~1.25s – 1.65s).
  static Duration backgammonOpeningRoll({Random? random}) =>
      _between(1250, 1650, random);

  /// Backgammon AI roll pause (~1.30s – 1.80s).
  static Duration backgammonRoll({Random? random}) =>
      _between(1300, 1800, random);

  /// Backgammon pause between sequential checker moves (~0.90s – 1.40s).
  static Duration backgammonMove({Random? random}) =>
      _between(900, 1400, random);

  /// Othello AI move pause (~1.25s – 2.15s).
  static Duration othelloMove({Random? random}) =>
      _between(1250, 2150, random);

  /// Connect Four AI drop pause (~1.20s – 2.05s).
  static Duration connectFourMove({Random? random}) =>
      _between(1200, 2050, random);

  /// Mensch AI roll pause (~1.20s – 1.70s).
  static Duration menschRoll({Random? random}) => _between(1200, 1700, random);

  /// Mensch AI pawn move pause (~0.90s – 1.40s).
  static Duration menschMove({Random? random}) => _between(900, 1400, random);

  /// Snakes & Ladders AI roll pause (~1.20s – 1.70s).
  static Duration snakesRoll({Random? random}) => _between(1200, 1700, random);
}
