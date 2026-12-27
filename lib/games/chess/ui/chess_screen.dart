import 'dart:async';

import 'package:chess/chess.dart' as ch;
import 'package:flutter/foundation.dart' show compute;
import 'package:material_ui/material_ui.dart';

import '../../../core/haptics/haptics_service.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/sound/sound_service.dart';
import '../../../core/stats/stats_service.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/theme/app_theme.dart';
import '../engine/chess_engine.dart';
import 'chess_board_widget.dart';

export 'chess_lobby_screen.dart';

/// Active portrait Chess game screen with Isolate Minimax AI, human-like
/// thinking pause (~900ms), pawn promotion dialog, captured pieces strip,
/// undo, haptics, and Local Stats integration.
class ChessGameScreen extends StatefulWidget {
  const ChessGameScreen({
    super.key,
    required this.controller,
  });

  final ChessGameController controller;

  @override
  State<ChessGameScreen> createState() => _ChessGameScreenState();
}

class _ChessGameScreenState extends State<ChessGameScreen> {
  final SoundService _sound = SoundService.instance;
  Timer? _aiTimer;
  int _aiToken = 0;
  bool _aiThinking = false;
  String? _selectedSquare;
  Set<String> _legalTargets = const {};

  ChessGameController get _game => widget.controller;

  @override
  void initState() {
    super.initState();
    _scheduleAiIfNeeded();
  }

  @override
  void dispose() {
    _cancelAi();
    super.dispose();
  }

  void _cancelAi() {
    _aiToken++;
    _aiTimer?.cancel();
    _aiTimer = null;
    _aiThinking = false;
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
    if (_game.turn != ch.Color.BLACK) return;

    final token = _aiToken;
    setState(() => _aiThinking = true);
    _aiTimer = Timer(const Duration(milliseconds: 900), () async {
      if (!mounted || token != _aiToken || _game.isGameOver) return;
      final fen = _game.fen;
      final move = await compute(computeChessAiMoveInIsolate, <String, dynamic>{
        'fen': fen,
        'difficulty': _game.difficulty.storageKey,
      });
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

  Future<void> _handleTapSquare(String sq) async {
    if (_aiThinking || _game.isGameOver) return;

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
        won: _game.winner == ch.Color.WHITE,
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
    });
    _persist();
    if (!isAiMove) _scheduleAiIfNeeded();
  }

  Future<String?> _pickPromotionPiece() {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final isWhite = _game.isWhiteTurn;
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
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        chessPieceGlyph(
                          opt.$2,
                          isWhite ? ch.Color.WHITE : ch.Color.BLACK,
                        ),
                        style: const TextStyle(fontSize: 30),
                      ),
                      const SizedBox(height: 4),
                      Text(opt.$3,
                          style: TextStyle(fontSize: 11, color: c.textPrimary)),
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
      });
      _persist();
    }
  }

  Future<void> _confirmEndGame() async {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        title: Text(en ? 'End Game & Start New' : 'پایان بازی و شروع جدید',
            style: TextStyle(color: c.textPrimary, fontSize: 16)),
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
    final capByWhite = _game.capturedPiecesBy(ch.Color.WHITE);
    final capByBlack = _game.capturedPiecesBy(ch.Color.BLACK);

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
      status = en ? 'AI thinking...' : 'هوش مصنوعی در حال فکر...';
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
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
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
                    icon: Icon(Icons.exit_to_app_rounded,
                        size: 16, color: c.danger),
                    label: Text(
                      en ? 'End' : 'پایان',
                      style: TextStyle(fontSize: 12, color: c.danger),
                    ),
                  ),
                ],
              ),
              _CapturedStrip(
                label: _game.vsAi
                    ? (en ? 'AI (Black)' : 'هوش (مشکی)')
                    : (en ? 'Black' : 'مشکی'),
                captured: capByBlack,
                victimColor: ch.Color.WHITE,
                active: !_game.isGameOver && !_game.isWhiteTurn,
                colors: c,
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Center(
                  child: ChessBoardWidget(
                    game: _game,
                    selectedSquare: _selectedSquare,
                    legalTargets: _legalTargets,
                    inputEnabled: !_aiThinking,
                    onTapSquare: _handleTapSquare,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              _CapturedStrip(
                label: en ? 'White (You)' : 'سفید (شما)',
                captured: capByWhite,
                victimColor: ch.Color.BLACK,
                active: !_game.isGameOver && _game.isWhiteTurn,
                colors: c,
              ),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: c.borderStrong),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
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
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const ValueKey('chess_undo_button'),
                            onPressed: _game.canUndo ? _handleUndo : null,
                            icon: const Icon(Icons.undo_rounded, size: 18),
                            label: Text(en ? 'Undo' : 'برگشت'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            key: const ValueKey('chess_play_again_button'),
                            onPressed: () {
                              _cancelAi();
                              setState(() {
                                _game.reset();
                                _selectedSquare = null;
                                _legalTargets = const {};
                              });
                              _persist();
                            },
                            icon: const Icon(Icons.replay_rounded, size: 18),
                            label: Text(en ? 'New Game' : 'بازی دوباره'),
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
    required this.active,
    required this.colors,
  });

  final String label;
  final List<ch.PieceType> captured;
  final ch.Color victimColor;
  final bool active;
  final AppResolvedColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active
            ? colors.accent.withValues(alpha: colors.isDark ? 0.18 : 0.12)
            : colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: active ? colors.accentStrong : colors.border,
          width: active ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(
                captured.map((t) => chessPieceGlyph(t, victimColor)).join(' '),
                style: TextStyle(fontSize: 14, color: colors.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
