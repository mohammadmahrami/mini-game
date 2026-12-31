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

/// Player side preference when starting a match against AI.
enum ChessColorChoice {
  white('white', 'سفید', 'White'),
  black('black', 'مشکی', 'Black'),
  random('random', 'تصادفی', 'Random');

  const ChessColorChoice(this.storageKey, this.labelFa, this.labelEn);
  final String storageKey;
  final String labelFa;
  final String labelEn;

  ch.Color resolve({Random? random}) {
    if (this == ChessColorChoice.white) return ch.Color.WHITE;
    if (this == ChessColorChoice.black) return ch.Color.BLACK;
    return (random ?? Random()).nextBool() ? ch.Color.WHITE : ch.Color.BLACK;
  }
}

/// Pure Dart Chess controller wrapping the battle-tested `chess` package
/// (castling, en passant, promotion, check, checkmate, stalemate, draws).
class ChessGameController {
  static final RegExp _uciPattern = RegExp(r'^[a-h][1-8][a-h][1-8][qrbn]?$');

  ChessGameController({
    this.vsAi = true,
    this.difficulty = ChessDifficulty.medium,
    this.humanColor = ch.Color.WHITE,
    String? initialFen,
  })  : _initialCustomFen = initialFen,
        _chess = _loadValidatedChess(initialFen);

  static ch.Chess _loadValidatedChess(String? initialFen) {
    if (initialFen == null) return ch.Chess();
    final instance = ch.Chess();
    if (!instance.load(initialFen)) {
      throw const FormatException('Invalid Chess FEN');
    }
    return instance;
  }

  factory ChessGameController.fromJson(Map<String, dynamic> json) {
    final rawHuman = json['humanColor'] as String?;
    final humanColor = rawHuman == 'b' ? ch.Color.BLACK : ch.Color.WHITE;
    final rawFen = json['fen'];
    if (rawFen is String && rawFen.length > 200) {
      throw const FormatException('Oversized Chess FEN');
    }
    final fen =
        (rawFen is String && rawFen.trim().isNotEmpty) ? rawFen.trim() : null;

    final vsAi = (json['vsAi'] as bool?) ?? true;
    final difficulty =
        ChessDifficulty.fromStorageKey(json['difficulty'] as String?);

    final rawUci = json['uciHistory'];
    final parsedUci = <String>[];
    if (rawUci is List) {
      if (rawUci.length > 400) {
        throw const FormatException('Oversized Chess move history');
      }
      for (final item in rawUci) {
        if (item is String && _uciPattern.hasMatch(item)) {
          parsedUci.add(item);
        }
      }
    }

    // Try replaying UCI history from standard start so undo & SAN stay intact.
    if (parsedUci.isNotEmpty) {
      final replayed = ChessGameController(
        vsAi: vsAi,
        difficulty: difficulty,
        humanColor: humanColor,
      );
      var allApplied = true;
      for (final uci in parsedUci) {
        final from = uci.substring(0, 2);
        final to = uci.substring(2, 4);
        final promo = uci.length == 5 ? uci.substring(4, 5) : null;
        if (!replayed.makeMove(from, to, promotion: promo)) {
          allApplied = false;
          break;
        }
      }
      if (allApplied && (fen == null || replayed.fen == fen)) {
        return replayed;
      }
    }

    final ctrl = ChessGameController(
      vsAi: vsAi,
      difficulty: difficulty,
      humanColor: humanColor,
      initialFen: fen,
    );
    final lf = json['lastFrom'];
    final lt = json['lastTo'];
    ctrl._lastFrom = _isValidSquare(lf) ? lf as String : null;
    ctrl._lastTo = _isValidSquare(lt) ? lt as String : null;
    ctrl._uciHistory.addAll(parsedUci);

    final rawSan = json['sanHistory'];
    if (rawSan is List && rawSan.length <= 400) {
      for (final item in rawSan) {
        if (item is String && item.trim().isNotEmpty && item.length <= 16) {
          ctrl._sanHistory.add(item.trim());
        }
      }
    }
    return ctrl;
  }

  static bool _isValidSquare(Object? value) {
    if (value is! String || value.length != 2) return false;
    final f = value.codeUnitAt(0);
    final r = value.codeUnitAt(1);
    return f >= 97 && f <= 104 && r >= 49 && r <= 56;
  }

  static ChessGameController? tryDecodeJson(String? raw) {
    if (raw == null || raw.trim().isEmpty || raw.length > 16384) return null;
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
  ch.Color humanColor;
  String? _initialCustomFen;
  final ch.Chess _chess;
  final List<(String?, String?)> _lastMoveStack = [];
  final List<String> _uciHistory = [];
  final List<String> _sanHistory = [];

  String? _lastFrom;
  String? _lastTo;

  String get fen => _chess.fen;
  ch.Color get turn => _chess.turn;
  ch.Color get aiColor =>
      humanColor == ch.Color.WHITE ? ch.Color.BLACK : ch.Color.WHITE;
  bool get isWhiteTurn => _chess.turn == ch.Color.WHITE;
  bool get isHumanTurn => !vsAi || _chess.turn == humanColor;
  bool get inCheck => _chess.in_check;
  bool get inCheckmate => _chess.in_checkmate;
  bool get inStalemate => _chess.in_stalemate;
  bool get inDraw =>
      _chess.in_draw ||
      _chess.in_threefold_repetition ||
      _chess.insufficient_material;
  bool get isGameOver => _chess.game_over;

  /// Copy of played UCI moves (e.g. `['e2e4', 'c7c5']`) used for opening book.
  List<String> get uciHistory => List.unmodifiable(_uciHistory);

  /// Copy of played Standard Algebraic Notation (SAN) moves (e.g. `['e4', 'c5', 'Nf3']`).
  List<String> get sanHistory => List.unmodifiable(_sanHistory);

  /// Formatted full-move pairs `(moveNumber, whiteSan, blackSan?)` for UI display.
  List<(int, String, String?)> get fullMovePairs {
    final pairs = <(int, String, String?)>[];
    for (var i = 0; i < _sanHistory.length; i += 2) {
      final moveNum = (i ~/ 2) + 1;
      final whiteSan = _sanHistory[i];
      final blackSan = (i + 1 < _sanHistory.length) ? _sanHistory[i + 1] : null;
      pairs.add((moveNum, whiteSan, blackSan));
    }
    return pairs;
  }

  /// Exports the current game in standard Portable Game Notation (PGN).
  String exportPgn({
    String whiteName = 'White',
    String blackName = 'Black',
  }) {
    final safeWhite = whiteName.replaceAll('"', '');
    final safeBlack = blackName.replaceAll('"', '');
    final resultTag = inCheckmate
        ? (winner == ch.Color.WHITE ? '1-0' : '0-1')
        : (isGameOver ? '1/2-1/2' : '*');
    final buf = StringBuffer()
      ..writeln('[Event "Mini Game Offline Chess"]')
      ..writeln('[Site "Offline"]')
      ..writeln('[White "$safeWhite"]')
      ..writeln('[Black "$safeBlack"]')
      ..writeln('[Result "$resultTag"]');
    if (_initialCustomFen != null) {
      buf
        ..writeln('[SetUp "1"]')
        ..writeln('[FEN "$_initialCustomFen"]');
    }
    buf.writeln();
    if (_sanHistory.isEmpty) {
      buf.write(resultTag);
      return buf.toString();
    }
    final tokens = <String>[];
    for (var i = 0; i < _sanHistory.length; i++) {
      if (i.isEven) {
        tokens.add('${(i ~/ 2) + 1}. ${_sanHistory[i]}');
      } else {
        tokens.add(_sanHistory[i]);
      }
    }
    tokens.add(resultTag);
    buf.write(tokens.join(' '));
    return buf.toString();
  }

  /// Winner color on checkmate, or `null` on ongoing game or draw.
  ch.Color? get winner {
    if (!inCheckmate) return null;
    return _chess.turn == ch.Color.WHITE ? ch.Color.BLACK : ch.Color.WHITE;
  }

  String? get lastFrom => _lastFrom;
  String? get lastTo => _lastTo;
  bool get canUndo => _chess.history.isNotEmpty && !isGameOver;
  int get halfMoveCount => _chess.history.length;
  int get allLegalMoveCount => isGameOver ? 0 : _chess.moves().length;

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
    String? san;
    final candidates = _chess.moves({'square': from, 'verbose': true});
    for (final m in candidates) {
      if (m is Map && m['to'] == to) {
        final mp = m['promotion']?.toString();
        if (promotion == null || mp == promotion) {
          san = m['san'] as String?;
          break;
        }
      }
    }
    final moveMap = <String, dynamic>{
      'from': from,
      'to': to,
      'promotion': ?promotion,
    };
    final ok = _chess.move(moveMap);
    if (!ok) return false;
    _lastMoveStack.add((_lastFrom, _lastTo));
    _uciHistory.add('$from$to${promotion ?? ''}');
    _sanHistory.add(san ?? '$from$to${promotion ?? ''}');
    _lastFrom = from;
    _lastTo = to;
    return true;
  }

  /// Undoes the last move (or pair of moves when vs AI and on the human's turn).
  bool undo({bool undoPairIfVsAi = true}) {
    if (_chess.history.isEmpty) return false;
    final steps = (undoPairIfVsAi &&
            vsAi &&
            _chess.turn == humanColor &&
            _chess.history.length >= 2)
        ? 2
        : 1;
    var undoneAny = false;
    for (var i = 0; i < steps; i++) {
      final prev = _chess.undo();
      if (prev == null) break;
      undoneAny = true;
      if (_uciHistory.isNotEmpty) {
        _uciHistory.removeLast();
      }
      if (_sanHistory.isNotEmpty) {
        _sanHistory.removeLast();
      }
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

  /// Standard material score advantage for [color] (positive if ahead).
  int materialAdvantageFor(ch.Color color) {
    final weights = <ch.PieceType, int>{
      ch.PieceType.QUEEN: 9,
      ch.PieceType.ROOK: 5,
      ch.PieceType.BISHOP: 3,
      ch.PieceType.KNIGHT: 3,
      ch.PieceType.PAWN: 1,
    };
    var whiteScore = 0;
    var blackScore = 0;
    for (var rank = 1; rank <= 8; rank++) {
      for (var f = 0; f < 8; f++) {
        final sq = '${String.fromCharCode(97 + f)}$rank';
        final p = _chess.get(sq);
        if (p == null || p.type == ch.PieceType.KING) continue;
        final w = weights[p.type] ?? 0;
        if (p.color == ch.Color.WHITE) {
          whiteScore += w;
        } else {
          blackScore += w;
        }
      }
    }
    return color == ch.Color.WHITE
        ? whiteScore - blackScore
        : blackScore - whiteScore;
  }

  void reset({ch.Color? newHumanColor}) {
    _chess.reset();
    _initialCustomFen = null;
    if (newHumanColor != null) {
      humanColor = newHumanColor;
    }
    _lastMoveStack.clear();
    _uciHistory.clear();
    _sanHistory.clear();
    _lastFrom = null;
    _lastTo = null;
  }

  Map<String, dynamic> toJson() => {
        'vsAi': vsAi,
        'difficulty': difficulty.storageKey,
        'humanColor': humanColor == ch.Color.BLACK ? 'b' : 'w',
        'fen': _chess.fen,
        if (_lastFrom != null) 'lastFrom': _lastFrom,
        if (_lastTo != null) 'lastTo': _lastTo,
        if (_uciHistory.isNotEmpty) 'uciHistory': _uciHistory,
        if (_sanHistory.isNotEmpty) 'sanHistory': _sanHistory,
      };

  String encodeJson() => jsonEncode(toJson());
}

/// Top-level Isolate entry point for Chess AI computation via `compute()`.
Map<String, String>? computeChessAiMoveInIsolate(Map<String, dynamic> args) {
  final fen = args['fen'] as String;
  final difficulty =
      ChessDifficulty.fromStorageKey(args['difficulty'] as String?);
  final historyRaw = args['uciHistory'];
  final uciHistory = historyRaw is List
      ? historyRaw.whereType<String>().toList(growable: false)
      : const <String>[];
  return ChessAi.chooseMoveForFen(
    fen,
    difficulty: difficulty,
    uciHistory: uciHistory,
  );
}

/// Minimax + Alpha-Beta + positional evaluation AI for Chess with a compact
/// offline opening book so early moves feel varied and natural.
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

  /// Compact offline opening book keyed by space-joined UCI move sequence.
  /// Every suggested move is verified against the legal move list before use.
  static const Map<String, List<String>> _openingBook = {
    // Move 1 for White
    '': ['e2e4', 'd2d4', 'c2c4', 'g1f3'],
    // Replies to 1. e4
    'e2e4': ['e7e5', 'c7c5', 'e7e6', 'c7c6', 'd7d5'],
    // Replies to 1. d4
    'd2d4': ['d7d5', 'g8f6', 'e7e6'],
    // Replies to 1. c4 / 1. Nf3
    'c2c4': ['e7e5', 'g8f6', 'c7c5'],
    'g1f3': ['d7d5', 'g8f6', 'c7c5'],
    // Classic Open Game / Italian / Ruy Lopez
    'e2e4 e7e5': ['g1f3', 'f1c4', 'b1c3'],
    'e2e4 e7e5 g1f3': ['b8c6', 'g8f6'],
    'e2e4 e7e5 g1f3 b8c6': ['f1c4', 'f1b5', 'd2d4'],
    'e2e4 e7e5 g1f3 b8c6 f1c4': ['f8c5', 'g8f6'],
    'e2e4 e7e5 g1f3 b8c6 f1b5': ['a7a6', 'g8f6'],
    // Sicilian Defense
    'e2e4 c7c5': ['g1f3', 'b1c3', 'c2c3'],
    'e2e4 c7c5 g1f3': ['d7d6', 'b8c6', 'e7e6'],
    'e2e4 c7c5 g1f3 d7d6': ['d2d4', 'f1b5'],
    // French & Caro-Kann
    'e2e4 e7e6': ['d2d4', 'g1f3'],
    'e2e4 e7e6 d2d4': ['d7d5'],
    'e2e4 c7c6': ['d2d4', 'b1c3'],
    'e2e4 c7c6 d2d4': ['d7d5'],
    // Queen's Gambit & King's Indian
    'd2d4 d7d5': ['c2c4', 'g1f3', 'c1f4'],
    'd2d4 d7d5 c2c4': ['e7e6', 'c7c6', 'd5c4'],
    'd2d4 g8f6': ['c2c4', 'g1f3', 'c1f4'],
    'd2d4 g8f6 c2c4': ['e7e6', 'g7g6', 'c7c5'],
    // Scandinavian
    'e2e4 d7d5': ['e4d5'],
    'e2e4 d7d5 e4d5': ['d8d5', 'g8f6'],
  };

  /// Looks up a verified legal book move for [uciHistory], or returns `null`.
  static Map<String, String>? lookupOpeningBook(
    List<String> uciHistory,
    List<Map<dynamic, dynamic>> legalMoves, {
    Random? random,
  }) {
    if (uciHistory.length > 6) return null;
    final key = uciHistory.join(' ');
    final candidates = _openingBook[key];
    if (candidates == null || candidates.isEmpty) return null;

    final legalByUci = <String, Map<dynamic, dynamic>>{};
    for (final m in legalMoves) {
      final uci = '${m['from']}${m['to']}${m['promotion'] ?? ''}';
      legalByUci[uci] = m;
    }

    final valid = <Map<dynamic, dynamic>>[
      for (final c in candidates)
        if (legalByUci.containsKey(c)) legalByUci[c]!,
    ];
    if (valid.isEmpty) return null;
    final rng = random ?? Random();
    return _extractMove(valid[rng.nextInt(valid.length)]);
  }

  static Map<String, String>? chooseMoveForFen(
    String fen, {
    required ChessDifficulty difficulty,
    List<String> uciHistory = const [],
    Random? random,
  }) {
    final game = ch.Chess.fromFEN(fen);
    if (game.game_over) return null;
    final moves = game.moves({'verbose': true}).cast<Map<dynamic, dynamic>>();
    if (moves.isEmpty) return null;

    final rng = random ?? Random();

    // Consult the offline opening book on Medium & Hard (and 70% of Easy)
    // so early games stay varied and human-like.
    if (difficulty != ChessDifficulty.easy || rng.nextInt(10) < 7) {
      final bookMove = lookupOpeningBook(uciHistory, moves, random: rng);
      if (bookMove != null) return bookMove;
    }

    if (difficulty == ChessDifficulty.easy) {
      final captures = moves.where((m) => m['captured'] != null).toList();
      final chosen = captures.isNotEmpty && rng.nextBool()
          ? captures[rng.nextInt(captures.length)]
          : moves[rng.nextInt(moves.length)];
      return _extractMove(chosen);
    }

    // Order captures/promotions first for stronger alpha-beta cutoffs.
    moves.sort((a, b) {
      final sa =
          (a['captured'] != null ? 10 : 0) + (a['promotion'] != null ? 8 : 0);
      final sb =
          (b['captured'] != null ? 10 : 0) + (b['promotion'] != null ? 8 : 0);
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
