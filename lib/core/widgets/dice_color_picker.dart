import 'package:material_ui/material_ui.dart';

import '../l10n/app_l10n.dart';
import '../storage/prefs_service.dart';
import '../theme/app_theme.dart';
import '../theme/board_theme.dart';

/// Shared 4-color dice selector used in both the Mini Game Hub general settings
/// (adapting to light/dark [AppResolvedColors]) and Takht-e Jamshid settings.
class DiceColorPickerCard extends StatelessWidget {
  const DiceColorPickerCard({
    super.key,
    required this.selectedColor,
    required this.palette,
    required this.onSelected,
    this.appColors,
  });

  final DiceColorId selectedColor;
  final BoardPalette palette;
  final ValueChanged<DiceColorId> onSelected;
  final AppResolvedColors? appColors;

  @override
  Widget build(BuildContext context) {
    final themeScope = BoardThemeScope.maybeScope(context);
    final bgColor =
        appColors?.surfaceMuted ?? palette.woodDarkest.withValues(alpha: 0.72);
    final borderColor =
        appColors?.border ?? palette.goldDark.withValues(alpha: 0.55);
    final labelColor = appColors?.textPrimary ?? palette.textCream;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Text(
            AppL10n.t(context, 'رنگ تاس:', 'Dice Color:'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: labelColor,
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
                    appColors: appColors,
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
    this.appColors,
  });

  final Key chipKey;
  final DiceColorId colorId;
  final BoardPalette themePalette;
  final AppResolvedColors? appColors;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = DiceColors.of(colorId, themePalette);
    final c = appColors;
    final chipBg = c != null
        ? (isSelected
            ? c.accent.withValues(alpha: c.isDark ? 0.25 : 0.14)
            : c.surfaceElevated)
        : (isSelected
            ? themePalette.goldAccent.withValues(alpha: 0.25)
            : themePalette.woodFrameDark.withValues(alpha: 0.8));
    final chipBorder = c != null
        ? (isSelected ? c.accentStrong : c.border)
        : (isSelected
            ? themePalette.goldBright
            : themePalette.goldDark.withValues(alpha: 0.45));
    final chipText = c != null
        ? (isSelected ? c.accentStrong : c.textPrimary)
        : (isSelected ? themePalette.goldBright : themePalette.textCream);

    return InkWell(
      key: chipKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 110),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          color: chipBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: chipBorder,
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
              AppL10n.isEn(context) ? _diceColorEn(colorId) : colorId.titleFa,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: chipText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _diceColorEn(DiceColorId id) {
  switch (id) {
    case DiceColorId.classic:
      return 'Classic';
    case DiceColorId.rubyRed:
      return 'Red';
    case DiceColorId.royalBlue:
      return 'Blue';
    case DiceColorId.obsidianGold:
      return 'Gold';
  }
}
