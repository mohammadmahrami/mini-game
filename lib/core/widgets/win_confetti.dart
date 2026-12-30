import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Ultra-lightweight 120Hz confetti particle burst overlay for wins.
/// Zero external packages; automatically cleans up after [duration].
class WinConfettiOverlay extends StatefulWidget {
  const WinConfettiOverlay({
    super.key,
    this.active = true,
    this.duration = const Duration(milliseconds: 1800),
  });

  final bool active;
  final Duration duration;

  @override
  State<WinConfettiOverlay> createState() => _WinConfettiOverlayState();
}

class _WinConfettiOverlayState extends State<WinConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Particle> _particles;

  static const _palette = [
    Color(0xFFFFD54F),
    Color(0xFF4ADE80),
    Color(0xFF38BDF8),
    Color(0xFFF472B6),
    Color(0xFFFB923C),
    Color(0xFFA78BFA),
  ];

  @override
  void initState() {
    super.initState();
    final rng = math.Random(42);
    _particles = List.generate(36, (i) {
      return _Particle(
        startX: 0.1 + rng.nextDouble() * 0.8,
        driftX: (rng.nextDouble() - 0.5) * 0.45,
        speedY: 0.65 + rng.nextDouble() * 0.75,
        size: 5 + rng.nextDouble() * 6,
        spin: (rng.nextDouble() - 0.5) * 10,
        color: _palette[i % _palette.length],
        isCircle: i.isEven,
      );
    });
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    if (widget.active) _ctrl.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant WinConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, _) {
          if (_ctrl.isCompleted) return const SizedBox.shrink();
          return CustomPaint(
            size: Size.infinite,
            painter: _ConfettiPainter(_particles, _ctrl.value),
          );
        },
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.startX,
    required this.driftX,
    required this.speedY,
    required this.size,
    required this.spin,
    required this.color,
    required this.isCircle,
  });

  final double startX;
  final double driftX;
  final double speedY;
  final double size;
  final double spin;
  final Color color;
  final bool isCircle;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.particles, this.t);

  final List<_Particle> particles;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final fade = (1.0 - ((t - 0.65) / 0.35).clamp(0.0, 1.0));
    for (final p in particles) {
      final x = (p.startX + p.driftX * t) * size.width;
      final y = (t * p.speedY) * size.height * 0.85;
      final paint = Paint()..color = p.color.withValues(alpha: fade * 0.9);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spin * t);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size * 0.5, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.55),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.t != t;
}
