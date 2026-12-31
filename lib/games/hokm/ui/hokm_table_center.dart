import 'package:material_ui/material_ui.dart';

import '../engine/hokm_engine.dart';
import 'hokm_card_widget.dart';

/// Center 4-seat compass trick arena for Persian Hokm:
/// - Places played cards at their true directional seat (North=2, East=1,
///   South=0, West=3).
/// - Smoothly glides each newly played card in from its seat direction.
/// - Sweeps completed 4-card tricks toward the winning seat.
/// - Displays dealing cascade and **برش (Trump Cut)** flash badge.
class HokmTableCenter extends StatelessWidget {
  const HokmTableCenter({
    super.key,
    required this.displayedTrick,
    required this.hokmSuit,
    required this.seatLabelBuilder,
    required this.isEn,
    this.sweepToSeat,
    this.showTrumpCut = false,
    this.dealingWave = 0,
  });

  final List<TrickCard> displayedTrick;
  final HokmSuit? hokmSuit;
  final String Function(int seat) seatLabelBuilder;
  final bool isEn;
  final int? sweepToSeat;
  final bool showTrumpCut;
  final int dealingWave;

  /// Directional vector from center toward [seat] (LTR table coordinates:
  /// 0 = South/You, 1 = East/Right, 2 = North/Partner, 3 = West/Left).
  static Offset seatDirectionOffset(int seat, double distance) {
    switch (seat) {
      case 2:
        return Offset(0, -distance);
      case 1:
        return Offset(distance, 0);
      case 3:
        return Offset(-distance, 0);
      case 0:
      default:
        return Offset(0, distance);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sweepOffset = sweepToSeat != null
        ? seatDirectionOffset(sweepToSeat!, 95)
        : Offset.zero;

    return SizedBox(
      width: 210,
      height: 196,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Subtle felt table center ring
          Container(
            width: 136,
            height: 136,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: 0.10),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.10),
                width: 1.0,
              ),
            ),
          ),

          // Brief dealing animation fanning 4 card backs outward to all seats
          if (dealingWave > 0)
            TweenAnimationBuilder<double>(
              key: ValueKey('hokm_deal_wave_$dealingWave'),
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 340),
              curve: Curves.easeOutCubic,
              builder: (_, t, _) {
                if (t >= 0.99) return const SizedBox.shrink();
                return IgnorePointer(
                  child: Opacity(
                    opacity: (1.0 - t).clamp(0.0, 1.0),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        for (var s = 0; s < 4; s++)
                          Transform.translate(
                            offset: seatDirectionOffset(s, 72 * t),
                            child: const HokmCardBackWidget(
                              width: 26,
                              height: 38,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),

          // Played trick cards arranged in compass formation + sweep animation
          AnimatedSlide(
            duration: const Duration(milliseconds: 210),
            curve: Curves.easeInCubic,
            offset: Offset(sweepOffset.dx / 210, sweepOffset.dy / 196),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 190),
              opacity: sweepToSeat != null ? 0.0 : 1.0,
              child: SizedBox(
                width: 210,
                height: 196,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    for (final tc in displayedTrick)
                      _DirectionalPlayedCard(
                        key: ValueKey(
                          'trick_${tc.seat}_${tc.card.suit.name}_${tc.card.rank}',
                        ),
                        trickCard: tc,
                        isTrump: tc.card.suit == hokmSuit,
                        seatLabel: seatLabelBuilder(tc.seat),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Trump Cut (برش) flash badge
          if (showTrumpCut)
            Positioned(
              top: 4,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.75, end: 1.0),
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutBack,
                builder: (_, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Container(
                  key: const ValueKey('hokm_trump_cut_badge'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFDC2626)],
                    ),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: Colors.white, width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    isEn ? '⚡ TRUMP CUT!' : '⚡ برش!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DirectionalPlayedCard extends StatelessWidget {
  const _DirectionalPlayedCard({
    super.key,
    required this.trickCard,
    required this.isTrump,
    required this.seatLabel,
  });

  final TrickCard trickCard;
  final bool isTrump;
  final String seatLabel;

  Offset _restingSlot(int seat) {
    switch (seat) {
      case 2: // North (Partner)
        return const Offset(0, -44);
      case 1: // East
        return const Offset(48, 0);
      case 3: // West
        return const Offset(-48, 0);
      case 0: // South (You)
      default:
        return const Offset(0, 44);
    }
  }

  @override
  Widget build(BuildContext context) {
    final target = _restingSlot(trickCard.seat);
    final entryStart =
        HokmTableCenter.seatDirectionOffset(trickCard.seat, 86);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) {
        final pos = Offset.lerp(entryStart, target, t)!;
        return Transform.translate(offset: pos, child: child);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HokmCardWidget(
            card: trickCard.card,
            width: 50,
            height: 72,
            isTrump: isTrump,
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              seatLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
