import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/board_theme.dart';
import '../../../../core/utils/persian_text.dart';
import '../../engine/engine.dart';

/// Bold, glossy 3D-shaded backgammon checker adapted to the active [BoardPalette].
class CheckerWidget extends StatelessWidget {
  const CheckerWidget({
    super.key,
    required this.player,
    required this.size,
    this.isSelected = false,
    this.isMovable = false,
    this.badgeCount,
    this.palette,
  });

  final Player player;
  final double size;
  final bool isSelected;
  final bool isMovable;
  final int? badgeCount;
  final BoardPalette? palette;

  @override
  Widget build(BuildContext context) {
    final p = palette ?? BoardThemeScope.of(context);
    final isWhite = player == Player.white;

    return AnimatedScale(
      scale: isSelected ? 1.09 : 1.0,
      duration: const Duration(milliseconds: 55),
      curve: Curves.easeOutCubic,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.34, -0.36),
            radius: 0.86,
            colors: isWhite
                ? [p.ivoryHighlight, p.ivoryBase, p.ivoryShadow]
                : [p.ebonyHighlight, p.ebonyBase, p.ebonyShadow],
            stops: const [0.0, 0.54, 1.0],
          ),
          border: Border.all(
            color: isSelected
                ? p.goldBright
                : isMovable
                    ? p.goldAccent
                    : (isWhite ? p.ivoryRim : p.ebonyRim),
            width: isSelected ? 2.6 : (isMovable ? 2.0 : 1.5),
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? p.goldBright.withValues(alpha: 0.55)
                  : Colors.black.withValues(alpha: 0.52),
              blurRadius: isSelected ? 6.0 : 3.2,
              offset: Offset(0, isSelected ? 2.5 : 1.8),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size * 0.74,
              height: size * 0.74,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: (isWhite ? p.ivoryRim : p.ebonyHighlight)
                      .withValues(alpha: 0.52),
                  width: 1.15,
                ),
              ),
            ),
            Container(
              width: size * 0.46,
              height: size * 0.46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(0.28, 0.28),
                  colors: isWhite
                      ? [
                          p.ivoryHighlight.withValues(alpha: 0.9),
                          p.ivoryShadow.withValues(alpha: 0.45),
                        ]
                      : [
                          p.ebonyHighlight.withValues(alpha: 0.48),
                          p.ebonyShadow.withValues(alpha: 0.9),
                        ],
                ),
                border: Border.all(
                  color: (isWhite ? p.ivoryRim : p.ebonyHighlight)
                      .withValues(alpha: 0.4),
                  width: 0.9,
                ),
              ),
            ),
            Positioned(
              top: size * 0.11,
              left: size * 0.17,
              child: Container(
                width: size * 0.28,
                height: size * 0.14,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size),
                  color: Colors.white.withValues(alpha: isWhite ? 0.65 : 0.28),
                ),
              ),
            ),
            if (badgeCount != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
                decoration: BoxDecoration(
                  color: isWhite
                      ? p.woodDarkest.withValues(alpha: 0.9)
                      : p.goldBright,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  toPersianDigits(badgeCount!),
                  style: TextStyle(
                    fontSize: (size * 0.38).clamp(10.0, 14.0),
                    fontWeight: FontWeight.bold,
                    color: isWhite ? p.goldBright : p.woodDarkest,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
