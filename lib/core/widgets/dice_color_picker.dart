import 'package:material_ui/material_ui.dart';

import '../storage/prefs_service.dart';
import '../theme/board_theme.dart';

/// Shared 4-color dice selector used in both the Mini Game Hub general settings
/// and game-specific settings sheets.
class DiceColorPickerCard extends StatelessWidget {
  const DiceColorPickerCard({
    super.key,
    required this.selectedColor,
    required this.palette,
    required this.onSelected,
  });

  final DiceColorId selectedColor;
  final BoardPalette palette;
  final ValueChanged<DiceColorId> onSelected;

  @override
  Widget build(BuildContext context) {
    final themeScope = BoardThemeScope.maybeScope(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: palette.woodDarkest.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: palette.goldDark.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: [
          Text(
            'رنگ تاس:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: palette.textCream,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.end,
              children: [
                for (final colorId in DiceColorId.values)
                  _DiceColorChip(
                    chipKey: ValueKey('dice_color_${colorId.storageKey}'),
                    colorId: colorId,
                    themePalette: palette,
                    isSelected: selectedColor == colorId,
                    onTap: () {
                      themeScope?.onSelectDiceColor?.call(colorId);
                      PrefsService.instance.saveDiceColor(colorId);
                      onSelected(colorId);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DiceColorChip extends StatelessWidget {
  const _DiceColorChip({
    required this.chipKey,
    required this.colorId,
    required this.themePalette,
    required this.isSelected,
    required this.onTap,
  });

  final Key chipKey;
  final DiceColorId colorId;
  final BoardPalette themePalette;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = DiceColors.of(colorId, themePalette);
    return InkWell(
      key: chipKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 110),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? themePalette.goldAccent.withValues(alpha: 0.25)
              : themePalette.woodFrameDark.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? themePalette.goldBright
                : themePalette.goldDark.withValues(alpha: 0.45),
            width: isSelected ? 1.4 : 0.9,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: colors.swatchColor,
                borderRadius: BorderRadius.circular(3.5),
                border: Border.all(
                  color: colors.pipColor.withValues(alpha: 0.85),
                  width: 1.0,
                ),
              ),
            ),
            const SizedBox(width: 5),
            Text(
              colorId.titleFa,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? themePalette.goldBright
                    : themePalette.textCream,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
