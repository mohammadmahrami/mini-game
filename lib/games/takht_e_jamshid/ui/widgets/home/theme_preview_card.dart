import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/board_theme.dart';
import '../../../../../core/utils/persian_text.dart';

/// Compact miniature board swatch card for selecting one of the 4 board themes.
class ThemePreviewCard extends StatelessWidget {
  const ThemePreviewCard({
    super.key,
    required this.cardKey,
    required this.themePalette,
    required this.isSelected,
    required this.onTap,
  });

  final Key cardKey;
  final BoardPalette themePalette;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = BoardThemeScope.of(context);
    return InkWell(
      key: cardKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: active.woodDarkest.withValues(alpha: isSelected ? 0.92 : 0.65),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: isSelected
                ? active.goldBright
                : active.goldDark.withValues(alpha: 0.45),
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 38,
              width: double.infinity,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: themePalette.woodFrameDark,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: themePalette.goldAccent,
                  width: 1.0,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3.5),
                child: CustomPaint(
                  painter: _MiniBoardSwatchPainter(themePalette),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isSelected) ...[
                  Icon(
                    Icons.check_circle_rounded,
                    size: 12,
                    color: active.goldBright,
                  ),
                  const SizedBox(width: 3),
                ],
                Flexible(
                  child: Text(
                    themePalette.shortTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? active.goldBright : active.textCream,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniBoardSwatchPainter extends CustomPainter {
  const _MiniBoardSwatchPainter(this.p);

  final BoardPalette p;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = p.boardSurfaceMid,
    );

    final colW = size.width / 4;
    for (int i = 0; i < 4; i++) {
      final isDarkTop = i.isEven;
      final topPath = Path()
        ..moveTo(i * colW, 0)
        ..lineTo((i + 1) * colW, 0)
        ..lineTo((i + 0.5) * colW, size.height * 0.44)
        ..close();
      canvas.drawPath(
        topPath,
        Paint()..color = isDarkTop ? p.triangleDarkTop : p.triangleLightTop,
      );

      final botPath = Path()
        ..moveTo(i * colW, size.height)
        ..lineTo((i + 1) * colW, size.height)
        ..lineTo((i + 0.5) * colW, size.height * 0.56)
        ..close();
      canvas.drawPath(
        botPath,
        Paint()..color = isDarkTop ? p.triangleLightTop : p.triangleDarkTop,
      );
    }

    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: 4,
        height: size.height,
      ),
      Paint()..color = p.woodDarkest,
    );

    final r = size.height * 0.19;
    final whitePos = Offset(size.width * 0.25, size.height * 0.72);
    final blackPos = Offset(size.width * 0.75, size.height * 0.28);

    canvas.drawCircle(whitePos, r, Paint()..color = p.ivoryBase);
    canvas.drawCircle(
      whitePos,
      r,
      Paint()
        ..color = p.ivoryRim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    canvas.drawCircle(blackPos, r, Paint()..color = p.ebonyBase);
    canvas.drawCircle(
      blackPos,
      r,
      Paint()
        ..color = p.ebonyRim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniBoardSwatchPainter oldDelegate) =>
      oldDelegate.p.id != p.id;
}

/// Compact pill chip for selecting match target score (3, 5, 7).
class TargetScoreChip extends StatelessWidget {
  const TargetScoreChip({
    super.key,
    required this.chipKey,
    required this.target,
    required this.isSelected,
    required this.palette,
    required this.onTap,
  });

  final Key chipKey;
  final int target;
  final bool isSelected;
  final BoardPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: chipKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 110),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? palette.goldAccent
              : palette.woodFrameDark.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? palette.goldBright
                : palette.goldDark.withValues(alpha: 0.5),
            width: isSelected ? 1.4 : 0.9,
          ),
        ),
        child: Text(
          toPersianDigits(target),
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: isSelected ? palette.woodDarkest : palette.textCream,
          ),
        ),
      ),
    );
  }
}
