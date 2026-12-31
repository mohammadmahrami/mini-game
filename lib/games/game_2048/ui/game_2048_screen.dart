import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/haptics/haptics_service.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/sound/sound_service.dart';
import '../../../core/stats/stats_service.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/liquid_glass.dart';
import '../../../core/widgets/saved_game_card.dart';
import '../../../core/widgets/win_confetti.dart';
import '../engine/game_2048_engine.dart';

/// Silky-smooth offline 2048 game with Liquid Glass styling, swipe controls,
/// Desktop/Web Arrow & WASD keyboard support, undo 1 step, best score
/// persistence, and confetti burst on reaching 2048.
class Game2048Screen extends StatefulWidget {
  const Game2048Screen({super.key, this.initialController});

  final Game2048Controller? initialController;

  /// Maps physical Arrow keys and `WASD` to board [MoveDirection]s.
  /// Because the 4×4 grid renders in physical LTR coordinates regardless of
  /// app locale, Left always slides physically left and Right physically right.
  static MoveDirection? directionForKey(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      return MoveDirection.left;
    }
    if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.keyD) {
      return MoveDirection.right;
    }
    if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.keyW) {
      return MoveDirection.up;
    }
    if (key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.keyS) {
      return MoveDirection.down;
    }
    return null;
  }

  @override
  State<Game2048Screen> createState() => _Game2048ScreenState();
}

class _Game2048ScreenState extends State<Game2048Screen> {
  late Game2048Controller _game;
  final SoundService _sound = SoundService.instance;
  final FocusNode _focusNode = FocusNode(debugLabel: 'Game2048KeyboardFocus');
  bool _celebrated2048 = false;
  bool _recordedGameOver = false;
  Offset _dragStart = Offset.zero;

  @override
  void initState() {
    super.initState();
    _game = widget.initialController ?? Game2048Controller();
    if (widget.initialController == null) {
      _restoreSaved();
    }
  }

  @override
  void didUpdateWidget(covariant Game2048Screen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialController != null &&
        widget.initialController != oldWidget.initialController) {
      _game = widget.initialController!;
      _celebrated2048 = _game.hasWon;
      _recordedGameOver = _game.isGameOver;
    }
    if (!_focusNode.hasFocus) {
      _focusNode.requestFocus();
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final dir = Game2048Screen.directionForKey(event.logicalKey);
    if (dir == null) return KeyEventResult.ignored;
    _performMove(dir);
    return KeyEventResult.handled;
  }

  Future<void> _restoreSaved() async {
    final best = await PrefsService.instance.load2048BestScore();
    final raw = await PrefsService.instance.load2048SessionJson();
    final restored = Game2048Controller.tryDecodeJson(raw, fallbackBest: best);
    if (!mounted) return;
    setState(() {
      _game = restored ?? Game2048Controller(bestScore: best);
      _celebrated2048 = _game.hasWon;
    });
  }

  void _persist() {
    PrefsService.instance.save2048BestScore(_game.bestScore);
    PrefsService.instance.save2048SessionJson(_game.encodeJson());
  }

  Future<void> _confirmDeleteSaved() async {
    final ok = await confirmDeleteSavedGame(context);
    if (!ok || !mounted) return;
    await PrefsService.instance.clear2048Session();
    _celebrated2048 = false;
    _recordedGameOver = false;
    setState(() => _game.reset());
  }

  void _performMove(MoveDirection dir) {
    final moved = _game.move(dir);
    if (!moved) return;

    _sound.play(GameSound.move);
    HapticsService.instance.lightTap();

    if (_game.hasWon && !_celebrated2048) {
      _celebrated2048 = true;
      _sound.play(GameSound.win);
      HapticsService.instance.win();
      StatsService.instance.recordGame('game_2048', won: true);
    } else if (_game.isGameOver && !_recordedGameOver) {
      _recordedGameOver = true;
      StatsService.instance.recordGame('game_2048', won: false);
    }

    setState(() {});
    _persist();
  }

  Color _tileBg(int value, bool isDark) {
    switch (value) {
      case 0:
        return isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFE5DED1);
      case 2:
        return isDark ? const Color(0xFF3A3530) : const Color(0xFFEEE4DA);
      case 4:
        return isDark ? const Color(0xFF4C4338) : const Color(0xFFEDE0C8);
      case 8:
        return const Color(0xFFF2B179);
      case 16:
        return const Color(0xFFF59563);
      case 32:
        return const Color(0xFFF67C5F);
      case 64:
        return const Color(0xFFF65E3B);
      case 128:
        return const Color(0xFFEDCF72);
      case 256:
        return const Color(0xFFEDCC61);
      case 512:
        return const Color(0xFFEDC850);
      case 1024:
        return const Color(0xFFEDC53F);
      default:
        return const Color(0xFFEDC22E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);

    return Scaffold(
      backgroundColor: c.bgBottom,
      body: Focus(
        key: const ValueKey('g2048_keyboard_focus'),
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            if (!_focusNode.hasFocus) _focusNode.requestFocus();
          },
          child: Stack(
            children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      LiquidGlassIconButton(
                        key: const ValueKey('g2048_back_button'),
                        icon: Icons.arrow_back_rounded,
                        tooltip: en ? 'Back' : 'بازگشت',
                        size: 38,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '2048',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: c.accentStrong,
                          ),
                        ),
                      ),
                      _ScorePill(
                        label: en ? 'SCORE' : 'امتیاز',
                        value: _game.score,
                        colors: c,
                      ),
                      const SizedBox(width: 8),
                      _ScorePill(
                        label: en ? 'BEST' : 'رکورد',
                        value: _game.bestScore,
                        colors: c,
                      ),
                      const SizedBox(width: 6),
                      LiquidGlassIconButton(
                        key: const ValueKey('g2048_delete_saved_button'),
                        icon: Icons.delete_outline_rounded,
                        tooltip:
                            en ? 'Delete Saved Game' : 'حذف بازی ذخیره‌شده',
                        color: c.danger,
                        size: 36,
                        onTap: _confirmDeleteSaved,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Center(
                      child: GestureDetector(
                        onPanStart: (d) => _dragStart = d.localPosition,
                        onPanEnd: (d) {
                          final v = d.velocity.pixelsPerSecond;
                          if (v.distance < 120) return;
                          if (v.dx.abs() > v.dy.abs()) {
                            _performMove(
                              v.dx > 0 ? MoveDirection.right : MoveDirection.left,
                            );
                          } else {
                            _performMove(
                              v.dy > 0 ? MoveDirection.down : MoveDirection.up,
                            );
                          }
                        },
                        onPanUpdate: (d) {
                          final delta = d.localPosition - _dragStart;
                          if (delta.distance > 42) {
                            _dragStart = d.localPosition;
                            if (delta.dx.abs() > delta.dy.abs()) {
                              _performMove(
                                delta.dx > 0
                                    ? MoveDirection.right
                                    : MoveDirection.left,
                              );
                            } else {
                              _performMove(
                                delta.dy > 0
                                    ? MoveDirection.down
                                    : MoveDirection.up,
                              );
                            }
                          }
                        },
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: LiquidGlassCard(
                            padding: const EdgeInsets.all(8),
                            borderRadius: 20,
                            enableBlur: false,
                            child: RepaintBoundary(
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Column(
                                  children: [
                                    for (var r = 0; r < 4; r++)
                                      Expanded(
                                        child: Row(
                                          children: [
                                            for (var col = 0; col < 4; col++)
                                              Expanded(
                                                child: _buildTile(
                                                  _game.cellAt(r, col),
                                                  c,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_game.isGameOver)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        en ? 'No moves left — Game Over!' : 'حرکتی باقی نماند!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: c.danger,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('g2048_undo_button'),
                          onPressed: _game.canUndo
                              ? () {
                                  _game.undo();
                                  HapticsService.instance.lightTap();
                                  setState(() {});
                                  _persist();
                                }
                              : null,
                          icon: const Icon(Icons.undo_rounded, size: 18),
                          label: Text(en ? 'Undo' : 'برگشت'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          key: const ValueKey('g2048_restart_button'),
                          onPressed: () {
                            _celebrated2048 = false;
                            _recordedGameOver = false;
                            setState(() => _game.reset());
                            _persist();
                          },
                          icon: const Icon(Icons.replay_rounded, size: 18),
                          label: Text(en ? 'New Game' : 'شروع دوباره'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          WinConfettiOverlay(active: _game.hasWon && _celebrated2048),
        ],
          ),
        ),
      ),
    );
  }

  Widget _buildTile(int value, AppResolvedColors c) {
    final bg = _tileBg(value, c.isDark);
    final fg = value <= 4
        ? (c.isDark ? Colors.white : const Color(0xFF4A423A))
        : Colors.white;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 110),
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Center(
        child: value == 0
            ? const SizedBox.shrink()
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    '$value',
                    style: TextStyle(
                      fontSize: value >= 1024 ? 22 : (value >= 128 ? 26 : 30),
                      fontWeight: FontWeight.w900,
                      color: fg,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({
    required this.label,
    required this.value,
    required this.colors,
  });

  final String label;
  final int value;
  final AppResolvedColors colors;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      borderRadius: 12,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      enableBlur: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: colors.textMuted,
            ),
          ),
          Text(
            '$value',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: colors.accentStrong,
            ),
          ),
        ],
      ),
    );
  }
}
