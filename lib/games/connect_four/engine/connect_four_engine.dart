import 'dart:convert';
import 'dart:math';

const int c4Rows = 6;
const int c4Cols = 7;

enum C4Player {
  one, // Red
  two; // Yellow

  C4Player get opponent => this == C4Player.one ? C4Player.two : C4Player.one;
}

enum C4Difficulty {
  easy('easy', 'ساده', 'Easy'),
  medium('medium', 'متوسط', 'Medium'),
  hard('hard', 'سخت', 'Hard');

  const C4Difficulty(this.storageKey, this.labelFa, this.labelEn);
  final String storageKey;
  final String labelFa;
  final String labelEn;

  static C4Difficulty fromStorageKey(String? raw) {
    for (final d in values) {
      if (d.storageKey == raw) return d;
    }
    return C4Difficulty.medium;
  }
}

class C4Cell {
  const C4Cell(this.row, this.col);
  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      other is C4Cell && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);
}

class C4MoveRecord {
  const C4MoveRecord({
    required this.row,
    required this.col,
    required this.player,
  });

  factory C4MoveRecord.fromJson(Map<String, dynamic> json) => C4MoveRecord(
        row: (json['row'] as num).toInt(),
        col: (json['col'] as num).toInt(),
        player: C4Player.values.byName(json['player'] as String),
      );

  final int row;
  final int col;
  final C4Player player;

  Map<String, dynamic> toJson() => {
        'row': row,
        'col': col,
        'player': player.name,
      };
}

/// Pure Dart controller for Connect 4 (7×6 gravity grid).
class ConnectFourController {
  ConnectFourController({
    this.vsAi = true,
    this.difficulty = C4Difficulty.medium,
  }) : _grid = List.generate(
          c4Rows,
          (_) => List<C4Player?>.filled(c4Cols, null),
        );

  factory ConnectFourController.fromJson(Map<String, dynamic> json) {
    final ctrl = ConnectFourController(
      vsAi: (json['vsAi'] as bool?) ?? true,
      difficulty: C4Difficulty.fromStorageKey(json['difficulty'] as String?),
    );
    final movesRaw = json['history'];
    if (movesRaw is List) {
      if (movesRaw.length > c4Rows * c4Cols) {
        throw const FormatException('Connect 4 history exceeds board capacity');
      }
      for (final item in movesRaw) {
        if (item is Map<String, dynamic> && item['col'] is num) {
          final col = (item['col'] as num).toInt();
          if (col < 0 || col >= c4Cols) {
            throw const FormatException('Connect 4 column out of bounds');
          }
          ctrl.dropInColumn(col);
        }
      }
    }
    return ctrl;
  }

  static ConnectFourController? tryDecodeJson(String? raw) {
    if (raw == null || raw.trim().isEmpty || raw.length > 16384) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final ctrl = ConnectFourController.fromJson(decoded);
      if (ctrl.isGameOver) return null;
      return ctrl;
    } catch (_) {
      return null;
    }
  }

  final bool vsAi;
  final C4Difficulty difficulty;
  final List<List<C4Player?>> _grid;
  final List<C4MoveRecord> _history = [];

  C4Player _currentPlayer = C4Player.one;
  C4Player? _winner;
  bool _isDraw = false;
  List<C4Cell> _winningCells = const [];

  C4Player get currentPlayer => _currentPlayer;
  C4Player? get winner => _winner;
  bool get isDraw => _isDraw;
  bool get isGameOver => _winner != null || _isDraw;
  List<C4Cell> get winningCells => List.unmodifiable(_winningCells);
  List<C4MoveRecord> get history => List.unmodifiable(_history);
  bool get canUndo => _history.isNotEmpty && !isGameOver;

  C4Player? cellAt(int row, int col) => _grid[row][col];

  /// Returns a deep copy of the board grid for AI search.
  List<List<C4Player?>> cloneGrid() => [
        for (final row in _grid) List<C4Player?>.from(row),
      ];

  List<int> get legalColumns => [
        for (var c = 0; c < c4Cols; c++)
          if (_grid[0][c] == null) c,
      ];

  /// Drops a piece into [col] (0..6). Returns the landed [C4MoveRecord], or
  /// `null` if the column is full or game is already over.
  C4MoveRecord? dropInColumn(int col) {
    if (isGameOver || col < 0 || col >= c4Cols) return null;
    if (_grid[0][col] != null) return null;

    var targetRow = c4Rows - 1;
    while (targetRow >= 0 && _grid[targetRow][col] != null) {
      targetRow--;
    }

    final actor = _currentPlayer;
    _grid[targetRow][col] = actor;
    final record = C4MoveRecord(row: targetRow, col: col, player: actor);
    _history.add(record);

    final winLine = findWinningLine(_grid, targetRow, col, actor);
    if (winLine != null) {
      _winner = actor;
      _winningCells = winLine;
    } else if (legalColumns.isEmpty) {
      _isDraw = true;
    } else {
      _currentPlayer = actor.opponent;
    }
    return record;
  }

  /// Undoes the last move (or last 2 moves when playing vs AI so it returns
  /// cleanly to the human player's turn).
  bool undo({bool undoPairIfVsAi = true}) {
    if (_history.isEmpty) return false;
    final steps =
        (undoPairIfVsAi && vsAi && _currentPlayer == C4Player.one && _history.length >= 2)
            ? 2
            : 1;
    for (var i = 0; i < steps; i++) {
      if (_history.isEmpty) break;
      final last = _history.removeLast();
      _grid[last.row][last.col] = null;
      _currentPlayer = last.player;
    }
    _winner = null;
    _isDraw = false;
    _winningCells = const [];
    return true;
  }

  void reset() {
    for (var r = 0; r < c4Rows; r++) {
      for (var c = 0; c < c4Cols; c++) {
        _grid[r][c] = null;
      }
    }
    _history.clear();
    _currentPlayer = C4Player.one;
    _winner = null;
    _isDraw = false;
    _winningCells = const [];
  }

  static List<C4Cell>? findWinningLine(
    List<List<C4Player?>> grid,
    int row,
    int col,
    C4Player player,
  ) {
    const dirs = [
      (0, 1), // horizontal
      (1, 0), // vertical
      (1, 1), // diag down-right
      (1, -1), // diag down-left
    ];
    for (final (dr, dc) in dirs) {
      final line = <C4Cell>[C4Cell(row, col)];
      // forward
      for (var step = 1; step < 4; step++) {
        final r = row + dr * step;
        final c = col + dc * step;
        if (r < 0 || r >= c4Rows || c < 0 || c >= c4Cols || grid[r][c] != player) {
          break;
        }
        line.add(C4Cell(r, c));
      }
      // backward
      for (var step = 1; step < 4; step++) {
        final r = row - dr * step;
        final c = col - dc * step;
        if (r < 0 || r >= c4Rows || c < 0 || c >= c4Cols || grid[r][c] != player) {
          break;
        }
        line.insert(0, C4Cell(r, c));
      }
      if (line.length >= 4) {
        return line.take(4).toList();
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'vsAi': vsAi,
        'difficulty': difficulty.storageKey,
        'history': _history.map((m) => m.toJson()).toList(),
      };

  String encodeJson() => jsonEncode(toJson());
}

/// Minimax + alpha-beta pruning AI for Connect 4.
class ConnectFourAi {
  const ConnectFourAi._();

  static const List<int> _colOrder = [3, 2, 4, 1, 5, 0, 6];

  static int chooseColumn(
    ConnectFourController game, {
    C4Difficulty? difficulty,
    Random? random,
  }) {
    final diff = difficulty ?? game.difficulty;
    final legal = game.legalColumns;
    assert(legal.isNotEmpty);
    if (legal.length == 1) return legal.first;

    final rng = random ?? Random();
    final me = game.currentPlayer;
    final grid = game.cloneGrid();

    if (diff == C4Difficulty.easy) {
      // Take an immediate winning move if spotted, otherwise random legal.
      for (final c in legal) {
        final r = _dropRow(grid, c);
        if (r != -1) {
          grid[r][c] = me;
          final win = ConnectFourController.findWinningLine(grid, r, c, me);
          grid[r][c] = null;
          if (win != null) return c;
        }
      }
      return legal[rng.nextInt(legal.length)];
    }

    final depth = diff == C4Difficulty.hard ? 5 : 2;
    var bestCol = _colOrder.firstWhere(legal.contains);
    var bestScore = -10000000;

    for (final c in _colOrder) {
      if (!legal.contains(c)) continue;
      final r = _dropRow(grid, c);
      grid[r][c] = me;
      final win = ConnectFourController.findWinningLine(grid, r, c, me);
      final score = win != null
          ? 1000000 + depth
          : _minimax(
              grid,
              depth - 1,
              -10000000,
              10000000,
              false,
              me,
            );
      grid[r][c] = null;
      if (score > bestScore) {
        bestScore = score;
        bestCol = c;
      }
    }
    return bestCol;
  }

  static int _dropRow(List<List<C4Player?>> grid, int col) {
    for (var r = c4Rows - 1; r >= 0; r--) {
      if (grid[r][col] == null) return r;
    }
    return -1;
  }

  static int _minimax(
    List<List<C4Player?>> grid,
    int depth,
    int alpha,
    int beta,
    bool maximizing,
    C4Player aiPlayer,
  ) {
    final actor = maximizing ? aiPlayer : aiPlayer.opponent;
    final available = [for (final c in _colOrder) if (grid[0][c] == null) c];
    if (depth == 0 || available.isEmpty) {
      return _scoreBoard(grid, aiPlayer);
    }

    if (maximizing) {
      var maxEval = -10000000;
      for (final c in available) {
        final r = _dropRow(grid, c);
        grid[r][c] = actor;
        final eval = ConnectFourController.findWinningLine(grid, r, c, actor) != null
            ? 1000000 + depth
            : _minimax(grid, depth - 1, alpha, beta, false, aiPlayer);
        grid[r][c] = null;
        if (eval > maxEval) maxEval = eval;
        if (eval > alpha) alpha = eval;
        if (beta <= alpha) break;
      }
      return maxEval;
    } else {
      var minEval = 10000000;
      for (final c in available) {
        final r = _dropRow(grid, c);
        grid[r][c] = actor;
        final eval = ConnectFourController.findWinningLine(grid, r, c, actor) != null
            ? -1000000 - depth
            : _minimax(grid, depth - 1, alpha, beta, true, aiPlayer);
        grid[r][c] = null;
        if (eval < minEval) minEval = eval;
        if (eval < beta) beta = eval;
        if (beta <= alpha) break;
      }
      return minEval;
    }
  }

  static int _scoreBoard(List<List<C4Player?>> grid, C4Player ai) {
    var score = 0;
    // Prefer center column control
    for (var r = 0; r < c4Rows; r++) {
      if (grid[r][3] == ai) score += 6;
      if (grid[r][3] == ai.opponent) score -= 6;
    }

    int evalWindow(List<C4Player?> w) {
      var aiCount = 0;
      var oppCount = 0;
      var emptyCount = 0;
      for (final cell in w) {
        if (cell == ai) {
          aiCount++;
        } else if (cell == ai.opponent) {
          oppCount++;
        } else {
          emptyCount++;
        }
      }
      if (aiCount == 4) return 1000;
      if (aiCount == 3 && emptyCount == 1) return 18;
      if (aiCount == 2 && emptyCount == 2) return 4;
      if (oppCount == 3 && emptyCount == 1) return -22;
      if (oppCount == 2 && emptyCount == 2) return -4;
      return 0;
    }

    // Horizontal
    for (var r = 0; r < c4Rows; r++) {
      for (var c = 0; c <= c4Cols - 4; c++) {
        score += evalWindow([
          grid[r][c],
          grid[r][c + 1],
          grid[r][c + 2],
          grid[r][c + 3],
        ]);
      }
    }
    // Vertical
    for (var c = 0; c < c4Cols; c++) {
      for (var r = 0; r <= c4Rows - 4; r++) {
        score += evalWindow([
          grid[r][c],
          grid[r + 1][c],
          grid[r + 2][c],
          grid[r + 3][c],
        ]);
      }
    }
    // Diagonal down-right
    for (var r = 0; r <= c4Rows - 4; r++) {
      for (var c = 0; c <= c4Cols - 4; c++) {
        score += evalWindow([
          grid[r][c],
          grid[r + 1][c + 1],
          grid[r + 2][c + 2],
          grid[r + 3][c + 3],
        ]);
      }
    }
    // Diagonal up-right
    for (var r = 3; r < c4Rows; r++) {
      for (var c = 0; c <= c4Cols - 4; c++) {
        score += evalWindow([
          grid[r][c],
          grid[r - 1][c + 1],
          grid[r - 2][c + 2],
          grid[r - 3][c + 3],
        ]);
      }
    }
    return score;
  }
}
