import 'package:material_ui/material_ui.dart';

import '../../../engine/engine.dart';
import '../../board_theme.dart';
import '../../sound/sound_service.dart';
import '../../storage/prefs_service.dart';
import '../../update/update_service.dart';
import '../checker_widget.dart';
import '../update_dialog.dart';
import 'theme_preview_card.dart';

/// Shows the Settings bottom sheet for editing player names, sound preference,
/// tabletop mode, and match target score while keeping the HomeScreen uncluttered.
Future<void> showHomeSettingsSheet({
  required BuildContext context,
  required TextEditingController whiteNameController,
  required TextEditingController blackNameController,
  required int initialTargetScore,
  required ValueChanged<int> onTargetScoreChanged,
  bool initialTabletopMode = false,
  ValueChanged<bool>? onTabletopModeChanged,
  required VoidCallback onChanged,
}) {
  final palette = BoardThemeScope.of(context);
  final themeScope = BoardThemeScope.maybeScope(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      int targetScore = initialTargetScore;
      bool isMuted = SoundService.instance.isMuted;
      bool tabletopMode = initialTabletopMode;
      DiceColorId diceColor = themeScope?.diceColorId ?? DiceColorId.classic;
      bool isCheckingUpdate = false;
      String? updateFeedback;

      return StatefulBuilder(
        builder: (context, setModalState) {
          final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                constraints: const BoxConstraints(maxWidth: 560),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      palette.woodFrameMid,
                      palette.woodFrameDark,
                      palette.woodDarkest,
                    ],
                  ),
                  border: Border.all(
                    color: palette.goldBright.withValues(alpha: 0.8),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.78),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.tune_rounded,
                            color: palette.goldBright,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'تنظیمات بازی',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: palette.goldBright,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            key: const ValueKey('settings_done_button'),
                            tooltip: 'بستن',
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            icon: Icon(
                              Icons.close_rounded,
                              color: palette.textCream,
                              size: 20,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _SettingsNameField(
                              fieldKey: const ValueKey('white_name_field'),
                              controller: whiteNameController,
                              player: Player.white,
                              label: 'نام بازیکن سفید',
                              palette: palette,
                              onChanged: (_) => onChanged(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SettingsNameField(
                              fieldKey: const ValueKey('black_name_field'),
                              controller: blackNameController,
                              player: Player.black,
                              label: 'نام بازیکن مشکی',
                              palette: palette,
                              onChanged: (_) => onChanged(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    palette.woodDarkest.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color:
                                      palette.goldDark.withValues(alpha: 0.55),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'هدف مسابقه:',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: palette.textCream,
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (final target in MatchController
                                          .availableTargets) ...[
                                        TargetScoreChip(
                                          chipKey: ValueKey(
                                            'sheet_target_$target',
                                          ),
                                          target: target,
                                          isSelected: targetScore == target,
                                          palette: palette,
                                          onTap: () {
                                            setModalState(
                                              () => targetScore = target,
                                            );
                                            onTargetScoreChanged(target);
                                            onChanged();
                                          },
                                        ),
                                        if (target !=
                                            MatchController
                                                .availableTargets.last)
                                          const SizedBox(width: 5),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            key: const ValueKey('settings_mute_toggle'),
                            onTap: () {
                              final nextMuted = !isMuted;
                              SoundService.instance.setMuted(nextMuted);
                              setModalState(() => isMuted = nextMuted);
                            },
                            borderRadius: BorderRadius.circular(11),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    palette.woodDarkest.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: isMuted
                                      ? palette.textMuted.withValues(alpha: 0.4)
                                      : palette.goldBright
                                          .withValues(alpha: 0.75),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isMuted
                                        ? Icons.volume_off_rounded
                                        : Icons.volume_up_rounded,
                                    size: 18,
                                    color: isMuted
                                        ? palette.textMuted
                                        : palette.goldBright,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    isMuted ? 'بی‌صدا' : 'صدای بازی روشن',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isMuted
                                          ? palette.textMuted
                                          : palette.textCream,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        key: const ValueKey('settings_tabletop_toggle'),
                        onTap: () {
                          final next = !tabletopMode;
                          PrefsService.instance.saveTabletopMode(next);
                          onTabletopModeChanged?.call(next);
                          setModalState(() => tabletopMode = next);
                        },
                        borderRadius: BorderRadius.circular(11),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: palette.woodDarkest.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: tabletopMode
                                  ? palette.goldBright
                                  : palette.goldDark.withValues(alpha: 0.5),
                              width: tabletopMode ? 1.4 : 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.screen_rotation_alt_rounded,
                                size: 18,
                                color: tabletopMode
                                    ? palette.goldBright
                                    : palette.textMuted,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'حالت رومیزی (Tabletop Mode)',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: tabletopMode
                                            ? palette.goldBright
                                            : palette.textCream,
                                      ),
                                    ),
                                    Text(
                                      'چرخش ۱۸۰ درجه کارت و دکمه تاس بازیکن مشکی برای بازی روبه‌روی هم',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: palette.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: tabletopMode
                                      ? palette.emeraldHighlight
                                      : palette.woodFrameDark,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  tabletopMode ? 'روشن' : 'خاموش',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: tabletopMode
                                        ? Colors.white
                                        : palette.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Custom Dice Color selector
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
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
                                      chipKey: ValueKey(
                                        'dice_color_${colorId.storageKey}',
                                      ),
                                      colorId: colorId,
                                      themePalette: palette,
                                      isSelected: diceColor == colorId,
                                      onTap: () {
                                        themeScope?.onSelectDiceColor
                                            ?.call(colorId);
                                        PrefsService.instance
                                            .saveDiceColor(colorId);
                                        setModalState(
                                          () => diceColor = colorId,
                                        );
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (UpdateService.instance.isSupported) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            OutlinedButton.icon(
                              key: const ValueKey('check_update_button'),
                              onPressed: isCheckingUpdate
                                  ? null
                                  : () async {
                                      setModalState(() {
                                        isCheckingUpdate = true;
                                        updateFeedback = null;
                                      });
                                      final res = await UpdateService.instance
                                          .checkForUpdate(manual: true);
                                      if (!sheetContext.mounted) return;
                                      setModalState(() {
                                        isCheckingUpdate = false;
                                        if (res.status ==
                                            UpdateCheckStatus.upToDate) {
                                          updateFeedback =
                                              'برنامه به آخرین نسخه به‌روز است.';
                                        } else if (res.status ==
                                            UpdateCheckStatus.networkError) {
                                          updateFeedback =
                                              'اتصال اینترنت برقرار نشد.';
                                        }
                                      });
                                      if (res.status ==
                                              UpdateCheckStatus
                                                  .updateAvailable &&
                                          res.update != null) {
                                        Navigator.of(sheetContext).pop();
                                        if (context.mounted) {
                                          showDialog<void>(
                                            context: context,
                                            builder: (_) =>
                                                UpdateAvailableDialog(
                                              info: res.update!,
                                            ),
                                          );
                                        }
                                      }
                                    },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: palette.goldBright,
                                side: BorderSide(
                                  color: palette.goldAccent
                                      .withValues(alpha: 0.65),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: const Icon(
                                Icons.system_update_rounded,
                                size: 16,
                              ),
                              label: Text(
                                isCheckingUpdate
                                    ? 'در حال بررسی...'
                                    : 'بررسی به‌روزرسانی',
                                style: const TextStyle(fontSize: 11.5),
                              ),
                            ),
                            if (updateFeedback != null) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  updateFeedback!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: palette.textMuted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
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

class _SettingsNameField extends StatelessWidget {
  const _SettingsNameField({
    required this.fieldKey,
    required this.controller,
    required this.player,
    required this.label,
    required this.palette,
    required this.onChanged,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final Player player;
  final String label;
  final BoardPalette palette;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      maxLength: 16,
      onChanged: onChanged,
      style: TextStyle(
        color: palette.textCream,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        counterText: '',
        labelText: label,
        labelStyle: TextStyle(
          color: palette.textMuted,
          fontSize: 11.5,
        ),
        filled: true,
        fillColor: palette.woodDarkest.withValues(alpha: 0.75),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(7),
          child: CheckerWidget(player: player, size: 17),
        ),
        prefixIconConstraints:
            const BoxConstraints(minWidth: 30, minHeight: 30),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: palette.goldDark.withValues(alpha: 0.65),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: palette.goldBright,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
