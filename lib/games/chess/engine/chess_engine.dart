import 'dart:convert';
import 'dart:math';

import 'package:chess/chess.dart' as ch;

enum ChessDifficulty {
  easy('easy', 'ساده', 'Easy'),
  medium('medium', 'متوسط', 'Medium'),
  hard('hard', 'سخت', 'Hard');

  const ChessDifficulty(this.storageKey, this.labelFa, this.labelEn);
  final String storageKey;
  final String labelFa;
  final String labelEn;

  static ChessDifficulty fromStorageKey(String? raw) {
    for (final d in values) {
      if (d.storageKey == raw) return d;
    }
    return ChessDifficulty.medium;
  }
}

/// Pure Dart Chess controller wrapping the battle-tested `chess` package
/// (castling, en passant, promotion, check, checkmate, stalemate, draws).
class ChessGameController {
  ChessGameController({
    this.vsAi = true,
    this.difficulty = ChessDifficulty.medium,
    String? initialFen,
  }) : _chess = initialFen != null ? ch.Chess.fromFEN(initialFen) : ch.Chess();

  factory ChessGameController.fromJson(Map<String, dynamic> json) {
    final ctrl = ChessGameController(
      vsAi: (json['vsAi'] as bool?) ?? true,
      difficulty:
          ChessDifficulty.fromStorageKey(json['difficulty'] as String?),
      initialFen: json['fen'] as String?,
    );
    ctrl._lastFrom = json['lastFrom'] as String?;
    ctrl._lastTo = json['lastTo'] as String?;
    return ctrl;
  }

  static ChessGameController? tryDecodeJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final ctrl = ChessGameController.fromJson(decoded);
      if (ctrl.isGameOver) return null;
      return ctrl;
    } catch (_) {
      return null;
    }
  }

  final bool vsAi;
  final ChessDifficulty difficulty;
  final ch.Chess _chess;
  final List<(String?, String?)> _lastMoveStack = [];

  String? _lastFrom;
  String? _lastTo;

  String get fen => _chess.fen;
  ch.Color get turn => _chess.turn;
  bool get isWhiteTurn => _chess.turn == ch.Color.WHITE;
  bool get inCheck => _chess.in_check;
  bool get inCheckmate => _chess.in_checkmate;
  bool get inStalemate => _chess.in_stalemate;
  bool get inDraw =>
      _chess.in_draw ||
      _chess.in_threefold_repetition ||
      _chess.insufficient_material;
  bool get isGameOver => _chess.game_over;

  /// Winner color on checkmate, or `null` on ongoing game or draw.
  ch.Color? get winner {
    if (!inCheckmate) return null;
    return _chess.turn == ch.Color.WHITE ? ch.Color.BLACK : ch.Color.WHITE;
  }

  String? get lastFrom => _lastFrom;
  String? get lastTo => _lastTo;
  bool get canUndo => _chess.history.isNotEmpty && !isGameOver;

  ch.Piece? pieceAt(String square) => _chess.get(square);

  /// Finds the square of the King currently in check, if any.
  String? get kingInCheckSquare {
    if (!inCheck) return null;
    final targetColor = _chess.turn;
    for (var rank = 1; rank <= 8; rank++) {
      for (var fileIdx = 0; fileIdx < 8; fileIdx++) {
        final sq = '${String.fromCharCode(97 + fileIdx)}$rank';
        final p = _chess.get(sq);
        if (p != null && p.type == ch.PieceType.KING && p.color == targetColor) {
          return sq;
        }
      }
    }
    return null;
  }

  /// All legal destination squares reachable from [fromSquare] (e.g. `'e2'`).
  List<String> legalTargetsFrom(String fromSquare) {
    if (isGameOver) return const [];
    final moves = _chess.moves({'square': fromSquare, 'verbose': true});
    final targets = <String>{};
    for (final m in moves) {
      if (m is Map && m['to'] is String) {
        targets.add(m['to'] as String);
      }
    }
    return targets.toList(growable: false);
  }

  /// Returns `true` if moving from [from] to [to] triggers pawn promotion.
  bool isPromotionMove(String from, String to) {
    final p = _chess.get(from);
    if (p == null || p.type != ch.PieceType.PAWN) return false;
    final destRank = to.length == 2 ? to[1] : '';
    return (p.color == ch.Color.WHITE && destRank == '8') ||
        (p.color == ch.Color.BLACK && destRank == '1');
  }

  /// Executes a legal move from [from] to [to], with optional [promotion]
  /// (`'q'`, `'r'`, `'b'`, `'n'`).
  bool makeMove(String from, String to, {String? promotion}) {
    if (isGameOver) return false;
    final moveMap = <String, dynamic>{
      'from': from,
      'to': to,
      'promotion': ?promotion,
    };
    final ok = _chess.move(moveMap);
    if (!ok) return false;
    _lastMoveStack.add((_lastFrom, _lastTo));
    _lastFrom = from;
    _lastTo = to;
    return true;
  }

  /// Undoes the last move (or pair of moves when vs AI and on White's turn).
  bool undo({bool undoPairIfVsAi = true}) {
    if (_chess.history.isEmpty) return false;
    final steps = (undoPairIfVsAi &&
            vsAi &&
            _chess.turn == ch.Color.WHITE &&
            _chess.history.length >= 2)
        ? 2
        : 1;
    var undoneAny = false;
    for (var i = 0; i < steps; i++) {
      final prev = _chess.undo();
      if (prev == null) break;
      undoneAny = true;
      if (_lastMoveStack.isNotEmpty) {
        final pair = _lastMoveStack.removeLast();
        _lastFrom = pair.$1;
        _lastTo = pair.$2;
      } else {
        _lastFrom = null;
        _lastTo = null;
      }
    }
    return undoneAny;
  }

  /// Returns list of opponent piece types captured by [capturer].
  List<ch.PieceType> capturedPiecesBy(ch.Color capturer) {
    final victimColor =
        capturer == ch.Color.WHITE ? ch.Color.BLACK : ch.Color.WHITE;
    final expected = <ch.PieceType, int>{
      ch.PieceType.QUEEN: 1,
      ch.PieceType.ROOK: 2,
      ch.PieceType.BISHOP: 2,
      ch.PieceType.KNIGHT: 2,
      ch.PieceType.PAWN: 8,
    };
    final remaining = <ch.PieceType, int>{};
    for (var rank = 1; rank <= 8; rank++) {
      for (var f = 0; f < 8; f++) {
        final sq = '${String.fromCharCode(97 + f)}$rank';
        final p = _chess.get(sq);
        if (p != null && p.color == victimColor && p.type != ch.PieceType.KING) {
          remaining[p.type] = (remaining[p.type] ?? 0) + 1;
        }
      }
    }
    final captured = <ch.PieceType>[];
    for (final entry in expected.entries) {
      final missing = entry.value - (remaining[entry.key] ?? 0);
      for (var i = 0; i < missing; i++) {
        captured.add(entry.key);
      }
    }
    return captured;
  }

  void reset() {
    _chess.reset();
    _lastMoveStack.clear();
    _lastFrom = null;
    _lastTo = null;
  }

  Map<String, dynamic> toJson() => {
        'vsAi': vsAi,
        'difficulty': difficulty.storageKey,
        'fen': _chess.fen,
        if (_lastFrom != null) 'lastFrom': _lastFrom,
        if (_lastTo != null) 'lastTo': _lastTo,
      };

  String encodeJson() => jsonEncode(toJson());
}

/// Top-level Isolate entry point for Chess AI computation via `compute()`.
Map<String, String>? computeChessAiMoveInIsolate(Map<String, dynamic> args) {
  final fen = args['fen'] as String;
  final difficulty =
      ChessDifficulty.fromStorageKey(args['difficulty'] as String?);
  return ChessAi.chooseMoveForFen(fen, difficulty: difficulty);
}

/// Minimax + Alpha-Beta + positional evaluation AI for Chess.
class ChessAi {
  const ChessAi._();

  static final Map<ch.PieceType, int> _pieceValue = {
    ch.PieceType.PAWN: 100,
    ch.PieceType.KNIGHT: 320,
    ch.PieceType.BISHOP: 330,
    ch.PieceType.ROOK: 500,
    ch.PieceType.QUEEN: 900,
    ch.PieceType.KING: 20000,
  };

  static const List<int> _centerBonus = [
    0, 0, 0, 0, 0, 0, 0, 0,
    0, 5, 5, 5, 5, 5, 5, 0,
    0, 5, 12, 15, 15, 12, 5, 0,
    0, 5, 15, 24, 24, 15, 5, 0,
    0, 5, 15, 24, 24, 15, 5, 0,
    0, 5, 12, 15, 15, 12, 5, 0,
    0, 5, 5, 5, 5, 5, 5, 0,
    0, 0, 0, 0, 0, 0, 0, 0,
  ];

  static Map<String, String>? chooseMoveForFen(
    String fen, {
    required ChessDifficulty difficulty,
    Random? random,
  }) {
    final game = ch.Chess.fromFEN(fen);
    if (game.game_over) return null;
    final moves = game.moves({'verbose': true}).cast<Map<dynamic, dynamic>>();
    if (moves.isEmpty) return null;

    final rng = random ?? Random();

    if (difficulty == ChessDifficulty.easy) {
      final captures = moves.where((m) => m['captured'] != null).toList();
      final chosen = captures.isNotEmpty && rng.nextBool()
          ? captures[rng.nextInt(captures.length)]
          : moves[rng.nextInt(moves.length)];
      return _extractMove(chosen);
    }

    // Order captures/promotions first for stronger alpha-beta cutoffs.
    moves.sort((a, b) {
      final sa = (a['captured'] != null ? 10 : 0) + (a['promotion'] != null ? 8 : 0);
      final sb = (b['captured'] != null ? 10 : 0) + (b['promotion'] != null ? 8 : 0);
      return sb.compareTo(sa);
    });

    final depth = difficulty == ChessDifficulty.hard ? 3 : 2;
    final aiColor = game.turn;
    var bestMove = moves.first;
    var bestScore = -10000000;

    for (final m in moves) {
      game.move(_extractMove(m));
      final score = _minimax(
        game,
        depth - 1,
        -10000000,
        10000000,
        false,
        aiColor,
      );
      game.undo();
      if (score > bestScore) {
        bestScore = score;
        bestMove = m;
      }
    }
    return _extractMove(bestMove);
  }

  static Map<String, String> _extractMove(Map<dynamic, dynamic> m) => {
        'from': m['from'] as String,
        'to': m['to'] as String,
        if (m['promotion'] != null) 'promotion': m['promotion'].toString(),
      };

  static int _minimax(
    ch.Chess game,
    int depth,
    int alpha,
    int beta,
    bool maximizing,
    ch.Color aiColor,
  ) {
    if (game.in_checkmate) {
      return maximizing ? (-900000 - depth) : (900000 + depth);
    }
    if (game.in_draw || game.in_stalemate || game.insufficient_material) {
      return 0;
    }
    if (depth == 0) {
      return _evaluateBoard(game, aiColor);
    }

    final moves = game.moves({'verbose': true}).cast<Map<dynamic, dynamic>>();
    if (moves.isEmpty) return 0;

    if (maximizing) {
      var best = -10000000;
      for (final m in moves) {
        game.move(_extractMove(m));
        final val = _minimax(game, depth - 1, alpha, beta, false, aiColor);
        game.undo();
        if (val > best) best = val;
        if (val > alpha) alpha = val;
        if (beta <= alpha) break;
      }
      return best;
    } else {
      var best = 10000000;
      for (final m in moves) {
        game.move(_extractMove(m));
        final val = _minimax(game, depth - 1, alpha, beta, true, aiColor);
        game.undo();
        if (val < best) best = val;
        if (val < beta) beta = val;
        if (beta <= alpha) break;
      }
      return best;
    }
  }

  static int _evaluateBoard(ch.Chess game, ch.Color aiColor) {
    var score = 0;
    for (var rank = 0; rank < 8; rank++) {
      for (var file = 0; file < 8; file++) {
        final sq = '${String.fromCharCode(97 + file)}${8 - rank}';
        final piece = game.get(sq);
        if (piece == null) continue;
        final base = _pieceValue[piece.type] ?? 0;
        final pos = piece.type == ch.PieceType.KING
            ? 0
            : _centerBonus[rank * 8 + file];
        final total = base + pos;
        if (piece.color == aiColor) {
          score += total;
        } else {
          score -= total;
        }
      }
    }
    return score;
  }
}
