import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/haptics/haptics_service.dart';
import '../core/l10n/app_l10n.dart';
import '../core/sound/sound_service.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/board_theme.dart';
import '../core/widgets/dice_color_picker.dart';
import '../core/widgets/update_check_row.dart';
import 'settings/hub_theme_controls.dart';
import 'settings/hub_toggle_tile.dart';

/// General Mini Game settings bottom sheet (modularized for maintainability):
/// Language (FA/EN), ThemeMode, AMOLED Dark, 5 Accents, Sound, Haptics,
/// Shared Dice Color, and Android Update Check.
Future<void> showHubSettingsSheet(BuildContext context) {
  final boardPalette = BoardThemeScope.of(context);
  final boardScope = BoardThemeScope.maybeScope(context);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      bool isMuted = SoundService.instance.isMuted;
      bool hapticsEnabled = HapticsService.instance.isEnabled;
      DiceColorId diceColor = boardScope?.diceColorId ?? DiceColorId.classic;

      return StatefulBuilder(
        builder: (modalContext, setModalState) {
          final appScope = AppThemeScope.maybeOf(modalContext);
          final localeScope = AppLocaleScope.maybeOf(modalContext);
          final activeLocale = localeScope?.locale ?? AppLocale.fa;
          final en = activeLocale.isEnglish;
          final activeMode = appScope?.themeMode ?? ThemeMode.system;
          final activeAccent = appScope?.accentId ?? AppAccentId.royalGold;
          final isAmoledDark = appScope?.amoledDark ?? false;
          final c = AppThemeScope.colorsOf(modalContext);

          return SafeArea(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: c.surface,
                border: Border.all(color: c.borderStrong, width: 1.3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: c.isDark ? 0.65 : 0.16),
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
                        Icon(Icons.settings_rounded,
                            color: c.accentStrong, size: 21),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            en
                                ? '${AppConfig.appName} Settings'
                                : 'تنظیمات عمومی ${AppConfig.appName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                              color: c.accentStrong,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('hub_settings_close_button'),
                          tooltip: en ? 'Close' : 'بستن',
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          icon: Icon(Icons.close_rounded,
                              color: c.textPrimary, size: 20),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    HubLanguageCard(
                      colors: c,
                      selectedLocale: activeLocale,
                      onSelectLocale: (loc) {
                        localeScope?.onSelectLocale(loc);
                        setModalState(() {});
                      },
                    ),
                    const SizedBox(height: 10),
                    HubAppearanceModeCard(
                      colors: c,
                      selectedMode: activeMode,
                      onSelectMode: (mode) {
                        appScope?.onSelectThemeMode(mode);
                        setModalState(() {});
                      },
                    ),
                    const SizedBox(height: 10),
                    HubToggleTile(
                      tileKey: const ValueKey('hub_amoled_dark_toggle'),
                      colors: c,
                      icon: Icons.contrast_rounded,
                      title: en
                          ? 'Pure Black (AMOLED Dark)'
                          : 'دارک کامل (AMOLED مشکی)',
                      subtitle: en
                          ? 'True neutral black background keeping your accent color'
                          : 'پس‌زمینه مشکی خالص خنثی با حفظ رنگ تم انتخابی شما',
                      isActive: isAmoledDark,
                      useAccentBadge: true,
                      badgeText: isAmoledDark
                          ? (en ? 'On' : 'روشن')
                          : (en ? 'Off' : 'خاموش'),
                      onTap: () {
                        appScope?.onToggleAmoledDark(!isAmoledDark);
                        setModalState(() {});
                      },
                    ),
                    const SizedBox(height: 10),
                    HubAccentPaletteCard(
                      colors: c,
                      selectedAccent: activeAccent,
                      onSelectAccent: (accent) {
                        appScope?.onSelectAccent(accent);
                        setModalState(() {});
                      },
                    ),
                    const SizedBox(height: 10),
                    HubToggleTile(
                      tileKey: const ValueKey('hub_settings_mute_toggle'),
                      colors: c,
                      icon: isMuted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      title: en ? 'Game Sound Effects' : 'افکت‌های صوتی بازی‌ها',
                      isActive: !isMuted,
                      badgeText: isMuted
                          ? (en ? 'Muted' : 'بی‌صدا')
                          : (en ? 'On' : 'روشن'),
                      onTap: () {
                        final next = !isMuted;
                        SoundService.instance.setMuted(next);
                        setModalState(() => isMuted = next);
                      },
                    ),
                    const SizedBox(height: 10),
                    HubToggleTile(
                      tileKey: const ValueKey('hub_settings_haptics_toggle'),
                      colors: c,
                      icon: Icons.vibration_rounded,
                      title: en ? 'Haptic Feedback' : 'ویبره لمسی سبک',
                      isActive: hapticsEnabled,
                      badgeText: hapticsEnabled
                          ? (en ? 'On' : 'روشن')
                          : (en ? 'Off' : 'خاموش'),
                      onTap: () {
                        final next = !hapticsEnabled;
                        HapticsService.instance.setEnabled(next);
                        setModalState(() => hapticsEnabled = next);
                      },
                    ),
                    const SizedBox(height: 10),
                    DiceColorPickerCard(
                      selectedColor: diceColor,
                      palette: boardPalette,
                      appColors: c,
                      onSelected: (next) =>
                          setModalState(() => diceColor = next),
                    ),
                    const SizedBox(height: 10),
                    UpdateCheckRow(
                      palette: boardPalette,
                      appColors: c,
                      hostContext: context,
                      closeSheetOnUpdate: true,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      en
                          ? '${AppConfig.appName} • v${AppConfig.appVersion} • Creator: ${AppConfig.creatorNameEn}'
                          : '${AppConfig.appName} • نسخه ${AppConfig.appVersion} • ناشر و تولیدکننده: ${AppConfig.creatorNameFa}',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: c.textMuted),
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
