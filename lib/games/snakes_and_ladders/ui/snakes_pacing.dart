import '../engine/snakes_engine.dart';

/// Tuned human-readable animation & turn pacing constants for Snakes & Ladders.
class SnakesPacing {
  const SnakesPacing._();

  /// Pause before an AI player initiates its dice roll (~800–1000ms).
  static const Duration aiPreRollDelay = Duration(milliseconds: 900);

  /// Duration of the visual dice tumble animation (~600–750ms).
  static const Duration diceRollDuration = Duration(milliseconds: 660);

  /// Interval between tumbling die face frames during a roll.
  static const Duration diceFrameInterval = Duration(milliseconds: 85);

  /// Pause after the die lands so players clearly read the number (~350–450ms).
  static const Duration postRollPause = Duration(milliseconds: 400);

  /// Duration of each single-square token hop (~220–280ms per step).
  static const Duration stepDuration = Duration(milliseconds: 250);

  /// Pause when landing on a snake head or ladder base (~350–450ms).
  static const Duration linkPreSlidePause = Duration(milliseconds: 400);

  /// Smooth glide duration along a snake curve or ladder rail (~550–700ms).
  static const Duration linkSlideDuration = Duration(milliseconds: 620);

  /// Highlighted board shift duration in Challenge Mode (~450–600ms).
  static const Duration challengeShiftDuration = Duration(milliseconds: 520);
}

/// Describes an active smooth glide of a token along a snake or ladder path.
class SnakesLinkGlide {
  const SnakesLinkGlide({
    required this.playerId,
    required this.link,
    required this.snakeWaveSign,
    required this.progress,
  });

  final int playerId;
  final BoardLink link;
  final double snakeWaveSign;
  final double progress;
}
