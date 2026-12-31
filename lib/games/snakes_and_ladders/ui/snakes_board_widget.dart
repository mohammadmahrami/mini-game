import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../engine/snakes_engine.dart';

/// Distinct high-contrast token colors for up to 4 players.
const List<Color> snakesPlayerColors = [
  Color(0xFFE53935), // Red
  Color(0xFF1E88E5), // Blue
  Color(0xFF43A047), // Green
  Color(0xFFFB8C00), // Amber
];

/// Converts a 1..100 board square into `(rowFromTop, colFromLeft)` on a
/// classic 10×10 zigzag board (1 = bottom-left, 10 = bottom-right, 100 = top-left).
(int row, int col) snakesSquareToGrid(int square) {
  final idx = (square - 1).clamp(0, 99);
  final rowFromBottom = idx ~/ 10;
  final colInRow = idx % 10;
  final col = rowFromBottom.isEven ? colInRow : (9 - colInRow);
  final rowFromTop = 9 - rowFromBottom;
  return (rowFromTop, col);
}

/// Interactive visual 10×10 Snakes & Ladders board with custom-painted ladders,
/// curved snakes, crisp English digits (1-100), smoothly animated tokens, and
/// a crisp pulse highlight whenever Challenge Mode shifts the board.
class SnakesBoardWidget extends StatefulWidget {
  const SnakesBoardWidget({
    super.key,
    required this.players,
    required this.links,
    required this.currentPlayerIndex,
    this.shiftGeneration = 0,
  });

  final List<SnakesPlayer> players;
  final List<BoardLink> links;
  final int currentPlayerIndex;
  final int shiftGeneration;

  @override
  State<SnakesBoardWidget> createState() => _SnakesBoardWidgetState();
}

class _SnakesBoardWidgetState extends State<SnakesBoardWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shiftPulse;

  @override
  void initState() {
    super.initState();
    _shiftPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
  }

  @override
  void didUpdateWidget(covariant SnakesBoardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shiftGeneration != oldWidget.shiftGeneration) {
      _shiftPulse.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shiftPulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.borderStrong, width: 1.8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: c.isDark ? 0.42 : 0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final boardSize = constraints.maxWidth;
              final cellSize = boardSize / 10.0;

              final bySquare = <int, List<SnakesPlayer>>{};
              for (final p in widget.players) {
                if (p.position > 0) {
                  bySquare.putIfAbsent(p.position, () => []).add(p);
                }
              }

              return Stack(
                children: [
                  RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: _shiftPulse,
                      builder: (_, _) {
                        final raw = _shiftPulse.value;
                        final flash = _shiftPulse.isAnimating
                            ? math.sin(raw * math.pi)
                            : 0.0;
                        return CustomPaint(
                          size: Size.square(boardSize),
                          painter: _SnakesBoardPainter(
                            colors: c,
                            links: widget.links,
                            shiftHighlight: flash,
                          ),
                        );
                      },
                    ),
                  ),
                  for (final p in widget.players)
                    if (p.position > 0)
                      _buildAnimatedToken(
                        p: p,
                        cellSize: cellSize,
                        occupants: bySquare[p.position] ?? [p],
                        isActive: p.id == widget.currentPlayerIndex,
                      ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedToken({
    required SnakesPlayer p,
    required double cellSize,
    required List<SnakesPlayer> occupants,
    required bool isActive,
  }) {
    final (row, col) = snakesSquareToGrid(p.position);
    final slot = occupants.indexOf(p);
    final count = occupants.length;
    final tokenSize = count > 1 ? cellSize * 0.44 : cellSize * 0.60;

    double dx = 0;
    double dy = 0;
    if (count == 2) {
      dx = (slot == 0 ? -0.22 : 0.22) * cellSize;
    } else if (count >= 3) {
      dx = (slot.isEven ? -0.22 : 0.22) * cellSize;
      dy = (slot < 2 ? -0.22 : 0.22) * cellSize;
    }

    final left = col * cellSize + (cellSize - tokenSize) / 2 + dx;
    final top = row * cellSize + (cellSize - tokenSize) / 2 + dy;
    final color = snakesPlayerColors[p.id % snakesPlayerColors.length];

    return AnimatedPositioned(
      key: ValueKey('snakes_token_${p.id}'),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOutCubic,
      left: left,
      top: top,
      width: tokenSize,
      height: tokenSize,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.3, -0.3),
            colors: [
              Color.lerp(color, Colors.white, 0.38)!,
              color,
              Color.lerp(color, Colors.black, 0.28)!,
            ],
          ),
          border: Border.all(
            color: isActive ? const Color(0xFFFFE082) : Colors.white,
            width: isActive ? 2.4 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.42),
              blurRadius: isActive ? 5 : 2.5,
              offset: const Offset(0, 1.8),
            ),
          ],
        ),
        child: Center(
          child: Text(
            '${p.id + 1}',
            style: TextStyle(
              fontSize: tokenSize * 0.50,
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: Colors.white,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}

class _SnakesBoardPainter extends CustomPainter {
  _SnakesBoardPainter({
    required this.colors,
    required this.links,
    this.shiftHighlight = 0.0,
  });

  final AppResolvedColors colors;
  final List<BoardLink> links;
  final double shiftHighlight;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 10.0;
    final cellA = colors.isDark
        ? Color.lerp(colors.surface, colors.surfaceElevated, 0.42)!
        : const Color(0xFFFFFCF5);
    final cellB = colors.isDark
        ? Color.lerp(colors.surfaceMuted, colors.accent, 0.11)!
        : Color.lerp(const Color(0xFFF0E4CE), colors.accent, 0.10)!;

    final gridPaint = Paint()
      ..color =
          colors.borderStrong.withValues(alpha: colors.isDark ? 0.38 : 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75;

    final endpointSet = shiftHighlight > 0.01
        ? <int>{for (final l in links) l.from}
        : const <int>{};

    // 1. Draw 10x10 cells with crisp English numerals (1..100)
    for (var sq = 1; sq <= 100; sq++) {
      final (row, col) = snakesSquareToGrid(sq);
      final rect = Rect.fromLTWH(col * cell, row * cell, cell, cell);
      final isGoal = sq == 100;
      final isStart = sq == 1;

      Color fill = (row + col).isEven ? cellA : cellB;
      if (isGoal) {
        fill = colors.accent.withValues(alpha: colors.isDark ? 0.45 : 0.34);
      } else if (isStart) {
        fill = colors.success.withValues(alpha: colors.isDark ? 0.30 : 0.22);
      } else if (endpointSet.contains(sq)) {
        fill = Color.lerp(
          fill,
          colors.accentStrong,
          (0.38 * shiftHighlight).clamp(0.0, 0.45),
        )!;
      }

      canvas.drawRect(rect, Paint()..color = fill);
      canvas.drawRect(rect, gridPaint);

      final tp = TextPainter(
        text: TextSpan(
          text: '$sq',
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: (cell * 0.31).clamp(8.5, 14.5),
            fontWeight:
                (isGoal || isStart) ? FontWeight.w900 : FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
            color: isGoal
                ? colors.accentStrong
                : isStart
                    ? colors.success
                    : colors.textPrimary.withValues(
                        alpha: colors.isDark ? 0.88 : 0.78,
                      ),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(rect.left + 3, rect.top + 2));
    }

    // 2. Draw Ladders
    for (final link in links.where((l) => l.isLadder)) {
      _drawLadder(canvas, cell, link);
    }

    // 3. Draw Snakes
    var snakeIdx = 0;
    for (final link in links.where((l) => l.isSnake)) {
      _drawSnake(canvas, cell, link, snakeIdx++);
    }
  }

  Offset _squareCenter(double cell, int square) {
    final (r, c) = snakesSquareToGrid(square);
    return Offset((c + 0.5) * cell, (r + 0.5) * cell);
  }

  void _drawLadder(Canvas canvas, double cell, BoardLink link) {
    final start = _squareCenter(cell, link.from);
    final end = _squareCenter(cell, link.to);
    final delta = end - start;
    final dist = delta.distance;
    if (dist < 1) return;

    final dir = delta / dist;
    final perp = Offset(-dir.dy, dir.dx);
    final halfWidth = cell * 0.16;

    if (shiftHighlight > 0.01) {
      final glowPaint = Paint()
        ..color = const Color(0xFF4CE09B).withValues(alpha: 0.45 * shiftHighlight)
        ..strokeWidth = (cell * 0.24).clamp(5.0, 10.0)
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(start, end, glowPaint);
    }

    final railPaint = Paint()
      ..color = Color.lerp(
        const Color(0xFF8D5524),
        const Color(0xFFFFE082),
        0.45 * shiftHighlight,
      )!
      ..strokeWidth = (cell * 0.088).clamp(2.4, 4.4)
      ..strokeCap = StrokeCap.round;

    final rungPaint = Paint()
      ..color = const Color(0xFFD49A56)
      ..strokeWidth = (cell * 0.068).clamp(1.9, 3.4)
      ..strokeCap = StrokeCap.round;

    final rungCount = math.max(3, (dist / (cell * 0.45)).floor());
    for (var i = 1; i < rungCount; i++) {
      final t = i / rungCount;
      final center = Offset.lerp(start, end, t)!;
      canvas.drawLine(
        center - perp * halfWidth,
        center + perp * halfWidth,
        rungPaint,
      );
    }

    canvas.drawLine(
      start - perp * halfWidth,
      end - perp * halfWidth,
      railPaint,
    );
    canvas.drawLine(
      start + perp * halfWidth,
      end + perp * halfWidth,
      railPaint,
    );
  }

  void _drawSnake(Canvas canvas, double cell, BoardLink link, int idx) {
    final head = _squareCenter(cell, link.from);
    final tail = _squareCenter(cell, link.to);
    final delta = tail - head;
    final dist = delta.distance;
    if (dist < 1) return;

    final dir = delta / dist;
    final perp = Offset(-dir.dy, dir.dx);
    final wave = cell * 0.42 * (idx.isEven ? 1 : -1);

    final c1 = Offset.lerp(head, tail, 0.33)! + perp * wave;
    final c2 = Offset.lerp(head, tail, 0.66)! - perp * wave;

    final path = Path()
      ..moveTo(head.dx, head.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, tail.dx, tail.dy);

    const snakePalette = [
      Color(0xFFD84315),
      Color(0xFF2E7D32),
      Color(0xFF6A1B9A),
      Color(0xFFC62828),
    ];
    final bodyColor = snakePalette[idx % snakePalette.length];

    if (shiftHighlight > 0.01) {
      canvas.drawPath(
        path,
        Paint()
          ..color =
              const Color(0xFFFFCA28).withValues(alpha: 0.48 * shiftHighlight)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (cell * 0.28).clamp(6.5, 12.0)
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (cell * 0.19).clamp(4.5, 8.5)
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = bodyColor.withValues(alpha: 0.90)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (cell * 0.14).clamp(3.2, 6.2)
        ..strokeCap = StrokeCap.round,
    );

    final headR = (cell * 0.165).clamp(4.2, 7.8);
    canvas.drawCircle(head, headR, Paint()..color = bodyColor);
    final eyeOffset = perp * (headR * 0.42);
    final eyePaint = Paint()..color = Colors.white;
    canvas.drawCircle(head + eyeOffset, headR * 0.27, eyePaint);
    canvas.drawCircle(head - eyeOffset, headR * 0.27, eyePaint);
  }

  @override
  bool shouldRepaint(covariant _SnakesBoardPainter oldDelegate) =>
      oldDelegate.colors.accentId != colors.accentId ||
      oldDelegate.colors.isDark != colors.isDark ||
      oldDelegate.shiftHighlight != shiftHighlight ||
      !listEquals(oldDelegate.links, links);
}
