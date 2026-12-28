import 'dart:async';

import 'package:chess/chess.dart' as ch;
import 'package:flutter/foundation.dart' show compute;
import 'package:material_ui/material_ui.dart';

import '../../../core/ai/ai_pacing.dart';
import '../../../core/haptics/haptics_service.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/sound/sound_service.dart';
import '../../../core/stats/stats_service.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/theme/app_theme.dart';
import '../engine/chess_engine.dart';
import 'chess_board_widget.dart';
import 'chess_pieces_painter.dart';
import 'chess_style.dart';
import 'chess_style_sheet.dart';

export 'chess_lobby_screen.dart';

/// Active portrait Chess game screen with sculpted Military & vector pieces,
/// customizable styles/colors/board themes, player color choice & board flip,
/// smooth sliding move animations, offline opening book, Hint button, Isolate
/// Minimax AI with natural human-like thinking delays, safe error handling,
/// pawn promotion dialog, captured pieces strip with material balance, undo,
/// haptics, and Local Stats integration.
class ChessGameScreen extends StatefulWidget {
  const ChessGameScreen({
    super.key,
    required this.controller,
    this.initialVisualSettings = const ChessVisualSettings(),
  });

  final ChessGameController controller;
  final ChessVisualSettings initialVisualSettings;

  @override
  State<ChessGameScreen> createState() => _ChessGameScreenState();
}

class _ChessGameScreenState extends State<ChessGameScreen> {
  final SoundService _sound = SoundService.instance;
  Timer? _aiTimer;
  int _aiToken = 0;
  bool _aiThinking = false;
  bool _hintLoading = false;
  String? _selectedSquare;
  Set<String> _legalTargets = const {};
  String? _hintFrom;
  String? _hintTo;
  late ChessVisualSettings _visualSettings;

  ChessGameController get _game => widget.controller;
  bool get _flipped => _game.vsAi && _game.humanColor == ch.Color.BLACK;

  @override
  void initState() {
    super.initState();
    _visualSettings = widget.initialVisualSettings;
    _loadVisualSettings();
    _scheduleAiIfNeeded();
  }

  @override
  void dispose() {
    _cancelAi();
    super.dispose();
  }

  Future<void> _loadVisualSettings() async {
    final styleKey = await PrefsService.instance.loadChessPieceStyleKey();
    final colorKey = await PrefsService.instance.loadChessPieceColorKey();
    final boardKey = await PrefsService.instance.loadChessBoardThemeKey();
    if (!mounted) return;
    setState(() {
      _visualSettings = ChessVisualSettings(
        pieceStyle: ChessPieceStyle.fromStorageKey(styleKey),
        pieceColorSet: ChessPieceColorSet.fromStorageKey(colorKey),
        boardTheme: ChessBoardTheme.fromStorageKey(boardKey),
      );
    });
  }

  void _saveVisualSettings(ChessVisualSettings next) {
    setState(() => _visualSettings = next);
    PrefsService.instance.saveChessPieceStyleKey(next.pieceStyle.storageKey);
    PrefsService.instance.saveChessPieceColorKey(next.pieceColorSet.storageKey);
    PrefsService.instance.saveChessBoardThemeKey(next.boardTheme.storageKey);
  }

  Future<void> _openStylePicker() async {
    await showChessStyleSheet(
      context,
      initial: _visualSettings,
      onChanged: _saveVisualSettings,
    );
  }

  void _cancelAi() {
    _aiToken++;
    _aiTimer?.cancel();
    _aiTimer = null;
    _aiThinking = false;
  }

  void _clearHint() {
    _hintFrom = null;
    _hintTo = null;
  }

  void _persist() {
    if (_game.isGameOver) {
      PrefsService.instance.clearChessSession();
    } else {
      PrefsService.instance.saveChessSessionJson(_game.encodeJson());
    }
  }

  void _scheduleAiIfNeeded() {
    _cancelAi();
    if (!mounted || !_game.vsAi || _game.isGameOver) return;
    if (_game.turn != _game.aiColor) return;

    final token = _aiToken;
    final delay = AiPacing.chessThinkDelay(
      difficultyKey: _game.difficulty.storageKey,
      inCheck: _game.inCheck,
      isOpening: _game.halfMoveCount < 6,
      legalMoveCount: _game.allLegalMoveCount,
    );
    setState(() => _aiThinking = true);
    _aiTimer = Timer(delay, () async {
      if (!mounted || token != _aiToken || _game.isGameOver) return;
      final fen = _game.fen;
      final history = _game.uciHistory;
      Map<String, String>? move;
      try {
        move = await compute(computeChessAiMoveInIsolate, <String, dynamic>{
          'fen': fen,
          'difficulty': _game.difficulty.storageKey,
          'uciHistory': history,
        });
      } catch (_) {
        move = null;
      }
      if (!mounted || token != _aiToken || _game.isGameOver) return;
      _aiThinking = false;
      if (move != null) {
        _applyMove(
          move['from']!,
          move['to']!,
          promotion: move['promotion'],
          isAiMove: true,
        );
      } else {
        setState(() {});
      }
    });
  }

  Future<void> _requestHint() async {
    if (_aiThinking || _hintLoading || _game.isGameOver || !_game.isHumanTurn) {
      return;
    }
    setState(() => _hintLoading = true);
    final fen = _game.fen;
    final history = _game.uciHistory;
    final token = _aiToken;
    Map<String, String>? suggestion;
    try {
      suggestion = await compute(computeChessAiMoveInIsolate, <String, dynamic>{
        'fen': fen,
        'difficulty': ChessDifficulty.medium.storageKey,
        'uciHistory': history,
      });
    } catch (_) {
      suggestion = null;
    }
    if (!mounted || token != _aiToken || _game.isGameOver) return;
    HapticsService.instance.lightTap();
    setState(() {
      _hintLoading = false;
      _hintFrom = suggestion?['from'];
      _hintTo = suggestion?['to'];
    });
  }

  Future<void> _handleTapSquare(String sq) async {
    if (_aiThinking || _game.isGameOver || !_game.isHumanTurn) return;

    if (_selectedSquare != null && _legalTargets.contains(sq)) {
      String? promo;
      if (_game.isPromotionMove(_selectedSquare!, sq)) {
        promo = await _pickPromotionPiece();
        if (promo == null || !mounted) return;
      }
      _applyMove(_selectedSquare!, sq, promotion: promo);
      return;
    }

    final piece = _game.pieceAt(sq);
    if (piece != null && piece.color == _game.turn) {
      final targets = _game.legalTargetsFrom(sq).toSet();
      setState(() {
        _selectedSquare = sq;
        _legalTargets = targets;
      });
    } else {
      setState(() {
        _selectedSquare = null;
        _legalTargets = const {};
      });
    }
  }

  void _applyMove(
    String from,
    String to, {
    String? promotion,
    bool isAiMove = false,
  }) {
    final wasCapture = _game.pieceAt(to) != null;
    final ok = _game.makeMove(from, to, promotion: promotion);
    if (!ok) return;

    if (_game.isGameOver) {
      _sound.play(GameSound.win);
      HapticsService.instance.win();
      StatsService.instance.recordGame(
        'chess',
        won: _game.winner == _game.humanColor,
      );
    } else if (_game.inCheck || wasCapture) {
      _sound.play(GameSound.hit);
      HapticsService.instance.impact();
    } else {
      _sound.play(GameSound.move);
      HapticsService.instance.lightTap();
    }

    setState(() {
      _selectedSquare = null;
      _legalTargets = const {};
      _clearHint();
    });
    _persist();
    if (!isAiMove) _scheduleAiIfNeeded();
  }

  Future<String?> _pickPromotionPiece() {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final pieceColor = _game.isWhiteTurn ? ch.Color.WHITE : ch.Color.BLACK;
    final options = <(String, ch.PieceType, String)>[
      ('q', ch.PieceType.QUEEN, en ? 'Queen' : 'وزیر'),
      ('r', ch.PieceType.ROOK, en ? 'Rook' : 'رخ'),
      ('b', ch.PieceType.BISHOP, en ? 'Bishop' : 'فیل'),
      ('n', ch.PieceType.KNIGHT, en ? 'Knight' : 'اسب'),
    ];
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        title: Text(
          en ? 'Promote Pawn' : 'ارتقای سرباز',
          style: TextStyle(color: c.textPrimary, fontSize: 16),
        ),
        content: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (final opt in options)
              InkWell(
                key: ValueKey('promo_${opt.$1}'),
                onTap: () => Navigator.of(ctx).pop(opt.$1),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ChessPieceWidget(
                        type: opt.$2,
                        color: pieceColor,
                        style: _visualSettings.pieceStyle,
                        colorSet: _visualSettings.pieceColorSet,
                        size: 40,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        opt.$3,
                        style: TextStyle(fontSize: 11, color: c.textPrimary),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _handleUndo() {
    _cancelAi();
    if (_game.undo()) {
      _sound.play(GameSound.undo);
      HapticsService.instance.lightTap();
      setState(() {
        _selectedSquare = null;
        _legalTargets = const {};
        _clearHint();
      });
      _persist();
      _scheduleAiIfNeeded();
    }
  }

  Future<void> _confirmEndGame() async {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        title: Text(
          en ? 'End Game & Start New' : 'پایان بازی و شروع جدید',
          style: TextStyle(color: c.textPrimary, fontSize: 16),
        ),
        content: Text(
          en
              ? 'This will close the current game and clear its saved progress.'
              : 'بازی فعلی بسته می‌شود و ذخیره آن پاک خواهد شد. مطمئن هستید؟',
          style: TextStyle(color: c.textMuted, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(en ? 'Cancel' : 'انصراف'),
          ),
          ElevatedButton(
            key: const ValueKey('chess_confirm_end_button'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: c.danger,
              foregroundColor: Colors.white,
            ),
            child: Text(en ? 'End Game' : 'پایان بازی'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _cancelAi();
    PrefsService.instance.clearChessSession();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final topColor = _flipped ? ch.Color.WHITE : ch.Color.BLACK;
    final bottomColor = _flipped ? ch.Color.BLACK : ch.Color.WHITE;

    final topCaptured = _game.capturedPiecesBy(topColor);
    final bottomCaptured = _game.capturedPiecesBy(bottomColor);
    final topAdvantage = _game.materialAdvantageFor(topColor);
    final bottomAdvantage = _game.materialAdvantageFor(bottomColor);

    final topLabel = _game.vsAi
        ? (topColor == ch.Color.WHITE
            ? (en ? 'AI (White)' : 'هوش (سفید)')
            : (en ? 'AI (Black)' : 'هوش (مشکی)'))
        : (topColor == ch.Color.WHITE
            ? (en ? 'White' : 'سفید')
            : (en ? 'Black' : 'مشکی'));
    final bottomLabel = _game.vsAi
        ? (bottomColor == ch.Color.WHITE
            ? (en ? 'White (You)' : 'سفید (شما)')
            : (en ? 'Black (You)' : 'مشکی (شما)'))
        : (bottomColor == ch.Color.WHITE
            ? (en ? 'White' : 'سفید')
            : (en ? 'Black' : 'مشکی'));

    String status;
    if (_game.inCheckmate) {
      status = _game.winner == ch.Color.WHITE
          ? (en ? 'Checkmate! White wins' : 'کیش و مات! سفید برنده شد')
          : (en ? 'Checkmate! Black wins' : 'کیش و مات! مشکی برنده شد');
    } else if (_game.inStalemate) {
      status = en ? 'Stalemate — Draw' : 'پات — مساوی';
    } else if (_game.inDraw) {
      status = en ? 'Draw' : 'مساوی';
    } else if (_aiThinking) {
      status = en ? 'AI is thinking...' : 'هوش مصنوعی در حال فکر کردن...';
    } else if (_game.inCheck) {
      status = _game.isWhiteTurn
          ? (en ? 'Check! White to move' : 'کیش! نوبت سفید')
          : (en ? 'Check! Black to move' : 'کیش! نوبت مشکی');
    } else {
      status = _game.isWhiteTurn
          ? (en ? 'White to move' : 'نوبت سفید')
          : (en ? 'Black to move' : 'نوبت مشکی');
    }

    return Scaffold(
      backgroundColor: c.bgBottom,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: en ? 'Back' : 'بازگشت',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.arrow_back_rounded, color: c.accentStrong),
                  ),
                  Expanded(
                    child: Text(
                      en ? 'Chess' : 'شطرنج',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('chess_style_button'),
                    tooltip: en ? 'Piece & Board Style' : 'استایل مهره و صفحه',
                    onPressed: _openStylePicker,
                    icon: Icon(Icons.palette_rounded, color: c.accentStrong),
                  ),
                  IconButton(
                    tooltip: _sound.isMuted ? 'Unmute' : 'Mute',
                    onPressed: () => setState(() => _sound.toggleMute()),
                    icon: Icon(
                      _sound.isMuted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      color: c.accentStrong,
                    ),
                  ),
                  TextButton.icon(
                    key: const ValueKey('chess_end_game_button'),
                    onPressed: _confirmEndGame,
                    icon: Icon(
                      Icons.exit_to_app_rounded,
                      size: 16,
                      color: c.danger,
                    ),
                    label: Text(
                      en ? 'End' : 'پایان',
                      style: TextStyle(fontSize: 12, color: c.danger),
                    ),
                  ),
                ],
              ),
              _CapturedStrip(
                label: topLabel,
                captured: topCaptured,
                victimColor: bottomColor,
                advantage: topAdvantage,
                active: !_game.isGameOver && _game.turn == topColor,
                thinking: _aiThinking && _game.turn == topColor,
                colors: c,
                visualSettings: _visualSettings,
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Center(
                  child: ChessBoardWidget(
                    game: _game,
                    selectedSquare: _selectedSquare,
                    legalTargets: _legalTargets,
                    inputEnabled: !_aiThinking && _game.isHumanTurn,
                    visualSettings: _visualSettings,
                    flipped: _flipped,
                    hintFrom: _hintFrom,
                    hintTo: _hintTo,
                    onTapSquare: _handleTapSquare,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              _CapturedStrip(
                label: bottomLabel,
                captured: bottomCaptured,
                victimColor: topColor,
                advantage: bottomAdvantage,
                active: !_game.isGameOver && _game.turn == bottomColor,
                thinking: false,
                colors: c,
                visualSettings: _visualSettings,
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.borderStrong),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_aiThinking) ...[
                          SizedBox(
                            width: 13,
                            height: 13,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.0,
                              color: c.accentStrong,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            status,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _game.inCheckmate
                                  ? c.success
                                  : (_game.inCheck ? c.danger : c.textPrimary),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const ValueKey('chess_undo_button'),
                            onPressed: _game.canUndo ? _handleUndo : null,
                            icon: const Icon(Icons.undo_rounded, size: 17),
                            label: Text(en ? 'Undo' : 'برگشت'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const ValueKey('chess_hint_button'),
                            onPressed: (!_aiThinking &&
                                    !_hintLoading &&
                                    !_game.isGameOver &&
                                    _game.isHumanTurn)
                                ? _requestHint
                                : null,
                            icon: _hintLoading
                                ? SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 1.8,
                                      color: c.accentStrong,
                                    ),
                                  )
                                : const Icon(
                                    Icons.lightbulb_outline_rounded,
                                    size: 17,
                                  ),
                            label: Text(en ? 'Hint' : 'راهنما'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: ElevatedButton.icon(
                            key: const ValueKey('chess_play_again_button'),
                            onPressed: () {
                              _cancelAi();
                              setState(() {
                                _game.reset();
                                _selectedSquare = null;
                                _legalTargets = const {};
                                _clearHint();
                              });
                              _persist();
                              _scheduleAiIfNeeded();
                            },
                            icon: const Icon(Icons.replay_rounded, size: 17),
                            label: Text(en ? 'New' : 'جدید'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CapturedStrip extends StatelessWidget {
  const _CapturedStrip({
    required this.label,
    required this.captured,
    required this.victimColor,
    required this.advantage,
    required this.active,
    required this.thinking,
    required this.colors,
    required this.visualSettings,
  });

  final String label;
  final List<ch.PieceType> captured;
  final ch.Color victimColor;
  final int advantage;
  final bool active;
  final bool thinking;
  final AppResolvedColors colors;
  final ChessVisualSettings visualSettings;

  @override
  Widget build(BuildContext context) {
    final swatchTop = victimColor == ch.Color.WHITE
        ? visualSettings.pieceColorSet.blackTop
        : visualSettings.pieceColorSet.whiteTop;
    final swatchStroke = victimColor == ch.Color.WHITE
        ? visualSettings.pieceColorSet.blackStroke
        : visualSettings.pieceColorSet.whiteStroke;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: active
            ? colors.accent.withValues(alpha: colors.isDark ? 0.18 : 0.12)
            : colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active ? colors.accentStrong : colors.border,
          width: active ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: swatchTop,
              border: Border.all(color: swatchStroke, width: 1.4),
            ),
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          if (thinking) ...[
            const SizedBox(width: 7),
            SizedBox(
              width: 11,
              height: 11,
              child: CircularProgressIndicator(
                strokeWidth: 1.8,
                color: colors.accentStrong,
              ),
            ),
          ],
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final t in captured)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0.5),
                      child: ChessPieceWidget(
                        type: t,
                        color: victimColor,
                        style: visualSettings.pieceStyle,
                        colorSet: visualSettings.pieceColorSet,
                        size: 18,
                        showShadow: false,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (advantage > 0)
            Container(
              margin: const EdgeInsets.only(right: 4, left: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '+$advantage',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: colors.accentStrong,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
