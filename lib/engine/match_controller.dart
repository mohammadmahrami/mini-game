import 'player.dart';
import 'win_type.dart';

/// Standard point values in Persian Backgammon.
int pointsForWinType(WinType winType) {
  switch (winType) {
    case WinType.normal:
      return 1;
    case WinType.gammon:
      return 2;
    case WinType.backgammon:
      return 3;
  }
}

/// Immutable record of a single completed round in a match.
class RoundRecord {
  const RoundRecord({
    required this.roundNumber,
    required this.winner,
    required this.winType,
    required this.pointsAwarded,
    required this.whiteTotalAfter,
    required this.blackTotalAfter,
  });

  final int roundNumber;
  final Player winner;
  final WinType winType;
  final int pointsAwarded;
  final int whiteTotalAfter;
  final int blackTotalAfter;
}

/// Pure Dart match state manager tracking player names, target score (e.g. 3/5/7),
/// round history, cumulative scores, and overall match victory.
class MatchController {
  MatchController({
    String whiteName = defaultWhiteName,
    String blackName = defaultBlackName,
    int targetScore = 5,
  })  : _whiteName = _sanitizeName(whiteName, defaultWhiteName),
        _blackName = _sanitizeName(blackName, defaultBlackName),
        _targetScore = targetScore > 0 ? targetScore : 5;

  static const String defaultWhiteName = 'سفید';
  static const String defaultBlackName = 'مشکی';
  static const List<int> availableTargets = [3, 5, 7];

  String _whiteName;
  String _blackName;
  int _targetScore;
  int _whiteScore = 0;
  int _blackScore = 0;
  final List<RoundRecord> _rounds = [];

  String get whiteName => _whiteName;
  String get blackName => _blackName;
  int get targetScore => _targetScore;
  int get whiteScore => _whiteScore;
  int get blackScore => _blackScore;
  List<RoundRecord> get rounds => List.unmodifiable(_rounds);

  String nameOf(Player player) =>
      player == Player.white ? _whiteName : _blackName;

  int scoreOf(Player player) =>
      player == Player.white ? _whiteScore : _blackScore;

  /// Winner of the overall match once a player reaches [targetScore], or `null`.
  Player? get matchWinner {
    if (_whiteScore >= _targetScore) return Player.white;
    if (_blackScore >= _targetScore) return Player.black;
    return null;
  }

  bool get isMatchOver => matchWinner != null;

  /// Records a completed round, awards 1/2/3 points, and appends to [rounds].
  RoundRecord recordRound(GameResult result) {
    final pts = pointsForWinType(result.winType);
    if (result.winner == Player.white) {
      _whiteScore += pts;
    } else {
      _blackScore += pts;
    }

    final record = RoundRecord(
      roundNumber: _rounds.length + 1,
      winner: result.winner,
      winType: result.winType,
      pointsAwarded: pts,
      whiteTotalAfter: _whiteScore,
      blackTotalAfter: _blackScore,
    );
    _rounds.add(record);
    return record;
  }

  /// Clears all scores and round history without changing names or target.
  void clearScores() {
    _whiteScore = 0;
    _blackScore = 0;
    _rounds.clear();
  }

  /// Starts a fresh match with optional updated player names and target score.
  void startNewMatch({
    String? whiteName,
    String? blackName,
    int? targetScore,
  }) {
    if (whiteName != null) {
      _whiteName = _sanitizeName(whiteName, defaultWhiteName);
    }
    if (blackName != null) {
      _blackName = _sanitizeName(blackName, defaultBlackName);
    }
    if (targetScore != null && targetScore > 0) {
      _targetScore = targetScore;
    }
    clearScores();
  }

  static String _sanitizeName(String raw, String fallback) {
    final trimmed = raw.trim();
    return trimmed.isEmpty ? fallback : trimmed;
  }
}
