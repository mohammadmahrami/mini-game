import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/board_theme.dart';
import '../utils/persian_text.dart';

/// Fast, snappy 3D-shaded dice pair (~220ms roll) themed to active [BoardPalette].
class DiceTray extends StatefulWidget {
  const DiceTray({
    super.key,
    required this.rolledDice,
    required this.remainingDice,
    required this.rollSequence,
  });

  final List<int> rolledDice;
  final List<int> remainingDice;
  final int rollSequence;

  @override
  State<DiceTray> createState() => _DiceTrayState();
}

class _DiceTrayState extends State<DiceTray>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
  }

  @override
  void didUpdateWidget(covariant DiceTray oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.rollSequence != oldWidget.rollSequence &&
        widget.rolledDice.length == 2) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = BoardThemeScope.of(context);
    final diceColorId = BoardThemeScope.diceColorOf(context);
    final dieColors = DiceColors.of(diceColorId, p);

    if (widget.rolledDice.length != 2) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DieCube(
            value: null,
            isAvailable: false,
            palette: p,
            dieColors: dieColors,
          ),
          const SizedBox(width: 6),
          _DieCube(
            value: null,
            isAvailable: false,
            palette: p,
            dieColors: dieColors,
          ),
        ],
      );
    }

    final d1 = widget.rolledDice[0];
    final d2 = widget.rolledDice[1];
    final isDouble = d1 == d2;

    bool d1Available;
    bool d2Available;
    if (isDouble) {
      d1Available = widget.remainingDice.isNotEmpty;
      d2Available = widget.remainingDice.length >= 2;
    } else {
      d1Available = widget.remainingDice.contains(d1);
      d2Available = widget.remainingDice.contains(d2);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final eased = Curves.easeOutCubic.transform(t);
        final angle1 = (1 - eased) * math.pi * 1.25;
        final angle2 = -(1 - eased) * math.pi * 1.4;
        final bounce = 1.0 + math.sin(t * math.pi) * 0.16;
        final lift = -math.sin(t * math.pi) * 4.0;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(
              offset: Offset(0, lift),
              child: Transform.rotate(
                angle: angle1,
                child: Transform.scale(
                  scale: t == 0 ? 1.0 : bounce,
                  child: _DieCube(
                    value: d1,
                    isAvailable: d1Available,
                    palette: p,
                    dieColors: dieColors,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Transform.translate(
              offset: Offset(0, lift * 0.8),
              child: Transform.rotate(
                angle: angle2,
                child: Transform.scale(
                  scale: t == 0 ? 1.0 : bounce,
                  child: _DieCube(
                    value: d2,
                    isAvailable: d2Available,
                    palette: p,
                    dieColors: dieColors,
                  ),
                ),
              ),
            ),
            if (isDouble && widget.remainingDice.isNotEmpty) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: p.goldAccent.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: p.goldBright, width: 1.1),
                ),
                child: Text(
                  'جفت ${toPersianDigits(widget.remainingDice.length)}',
                  style: TextStyle(
                    color: p.goldBright,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _DieCube extends StatelessWidget {
  const _DieCube({
    required this.value,
    required this.isAvailable,
    required this.palette,
    required this.dieColors,
  });

  final int? value;
  final bool isAvailable;
  final BoardPalette palette;
  final DiceColorPalette dieColors;

  @override
  Widget build(BuildContext context) {
    final opacity = value == null ? 0.38 : (isAvailable ? 1.0 : 0.34);
    return AnimatedOpacity(
      opacity: opacity,
      duration: const Duration(milliseconds: 110),
      child: Container(
        width: 33,
        height: 33,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [dieColors.top, dieColors.mid, dieColors.bottom],
          ),
          border: Border.all(
            color: isAvailable ? palette.goldBright : palette.ivoryRim,
            width: isAvailable ? 1.5 : 1.0,
          ),
          boxShadow: isAvailable
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.48),
                    blurRadius: 3.5,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: value == null
            ? Center(
                child: Text(
                  '؟',
                  style: TextStyle(
                    color: dieColors.pipColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              )
            : CustomPaint(
                painter: _DiePipsPainter(value!, dieColors),
              ),
      ),
    );
  }
}

class _DiePipsPainter extends CustomPainter {
  const _DiePipsPainter(this.value, this.dieColors);

  final int value;
  final DiceColorPalette dieColors;

  @override
  void paint(Canvas canvas, Size size) {
    final pipColor = value == 1 ? dieColors.onePipColor : dieColors.pipColor;
    final pipPaint = Paint()..color = pipColor;

    final r = size.width * (value == 1 ? 0.125 : 0.095);
    final c = size.width * 0.5;
    final lo = size.width * 0.25;
    final hi = size.width * 0.75;

    void dot(double x, double y) => canvas.drawCircle(Offset(x, y), r, pipPaint);

    switch (value) {
      case 1:
        dot(c, c);
      case 2:
        dot(lo, lo);
        dot(hi, hi);
      case 3:
        dot(lo, lo);
        dot(c, c);
        dot(hi, hi);
      case 4:
        dot(lo, lo);
        dot(hi, lo);
        dot(lo, hi);
        dot(hi, hi);
      case 5:
        dot(lo, lo);
        dot(hi, lo);
        dot(c, c);
        dot(lo, hi);
        dot(hi, hi);
      case 6:
        dot(lo, lo);
        dot(hi, lo);
        dot(lo, c);
        dot(hi, c);
        dot(lo, hi);
        dot(hi, hi);
    }
  }

  @override
  bool shouldRepaint(covariant _DiePipsPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.dieColors.pipColor != dieColors.pipColor ||
      oldDelegate.dieColors.onePipColor != dieColors.onePipColor;
}

/// Reusable single 3D-shaded die shared across Mini Game's portrait games
/// (Snakes & Ladders, Mensch) using the user's selected [DiceColorId].
class DieWidget extends StatelessWidget {
  const DieWidget({
    super.key,
    required this.value,
    this.size = 44,
  });

  final int value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = BoardThemeScope.of(context);
    final diceColorId = BoardThemeScope.diceColorOf(context);
    final dieColors = DiceColors.of(diceColorId, p);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [dieColors.top, dieColors.mid, dieColors.bottom],
        ),
        border: Border.all(
          color: p.goldBright,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.38),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _DiePipsPainter(value.clamp(1, 6), dieColors),
      ),
    );
  }
}
