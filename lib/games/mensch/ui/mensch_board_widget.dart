import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../engine/mensch_engine.dart';

/// Four classic Mensch colors: Red, Green, Yellow, Blue.
const List<Color> menschColors = [
  Color(0xFFE53935), // 0: Red (top-left)
  Color(0xFF43A047), // 1: Green (top-right)
  Color(0xFFF9A825), // 2: Yellow (bottom-right)
  Color(0xFF1E88E5), // 3: Blue (bottom-left)
];

/// Clockwise 40-square outer track coordinates `(row, col)` on an 11×11 grid.
const List<(int, int)> menschTrackCoords = [
  (4, 0), (4, 1), (4, 2), (4, 3), (4, 4),
  (3, 4), (2, 4), (1, 4), (0, 4), (0, 5),
  (0, 6), (1, 6), (2, 6), (3, 6), (4, 6),
  (4, 7), (4, 8), (4, 9), (4, 10), (5, 10),
  (6, 10), (6, 9), (6, 8), (6, 7), (6, 6),
  (7, 6), (8, 6), (9, 6), (10, 6), (10, 5),
  (10, 4), (9, 4), (8, 4), (7, 4), (6, 4),
  (6, 3), (6, 2), (6, 1), (6, 0), (5, 0),
];

/// Home column coordinates (4 slots per color, progress 40..43).
const List<List<(int, int)>> menschHomeCoords = [
  [(5, 1), (5, 2), (5, 3), (5, 4)], // Red
  [(1, 5), (2, 5), (3, 5), (4, 5)], // Green
  [(5, 9), (5, 8), (5, 7), (5, 6)], // Yellow
  [(9, 5), (8, 5), (7, 5), (6, 5)], // Blue
];

/// Yard coordinates (4 slots per color, progress -1).
const List<List<(int, int)>> menschYardCoords = [
  [(0, 0), (0, 1), (1, 0), (1, 1)], // Red
  [(0, 9), (0, 10), (1, 9), (1, 10)], // Green
  [(9, 9), (9, 10), (10, 9), (10, 10)], // Yellow
  [(9, 0), (9, 1), (10, 0), (10, 1)], // Blue
];

/// Interactive 11×11 Mensch / Ludo board with crisp track contrast, safe-square
/// stars, pulsing movable pawns, and clean **non-overlapping** multi-pawn layout
/// when several pawns share the same square.
class MenschBoardWidget extends StatelessWidget {
  const MenschBoardWidget({
    super.key,
    required this.game,
    required this.onTapPawn,
  });

  final MenschGameController game;
  final void Function(int pawnIndex) onTapPawn;

  (int row, int col) _coordOf(MenschPlayer player, int pawnIndex) {
    final prog = player.pawns[pawnIndex];
    if (prog == -1) {
      return menschYardCoords[player.colorIndex][pawnIndex];
    } else if (prog < menschTrackLength) {
      final globalIdx = player.globalTrackIndexOf(prog);
      return menschTrackCoords[globalIdx];
    } else {
      final homeIdx = (prog - menschTrackLength).clamp(0, 3);
      return menschHomeCoords[player.colorIndex][homeIdx];
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final isHumanSelecting =
        game.phase == MenschPhase.selectingPawn && !game.currentPlayer.isAi;
    final movableSet =
        isHumanSelecting ? game.legalPawnIndices.toSet() : const <int>{};

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.borderStrong, width: 1.8),
          color: c.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: c.isDark ? 0.5 : 0.14),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final boardSize = constraints.maxWidth;
              final cell = boardSize / 11.0;

              final pawns = <({
                MenschPlayer player,
                int pawnIndex,
                bool movable,
                (int, int) coord,
              })>[];
              final groupedByCoord =
                  <(int, int), List<({int playerId, int pawnIndex})>>{};

              for (final p in game.players) {
                for (var pi = 0; pi < p.pawns.length; pi++) {
                  final coord = _coordOf(p, pi);
                  final movable = p.id == game.currentPlayerIndex &&
                      movableSet.contains(pi);
                  pawns.add((
                    player: p,
                    pawnIndex: pi,
                    movable: movable,
                    coord: coord,
                  ));
                  groupedByCoord
                      .putIfAbsent(coord, () => [])
                      .add((playerId: p.id, pawnIndex: pi));
                }
              }
              pawns.sort((a, b) => (a.movable ? 1 : 0) - (b.movable ? 1 : 0));

              return Stack(
                children: [
                  RepaintBoundary(
                    child: CustomPaint(
                      size: Size.square(boardSize),
                      painter: _MenschBoardPainter(
                        colors: c,
                        safeSquaresEnabled: game.safeSquaresEnabled,
                      ),
                    ),
                  ),
                  for (final entry in pawns)
                    _buildPawn(
                      player: entry.player,
                      pawnIndex: entry.pawnIndex,
                      movable: entry.movable,
                      coord: entry.coord,
                      occupants: groupedByCoord[entry.coord] ?? const [],
                      cell: cell,
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPawn({
    required MenschPlayer player,
    required int pawnIndex,
    required bool movable,
    required (int, int) coord,
    required List<({int playerId, int pawnIndex})> occupants,
    required double cell,
  }) {
    final count = occupants.length;
    final slot = occupants.indexWhere(
      (o) => o.playerId == player.id && o.pawnIndex == pawnIndex,
    );

    final double baseSize = count > 1 ? cell * 0.48 : cell * 0.68;
    final double tokenSize = movable
        ? (count > 1 ? cell * 0.54 : cell * 0.80)
        : baseSize;

    // Fan out multiple pawns sharing the same square so all stay visible & tappable.
    double dx = 0;
    double dy = 0;
    if (count == 2) {
      dx = (slot == 0 ? -0.22 : 0.22) * cell;
    } else if (count == 3) {
      if (slot == 0) {
        dy = -0.20 * cell;
      } else {
        dx = (slot == 1 ? -0.22 : 0.22) * cell;
        dy = 0.18 * cell;
      }
    } else if (count >= 4) {
      dx = (slot.isEven ? -0.22 : 0.22) * cell;
      dy = (slot < 2 ? -0.22 : 0.22) * cell;
    }

    final left = coord.$2 * cell + (cell - tokenSize) / 2 + dx;
    final top = coord.$1 * cell + (cell - tokenSize) / 2 + dy;
    final baseColor = menschColors[player.colorIndex % 4];

    return AnimatedPositioned(
      key: ValueKey('mensch_pawn_${player.id}_$pawnIndex'),
      duration: const Duration(milliseconds: 210),
      curve: Curves.easeOutCubic,
      left: left,
      top: top,
      width: tokenSize,
      height: tokenSize,
      child: GestureDetector(
        onTap: movable ? () => onTapPawn(pawnIndex) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(-0.3, -0.35),
              colors: [
                Color.lerp(baseColor, Colors.white, 0.42)!,
                baseColor,
                Color.lerp(baseColor, Colors.black, 0.30)!,
              ],
            ),
            border: Border.all(
              color: movable ? const Color(0xFFFFEE58) : Colors.white,
              width: movable ? 2.6 : 1.5,
            ),
            boxShadow: [
              if (movable)
                BoxShadow(
                  color: const Color(0xFFFFD54F).withValues(alpha: 0.78),
                  blurRadius: 10,
                  spreadRadius: 1.5,
                ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.42),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: tokenSize * 0.32,
              height: tokenSize * 0.32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.55),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenschBoardPainter extends CustomPainter {
  _MenschBoardPainter({
    required this.colors,
    required this.safeSquaresEnabled,
  });

  final AppResolvedColors colors;
  final bool safeSquaresEnabled;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 11.0;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = colors.surfaceMuted,
    );

    // 1. Corner yards
    for (var colorIdx = 0; colorIdx < 4; colorIdx++) {
      final baseColor = menschColors[colorIdx];
      for (final (r, c) in menschYardCoords[colorIdx]) {
        final center = Offset((c + 0.5) * cell, (r + 0.5) * cell);
        canvas.drawCircle(
          center,
          cell * 0.44,
          Paint()
            ..color = baseColor.withValues(alpha: colors.isDark ? 0.34 : 0.22),
        );
        canvas.drawCircle(
          center,
          cell * 0.44,
          Paint()
            ..color = baseColor.withValues(alpha: 0.88)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.7,
        );
      }
    }

    // 2. Outer 40-square track with crisp high-contrast rims
    final trackFill = colors.isDark ? colors.surfaceElevated : Colors.white;
    final trackStroke = Paint()
      ..color = colors.isDark
          ? colors.borderStrong.withValues(alpha: 0.85)
          : const Color(0xFF9E9280)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;

    for (var i = 0; i < menschTrackCoords.length; i++) {
      final (r, c) = menschTrackCoords[i];
      final center = Offset((c + 0.5) * cell, (r + 0.5) * cell);
      final isStart = i % 10 == 0;
      final fillColor = isStart
          ? menschColors[i ~/ 10].withValues(alpha: colors.isDark ? 0.44 : 0.34)
          : trackFill;

      canvas.drawCircle(center, cell * 0.42, Paint()..color = fillColor);
      canvas.drawCircle(center, cell * 0.42, trackStroke);

      if (safeSquaresEnabled && isStart) {
        final tp = TextPainter(
          text: TextSpan(
            text: '★',
            style: TextStyle(
              fontSize: cell * 0.38,
              color: menschColors[i ~/ 10],
              height: 1.0,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
        );
      }
    }

    // 3. Colored home finish columns
    for (var colorIdx = 0; colorIdx < 4; colorIdx++) {
      final baseColor = menschColors[colorIdx];
      for (final (r, c) in menschHomeCoords[colorIdx]) {
        final center = Offset((c + 0.5) * cell, (r + 0.5) * cell);
        canvas.drawCircle(
          center,
          cell * 0.40,
          Paint()
            ..color = baseColor.withValues(alpha: colors.isDark ? 0.40 : 0.30),
        );
        canvas.drawCircle(
          center,
          cell * 0.40,
          Paint()
            ..color = baseColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }

    // 4. Center emblem
    final center = Offset(5.5 * cell, 5.5 * cell);
    canvas.drawCircle(
      center,
      cell * 0.46,
      Paint()..color = colors.accent.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      center,
      cell * 0.46,
      Paint()
        ..color = colors.accentStrong
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
  }

  @override
  bool shouldRepaint(covariant _MenschBoardPainter oldDelegate) =>
      oldDelegate.colors != colors ||
      oldDelegate.safeSquaresEnabled != safeSquaresEnabled;
}
