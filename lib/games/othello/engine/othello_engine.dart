import 'dart:convert';
import 'dart:math';

const int othelloSize = 8;

enum OthelloPlayer {
  black, // Moves first
  white;

  OthelloPlayer get opponent =>
      this == OthelloPlayer.black ? OthelloPlayer.white : OthelloPlayer.black;
}

enum OthelloDifficulty {
  easy('easy', 'ساده', 'Easy'),
  medium('medium', 'متوسط', 'Medium'),
  hard('hard', 'سخت', 'Hard');

  const OthelloDifficulty(this.storageKey, this.labelFa, this.labelEn);
  final String storageKey;
  final String labelFa;
  final String labelEn;

  static OthelloDifficulty fromStorageKey(String? raw) {
    for (final d in values) {
      if (d.storageKey == raw) return d;
    }
    return OthelloDifficulty.medium;
  }
}

class OthelloCell {
  const OthelloCell(this.row, this.col);
  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      other is OthelloCell && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);
}

class OthelloMoveOutcome {
  const OthelloMoveOutcome({
    required this.player,
    required this.row,
    required this.col,
    required this.flippedCells,
    required this.opponentSkipped,
    required this.isGameOver,
  });

  final OthelloPlayer player;
  final int row;
  final int col;
  final List<OthelloCell> flippedCells;
  final bool opponentSkipped;
  final bool isGameOver;
}

/// Pure Dart controller for 8×8 Othello / Reversi.
class OthelloController {
  OthelloController({
    this.vsAi = true,
    this.difficulty = OthelloDifficulty.medium,
  }) : _grid = _createInitialGrid();

  factory OthelloController.fromJson(Map<String, dynamic> json) {
    final ctrl = OthelloController(
      vsAi: (json['vsAi'] as bool?) ?? true,
      difficulty: OthelloDifficulty.fromStorageKey(json['difficulty'] as String?),
    );
    final boardRaw = json['board'];
    if (boardRaw is! List || boardRaw.length != othelloSize) {
      throw const FormatException('Othello board must be 8x8');
    }
    for (var r = 0; r < othelloSize; r++) {
      final row = boardRaw[r];
      if (row is! List || row.length != othelloSize) {
        throw const FormatException('Othello row must have length 8');
      }
      for (var c = 0; c < othelloSize; c++) {
        final v = row[c];
        if (v is! String || (v != 'b' && v != 'w' && v != '')) {
          throw const FormatException('Invalid Othello cell value');
        }
        ctrl._grid[r][c] = v == 'b'
            ? OthelloPlayer.black
            : (v == 'w' ? OthelloPlayer.white : null);
      }
    }
    if (json['currentPlayer'] is String) {
      ctrl._currentPlayer =
          OthelloPlayer.values.byName(json['currentPlayer'] as String);
    }
    ctrl._isGameOver = (json['isGameOver'] as bool?) ?? false;
    ctrl._lastSkippedPlayer = json['lastSkippedPlayer'] is String
        ? OthelloPlayer.values.byName(json['lastSkippedPlayer'] as String)
        : null;
    return ctrl;
  }

  static OthelloController? tryDecodeJson(String? raw) {
    if (raw == null || raw.trim().isEmpty || raw.length > 16384) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final ctrl = OthelloController.fromJson(decoded);
      if (ctrl.isGameOver) return null;
      return ctrl;
    } catch (_) {
      return null;
    }
  }

  static List<List<OthelloPlayer?>> _createInitialGrid() {
    final grid = List.generate(
      othelloSize,
      (_) => List<OthelloPlayer?>.filled(othelloSize, null),
    );
    grid[3][3] = OthelloPlayer.white;
    grid[3][4] = OthelloPlayer.black;
    grid[4][3] = OthelloPlayer.black;
    grid[4][4] = OthelloPlayer.white;
    return grid;
  }

  static const _dirs = [
    (-1, -1), (-1, 0), (-1, 1),
    (0, -1),           (0, 1),
    (1, -1),  (1, 0),  (1, 1),
  ];

  final bool vsAi;
  final OthelloDifficulty difficulty;
  final List<List<OthelloPlayer?>> _grid;

  OthelloPlayer _currentPlayer = OthelloPlayer.black;
  bool _isGameOver = false;
  OthelloPlayer? _lastSkippedPlayer;

  OthelloPlayer get currentPlayer => _currentPlayer;
  bool get isGameOver => _isGameOver;
  OthelloPlayer? get lastSkippedPlayer => _lastSkippedPlayer;

  OthelloPlayer? cellAt(int row, int col) => _grid[row][col];

  int get blackCount => countOf(OthelloPlayer.black);
  int get whiteCount => countOf(OthelloPlayer.white);

  int countOf(OthelloPlayer player) {
    var count = 0;
    for (var r = 0; r < othelloSize; r++) {
      for (var c = 0; c < othelloSize; c++) {
        if (_grid[r][c] == player) count++;
      }
    }
    return count;
  }

  OthelloPlayer? get winner {
    if (!_isGameOver) return null;
    final b = blackCount;
    final w = whiteCount;
    if (b == w) return null; // draw
    return b > w ? OthelloPlayer.black : OthelloPlayer.white;
  }

  List<List<OthelloPlayer?>> cloneGrid() => [
        for (final row in _grid) List<OthelloPlayer?>.from(row),
      ];

  /// Computes all discs flipped if [player] places at `(row, col)`.
  static List<OthelloCell> flipsFor(
    List<List<OthelloPlayer?>> grid,
    OthelloPlayer player,
    int row,
    int col,
  ) {
    if (row < 0 || row >= othelloSize || col < 0 || col >= othelloSize) {
      return const [];
    }
    if (grid[row][col] != null) return const [];

    final opp = player.opponent;
    final totalFlips = <OthelloCell>[];

    for (final (dr, dc) in _dirs) {
      final line = <OthelloCell>[];
      var r = row + dr;
      var c = col + dc;
      while (r >= 0 && r < othelloSize && c >= 0 && c < othelloSize && grid[r][c] == opp) {
        line.add(OthelloCell(r, c));
        r += dr;
        c += dc;
      }
      if (line.isNotEmpty &&
          r >= 0 &&
          r < othelloSize &&
          c >= 0 &&
          c < othelloSize &&
          grid[r][c] == player) {
        totalFlips.addAll(line);
      }
    }
    return totalFlips;
  }

  /// Map of every legal move for [player] to the list of discs it would flip.
  static Map<OthelloCell, List<OthelloCell>> legalMovesMap(
    List<List<OthelloPlayer?>> grid,
    OthelloPlayer player,
  ) {
    final map = <OthelloCell, List<OthelloCell>>{};
    for (var r = 0; r < othelloSize; r++) {
      for (var c = 0; c < othelloSize; c++) {
        final flips = flipsFor(grid, player, r, c);
        if (flips.isNotEmpty) {
          map[OthelloCell(r, c)] = flips;
        }
      }
    }
    return map;
  }

  Map<OthelloCell, List<OthelloCell>> get currentLegalMoves =>
      _isGameOver ? const {} : legalMovesMap(_grid, _currentPlayer);

  /// Plays a disc at `(row, col)` for [currentPlayer]. Automatically handles
  /// opponent turn-skipping and game-over detection.
  OthelloMoveOutcome? playMove(int row, int col) {
    if (_isGameOver) return null;
    final flips = flipsFor(_grid, _currentPlayer, row, col);
    if (flips.isEmpty) return null;

    final actor = _currentPlayer;
    _grid[row][col] = actor;
    for (final cell in flips) {
      _grid[cell.row][cell.col] = actor;
    }

    _lastSkippedPlayer = null;
    final opp = actor.opponent;
    final oppMoves = legalMovesMap(_grid, opp);
    var opponentSkipped = false;

    if (oppMoves.isNotEmpty) {
      _currentPlayer = opp;
    } else {
      final myNextMoves = legalMovesMap(_grid, actor);
      if (myNextMoves.isNotEmpty) {
        opponentSkipped = true;
        _lastSkippedPlayer = opp;
        _currentPlayer = actor;
      } else {
        _isGameOver = true;
      }
    }

    return OthelloMoveOutcome(
      player: actor,
      row: row,
      col: col,
      flippedCells: flips,
      opponentSkipped: opponentSkipped,
      isGameOver: _isGameOver,
    );
  }

  /// Replaces the board directly (used by targeted unit tests).
  void loadBoardForTest(
    List<List<OthelloPlayer?>> grid,
    OthelloPlayer nextPlayer,
  ) {
    for (var r = 0; r < othelloSize; r++) {
      for (var c = 0; c < othelloSize; c++) {
        _grid[r][c] = grid[r][c];
      }
    }
    _currentPlayer = nextPlayer;
    _isGameOver = legalMovesMap(_grid, nextPlayer).isEmpty &&
        legalMovesMap(_grid, nextPlayer.opponent).isEmpty;
    _lastSkippedPlayer = null;
  }

  void reset() {
    final fresh = _createInitialGrid();
    for (var r = 0; r < othelloSize; r++) {
      for (var c = 0; c < othelloSize; c++) {
        _grid[r][c] = fresh[r][c];
      }
    }
    _currentPlayer = OthelloPlayer.black;
    _isGameOver = false;
    _lastSkippedPlayer = null;
  }

  Map<String, dynamic> toJson() => {
        'vsAi': vsAi,
        'difficulty': difficulty.storageKey,
        'currentPlayer': _currentPlayer.name,
        'isGameOver': _isGameOver,
        if (_lastSkippedPlayer != null)
          'lastSkippedPlayer': _lastSkippedPlayer!.name,
        'board': [
          for (var r = 0; r < othelloSize; r++)
            [
              for (var c = 0; c < othelloSize; c++)
                _grid[r][c] == OthelloPlayer.black
                    ? 'b'
                    : (_grid[r][c] == OthelloPlayer.white ? 'w' : ''),
            ],
        ],
      };

  String encodeJson() => jsonEncode(toJson());
}

/// Positional, corner, and mobility-weighted AI for Othello / Reversi.
class OthelloAi {
  const OthelloAi._();

  static const List<List<int>> _weights = [
    [120, -25, 20,  5,  5, 20, -25, 120],
    [-25, -45, -5, -5, -5, -5, -45, -25],
    [ 20,  -5, 15,  3,  3, 15,  -5,  20],
    [  5,  -5,  3,  3,  3,  3,  -5,   5],
    [  5,  -5,  3,  3,  3,  3,  -5,   5],
    [ 20,  -5, 15,  3,  3, 15,  -5,  20],
    [-25, -45, -5, -5, -5, -5, -45, -25],
    [120, -25, 20,  5,  5, 20, -25, 120],
  ];

  static OthelloCell chooseMove(
    OthelloController game, {
    OthelloDifficulty? difficulty,
    Random? random,
  }) {
    final diff = difficulty ?? game.difficulty;
    final moves = game.currentLegalMoves;
    assert(moves.isNotEmpty);
    if (moves.length == 1) return moves.keys.first;

    final rng = random ?? Random();
    final me = game.currentPlayer;

    if (diff == OthelloDifficulty.easy) {
      final list = moves.keys.toList();
      return list[rng.nextInt(list.length)];
    }

    OthelloCell bestMove = moves.keys.first;
    double bestScore = double.negativeInfinity;
    final baseGrid = game.cloneGrid();

    for (final entry in moves.entries) {
      final move = entry.key;
      final flips = entry.value;
      double score;

      if (diff == OthelloDifficulty.medium) {
        score = _weights[move.row][move.col] * 0.7 + flips.length * 4.0;
      } else {
        // Hard: apply move, score position + opponent mobility penalty (1-ply lookahead).
        final sim = [for (final r in baseGrid) List<OthelloPlayer?>.from(r)];
        sim[move.row][move.col] = me;
        for (final f in flips) {
          sim[f.row][f.col] = me;
        }
        final oppMoves = OthelloController.legalMovesMap(sim, me.opponent);
        final myNextMoves = OthelloController.legalMovesMap(sim, me);

        double posScore = 0;
        for (var r = 0; r < othelloSize; r++) {
          for (var c = 0; c < othelloSize; c++) {
            final v = sim[r][c];
            if (v == me) posScore += _weights[r][c];
            if (v == me.opponent) posScore -= _weights[r][c];
          }
        }
        // Penalize giving opponent corner access
        var oppCornerThreat = 0.0;
        for (final om in oppMoves.keys) {
          if ((om.row == 0 || om.row == 7) && (om.col == 0 || om.col == 7)) {
            oppCornerThreat += 180.0;
          }
        }
        final mobility = (myNextMoves.length - oppMoves.length) * 6.5;
        score = posScore + mobility - oppCornerThreat;
      }

      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
    }

    return bestMove;
  }
}
