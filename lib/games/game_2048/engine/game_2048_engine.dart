import 'dart:convert';
import 'dart:math';

enum MoveDirection { left, right, up, down }

/// Pure Dart 4×4 2048 game engine with undo-1-step, best score tracking,
/// win detection (tile >= 2048), and JSON save/restore.
class Game2048Controller {
  Game2048Controller({
    this.bestScore = 0,
    Random? random,
    bool spawnInitial = true,
  }) : _random = random ?? Random() {
    _grid = List.generate(4, (_) => List<int>.filled(4, 0));
    if (spawnInitial) {
      _spawnRandomTile();
      _spawnRandomTile();
    }
  }

  static bool _isValidTileValue(int v) {
    if (v == 0) return true;
    if (v < 2 || v > 131072) return false;
    return (v & (v - 1)) == 0;
  }

  factory Game2048Controller.fromJson(
    Map<String, dynamic> json, {
    int fallbackBest = 0,
  }) {
    final parsedBest = ((json['bestScore'] as num?)?.toInt() ?? 0).clamp(
      0,
      100000000,
    );
    final ctrl = Game2048Controller(
      bestScore: max(fallbackBest.clamp(0, 100000000), parsedBest),
      spawnInitial: false,
    );
    final rawGrid = json['grid'];
    if (rawGrid is! List || rawGrid.length != 4) {
      throw const FormatException('2048 grid must be 4x4');
    }
    var nonZeroCount = 0;
    for (var r = 0; r < 4; r++) {
      final row = rawGrid[r];
      if (row is! List || row.length != 4) {
        throw const FormatException('2048 row must have length 4');
      }
      for (var c = 0; c < 4; c++) {
        final cell = row[c];
        if (cell is! num) throw const FormatException('Invalid 2048 cell');
        final v = cell.toInt();
        if (!_isValidTileValue(v)) {
          throw const FormatException('Invalid 2048 tile power-of-two');
        }
        if (v > 0) nonZeroCount++;
        ctrl._grid[r][c] = v;
      }
    }
    if (nonZeroCount == 0) {
      throw const FormatException('Empty 2048 grid');
    }
    ctrl._score = ((json['score'] as num?)?.toInt() ?? 0).clamp(0, 100000000);
    ctrl._hasWon = (json['hasWon'] as bool?) ?? false;
    ctrl._isGameOver = (json['isGameOver'] as bool?) ?? false;
    return ctrl;
  }

  static Game2048Controller? tryDecodeJson(String? raw, {int fallbackBest = 0}) {
    if (raw == null || raw.trim().isEmpty || raw.length > 16384) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return Game2048Controller.fromJson(decoded, fallbackBest: fallbackBest);
    } catch (_) {
      return null;
    }
  }

  final Random _random;
  late List<List<int>> _grid;
  List<List<int>>? _prevGrid;
  int _prevScore = 0;

  int _score = 0;
  int bestScore;
  bool _hasWon = false;
  bool _isGameOver = false;

  int get score => _score;
  bool get hasWon => _hasWon;
  bool get isGameOver => _isGameOver;
  bool get canUndo => _prevGrid != null;

  int cellAt(int row, int col) => _grid[row][col];

  List<List<int>> cloneGrid() => [for (final r in _grid) List<int>.from(r)];

  void loadGridForTest(List<List<int>> grid) {
    _grid = [for (final r in grid) List<int>.from(r)];
    _isGameOver = !_hasAnyLegalMove();
  }

  /// Performs a swipe/move in [direction]. Returns `true` if any tile moved or merged.
  bool move(MoveDirection direction) {
    final before = cloneGrid();
    final scoreBefore = _score;
    var changed = false;

    for (var i = 0; i < 4; i++) {
      final line = <int>[];
      for (var j = 0; j < 4; j++) {
        switch (direction) {
          case MoveDirection.left:
            line.add(_grid[i][j]);
          case MoveDirection.right:
            line.add(_grid[i][3 - j]);
          case MoveDirection.up:
            line.add(_grid[j][i]);
          case MoveDirection.down:
            line.add(_grid[3 - j][i]);
        }
      }

      final result = _slideAndMerge(line);
      if (result.gained > 0) _score += result.gained;
      if (result.reached2048) _hasWon = true;

      for (var j = 0; j < 4; j++) {
        final v = result.line[j];
        switch (direction) {
          case MoveDirection.left:
            if (_grid[i][j] != v) changed = true;
            _grid[i][j] = v;
          case MoveDirection.right:
            if (_grid[i][3 - j] != v) changed = true;
            _grid[i][3 - j] = v;
          case MoveDirection.up:
            if (_grid[j][i] != v) changed = true;
            _grid[j][i] = v;
          case MoveDirection.down:
            if (_grid[3 - j][i] != v) changed = true;
            _grid[3 - j][i] = v;
        }
      }
    }

    if (!changed) return false;

    _prevGrid = before;
    _prevScore = scoreBefore;
    if (_score > bestScore) bestScore = _score;
    _spawnRandomTile();
    _isGameOver = !_hasAnyLegalMove();
    return true;
  }

  ({List<int> line, int gained, bool reached2048}) _slideAndMerge(
    List<int> input,
  ) {
    final nonZero = input.where((v) => v != 0).toList();
    final merged = <int>[];
    var gained = 0;
    var reached2048 = false;

    var i = 0;
    while (i < nonZero.length) {
      if (i + 1 < nonZero.length && nonZero[i] == nonZero[i + 1]) {
        final next = nonZero[i] * 2;
        merged.add(next);
        gained += next;
        if (next >= 2048) reached2048 = true;
        i += 2;
      } else {
        merged.add(nonZero[i]);
        i++;
      }
    }
    while (merged.length < 4) {
      merged.add(0);
    }
    return (line: merged, gained: gained, reached2048: reached2048);
  }

  void _spawnRandomTile() {
    final empties = <(int, int)>[];
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 4; c++) {
        if (_grid[r][c] == 0) empties.add((r, c));
      }
    }
    if (empties.isEmpty) return;
    final pick = empties[_random.nextInt(empties.length)];
    _grid[pick.$1][pick.$2] = _random.nextInt(10) == 0 ? 4 : 2;
  }

  bool _hasAnyLegalMove() {
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 4; c++) {
        final v = _grid[r][c];
        if (v == 0) return true;
        if (c < 3 && _grid[r][c + 1] == v) return true;
        if (r < 3 && _grid[r + 1][c] == v) return true;
      }
    }
    return false;
  }

  bool undo() {
    if (_prevGrid == null) return false;
    _grid = _prevGrid!;
    _score = _prevScore;
    _prevGrid = null;
    _isGameOver = false;
    return true;
  }

  void reset() {
    _grid = List.generate(4, (_) => List<int>.filled(4, 0));
    _prevGrid = null;
    _prevScore = 0;
    _score = 0;
    _hasWon = false;
    _isGameOver = false;
    _spawnRandomTile();
    _spawnRandomTile();
  }

  Map<String, dynamic> toJson() => {
        'grid': _grid,
        'score': _score,
        'bestScore': bestScore,
        'hasWon': _hasWon,
        'isGameOver': _isGameOver,
      };

  String encodeJson() => jsonEncode(toJson());
}
