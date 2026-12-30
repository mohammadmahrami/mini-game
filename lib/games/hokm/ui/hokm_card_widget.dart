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

    return GestureDetector(
      onTap: isLegal ? onTap : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 140),
        opacity: isLegal ? 1.0 : 0.45,
        child: Container(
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
              color: isTrump
                  ? const Color(0xFFF59E0B)
                  : const Color(0xFFD1D5DB),
              width: isTrump ? 2.0 : 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 5,
                offset: const Offset(0, 2.5),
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
        ),
      ),
    );
  }
}
