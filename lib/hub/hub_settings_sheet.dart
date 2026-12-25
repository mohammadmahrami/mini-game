import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/sound/sound_service.dart';
import '../core/theme/board_theme.dart';
import '../core/widgets/dice_color_picker.dart';
import '../core/widgets/update_check_row.dart';

/// General Mini Game settings bottom sheet (Sound, Shared Dice Color,
/// Android Update Check, and App Info).
Future<void> showHubSettingsSheet(BuildContext context) {
  final palette = BoardThemeScope.of(context);
  final themeScope = BoardThemeScope.maybeScope(context);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      bool isMuted = SoundService.instance.isMuted;
      DiceColorId diceColor = themeScope?.diceColorId ?? DiceColorId.classic;

      return StatefulBuilder(
        builder: (modalContext, setModalState) {
          return SafeArea(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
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
                  color: palette.goldBright.withValues(alpha: 0.7),
                  width: 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.8),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.settings_rounded,
                          color: palette.goldBright,
                          size: 21,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'تنظیمات عمومی ${AppConfig.appName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                              color: palette.goldBright,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('hub_settings_close_button'),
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
                    const SizedBox(height: 12),
                    InkWell(
                      key: const ValueKey('hub_settings_mute_toggle'),
                      onTap: () {
                        final next = !isMuted;
                        SoundService.instance.setMuted(next);
                        setModalState(() => isMuted = next);
                      },
                      borderRadius: BorderRadius.circular(11),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: palette.woodDarkest.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: isMuted
                                ? palette.textMuted.withValues(alpha: 0.4)
                                : palette.goldBright.withValues(alpha: 0.7),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isMuted
                                  ? Icons.volume_off_rounded
                                  : Icons.volume_up_rounded,
                              size: 20,
                              color: isMuted
                                  ? palette.textMuted
                                  : palette.goldBright,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'افکت‌های صوتی بازی‌ها',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textCream,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isMuted
                                    ? palette.woodFrameDark
                                    : palette.emeraldHighlight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isMuted ? 'بی‌صدا' : 'روشن',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: isMuted
                                      ? palette.textMuted
                                      : Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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
                    const SizedBox(height: 12),
                    Text(
                      '${AppConfig.appName} • نسخه ${AppConfig.appVersionFa} • ناشر و تولیدکننده: ${AppConfig.creatorNameFa}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: palette.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
