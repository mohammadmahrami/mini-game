import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../engine/hokm_engine.dart';

/// Crisp vector playing card widget for Persian Hokm (zero image assets).
class HokmCardWidget extends StatelessWidget {
  const HokmCardWidget({
    super.key,
    required this.card,
    this.width = 56,
    this.height = 82,
    this.isLegal = true,
    this.isTrump = false,
    this.onTap,
  });

  final HokmCard card;
  final double width;
  final double height;
  final bool isLegal;
  final bool isTrump;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final suitColor =
        card.suit.isRed ? const Color(0xFFD32F2F) : const Color(0xFF1A1F2C);

    final cardBody = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF3F4F6)],
        ),
        border: Border.all(
          color: isTrump ? const Color(0xFFF59E0B) : const Color(0xFFD1D5DB),
          width: isTrump ? 2.0 : 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  card.rankLabel,
                  style: TextStyle(
                    fontSize: width * 0.27,
                    fontWeight: FontWeight.w900,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: suitColor,
                    height: 1.0,
                  ),
                ),
                Text(
                  card.suit.symbol,
                  style: TextStyle(
                    fontSize: width * 0.22,
                    color: suitColor,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ),
          Center(
            child: Text(
              card.suit.symbol,
              style: TextStyle(
                fontSize: width * 0.42,
                color: suitColor.withValues(alpha: 0.92),
                height: 1.0,
              ),
            ),
          ),
        ],
      ),
    );

    if (isLegal) {
      return GestureDetector(onTap: onTap, child: cardBody);
    }
    return Opacity(opacity: 0.45, child: cardBody);
  }
}

/// Ornate Persian royal crimson-and-gold face-down playing card back.
class HokmCardBackWidget extends StatelessWidget {
  const HokmCardBackWidget({
    super.key,
    this.width = 30,
    this.height = 44,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8B1A2B), Color(0xFF4A0D18)],
        ),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.26),
            blurRadius: 3,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: width * 0.68,
          height: height * 0.72,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3.5),
            border: Border.all(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.65),
              width: 0.8,
            ),
          ),
          child: Center(
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: width * 0.24,
                height: width * 0.24,
                decoration: BoxDecoration(
                  color: const Color(0xFFFBBF24).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact face-down card fan for an AI seat (Partner at North, Opponents at
/// East & West) showing remaining card count (`0..13`), Hakem badge, active
/// turn highlight, and a smooth card-lift animation when playing.
class HokmOpponentFanWidget extends StatelessWidget {
  const HokmOpponentFanWidget({
    super.key,
    required this.seatLabel,
    required this.cardCount,
    required this.isActiveTurn,
    required this.isHakem,
    required this.isPartner,
    this.isVertical = false,
    this.liftingCard = false,
    this.pullOffset = const Offset(0, 10),
  });

  final String seatLabel;
  final int cardCount;
  final bool isActiveTurn;
  final bool isHakem;
  final bool isPartner;
  final bool isVertical;
  final bool liftingCard;
  final Offset pullOffset;

  @override
  Widget build(BuildContext context) {
    final visibleBacks = math.min(cardCount, isVertical ? 5 : 6);
    final accentColor =
        isPartner ? const Color(0xFF86EFAC) : const Color(0xFFFCA5A5);

    return RepaintBoundary(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(
          horizontal: isVertical ? 5 : 9,
          vertical: isVertical ? 7 : 5,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: isActiveTurn ? 0.34 : 0.20),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActiveTurn
                ? const Color(0xFFFBBF24)
                : Colors.white.withValues(alpha: 0.16),
            width: isActiveTurn ? 1.6 : 1.0,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isHakem) ...[
                  const Icon(
                    Icons.workspace_premium_rounded,
                    size: 12,
                    color: Color(0xFFFBBF24),
                  ),
                  const SizedBox(width: 2),
                ],
                Text(
                  seatLabel,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: isActiveTurn ? const Color(0xFFFDE68A) : accentColor,
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '$cardCount',
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      fontFeatures: [FontFeature.tabularFigures()],
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            if (visibleBacks == 0)
              SizedBox(
                width: isVertical ? 32 : 54,
                height: isVertical ? 44 : 32,
              )
            else
              SizedBox(
                width: isVertical ? 38 : (22.0 + visibleBacks * 8.0),
                height: isVertical ? (26.0 + visibleBacks * 7.0) : 38,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    for (var i = 0; i < visibleBacks; i++)
                      Builder(
                        builder: (_) {
                          final mid = (visibleBacks - 1) / 2.0;
                          final rel = i - mid;
                          final isLifted =
                              liftingCard && i == visibleBacks - 1;
                          final dx = isVertical
                              ? (isLifted ? pullOffset.dx : 0.0)
                              : rel * 7.5 + (isLifted ? pullOffset.dx : 0.0);
                          final dy = isVertical
                              ? rel * 6.5 + (isLifted ? pullOffset.dy : 0.0)
                              : (rel.abs() * 1.2) +
                                  (isLifted ? pullOffset.dy : 0.0);
                          final angle = isVertical ? (rel * 0.06) : (rel * 0.09);

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            curve: Curves.easeOutCubic,
                            transform: Matrix4.identity()
                              ..translateByDouble(dx, dy, 0, 1)
                              ..rotateZ(angle),
                            transformAlignment: Alignment.center,
                            child: const HokmCardBackWidget(
                              width: 24,
                              height: 35,
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
