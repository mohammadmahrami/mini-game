import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/app_l10n.dart';
import '../../../../../core/sound/sound_service.dart';
import '../../../../../core/storage/prefs_service.dart';
import '../../../../../core/theme/board_theme.dart';
import '../../../../../core/widgets/dice_color_picker.dart';
import '../../../../../core/widgets/update_check_row.dart';
import '../../../engine/engine.dart';
import '../checker_widget.dart';
import 'theme_preview_card.dart';

/// Shows the Takht-e Jamshid settings bottom sheet for editing player names,
/// match target, sound preference, tabletop mode, dice color, and update check.
Future<void> showHomeSettingsSheet({
  required BuildContext context,
  required TextEditingController whiteNameController,
  required TextEditingController blackNameController,
  required int initialTargetScore,
  required ValueChanged<int> onTargetScoreChanged,
  bool initialTabletopMode = false,
  ValueChanged<bool>? onTabletopModeChanged,
  bool initialAutoMoveSingle = false,
  ValueChanged<bool>? onAutoMoveSingleChanged,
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
      bool autoMoveSingle = initialAutoMoveSingle;
      DiceColorId diceColor = themeScope?.diceColorId ?? DiceColorId.classic;

      return StatefulBuilder(
        builder: (modalContext, setModalState) {
          final bottomInset = MediaQuery.viewInsetsOf(modalContext).bottom;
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
                            child: _TargetRowCard(
                              palette: palette,
                              targetScore: targetScore,
                              onSelect: (target) {
                                setModalState(() => targetScore = target);
                                onTargetScoreChanged(target);
                                onChanged();
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          _SoundToggleChip(
                            palette: palette,
                            isMuted: isMuted,
                            onTap: () {
                              final nextMuted = !isMuted;
                              SoundService.instance.setMuted(nextMuted);
                              setModalState(() => isMuted = nextMuted);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _TabletopModeTile(
                        palette: palette,
                        enabled: tabletopMode,
                        onTap: () {
                          final next = !tabletopMode;
                          PrefsService.instance.saveTabletopMode(next);
                          onTabletopModeChanged?.call(next);
                          setModalState(() => tabletopMode = next);
                        },
                      ),
                      const SizedBox(height: 10),
                      _AutoMoveSingleTile(
                        palette: palette,
                        enabled: autoMoveSingle,
                        onTap: () {
                          final next = !autoMoveSingle;
                          PrefsService.instance.saveAutoMoveSingle(next);
                          onAutoMoveSingleChanged?.call(next);
                          setModalState(() => autoMoveSingle = next);
                        },
                      ),
                      const SizedBox(height: 10),
                      DiceColorPickerCard(
                        selectedColor: diceColor,
                        palette: palette,
                        onSelected: (next) =>
                            setModalState(() => diceColor = next),
                      ),
                      const SizedBox(height: 10),
                      UpdateCheckRow(
                        palette: palette,
                        hostContext: context,
                        closeSheetOnUpdate: true,
                      ),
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

class _TargetRowCard extends StatelessWidget {
  const _TargetRowCard({
    required this.palette,
    required this.targetScore,
    required this.onSelect,
  });

  final BoardPalette palette;
  final int targetScore;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: palette.woodDarkest.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: palette.goldDark.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
              for (final target in MatchController.availableTargets) ...[
                TargetScoreChip(
                  chipKey: ValueKey('sheet_target_$target'),
                  target: target,
                  isSelected: targetScore == target,
                  palette: palette,
                  onTap: () => onSelect(target),
                ),
                if (target != MatchController.availableTargets.last)
                  const SizedBox(width: 5),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SoundToggleChip extends StatelessWidget {
  const _SoundToggleChip({
    required this.palette,
    required this.isMuted,
    required this.onTap,
  });

  final BoardPalette palette;
  final bool isMuted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const ValueKey('settings_mute_toggle'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: palette.woodDarkest.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: isMuted
                ? palette.textMuted.withValues(alpha: 0.4)
                : palette.goldBright.withValues(alpha: 0.75),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              size: 18,
              color: isMuted ? palette.textMuted : palette.goldBright,
            ),
            const SizedBox(width: 6),
            Text(
              isMuted ? 'بی‌صدا' : 'صدای بازی روشن',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isMuted ? palette.textMuted : palette.textCream,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabletopModeTile extends StatelessWidget {
  const _TabletopModeTile({
    required this.palette,
    required this.enabled,
    required this.onTap,
  });

  final BoardPalette palette;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const ValueKey('settings_tabletop_toggle'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: palette.woodDarkest.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: enabled
                ? palette.goldBright
                : palette.goldDark.withValues(alpha: 0.5),
            width: enabled ? 1.4 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.screen_rotation_alt_rounded,
              size: 18,
              color: enabled ? palette.goldBright : palette.textMuted,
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
                      color: enabled ? palette.goldBright : palette.textCream,
                    ),
                  ),
                  Text(
                    'چرخش 180 درجه کارت و دکمه تاس بازیکن مشکی برای بازی روبه‌روی هم',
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
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: enabled
                    ? palette.emeraldHighlight
                    : palette.woodFrameDark,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                enabled ? 'روشن' : 'خاموش',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: enabled ? Colors.white : palette.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AutoMoveSingleTile extends StatelessWidget {
  const _AutoMoveSingleTile({
    required this.palette,
    required this.enabled,
    required this.onTap,
  });

  final BoardPalette palette;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final en = AppL10n.isEn(context);
    return InkWell(
      key: const ValueKey('settings_auto_move_single_toggle'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: palette.woodDarkest.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: enabled
                ? palette.goldBright
                : palette.goldDark.withValues(alpha: 0.5),
            width: enabled ? 1.4 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.touch_app_rounded,
              size: 18,
              color: enabled ? palette.goldBright : palette.textMuted,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    en
                        ? 'Auto-move single legal move'
                        : 'حرکت خودکار تک‌مقصد',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: enabled ? palette.goldBright : palette.textCream,
                    ),
                  ),
                  Text(
                    en
                        ? 'Off (default): always show green target highlight first'
                        : 'خاموش (پیش‌فرض): همیشه اول مقصد سبز نمایش داده می‌شود',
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
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: enabled
                    ? palette.emeraldHighlight
                    : palette.woodFrameDark,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                enabled
                    ? (en ? 'On' : 'روشن')
                    : (en ? 'Off' : 'خاموش'),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: enabled ? Colors.white : palette.textMuted,
                ),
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
