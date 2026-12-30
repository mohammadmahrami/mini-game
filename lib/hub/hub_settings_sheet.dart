import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/haptics/haptics_service.dart';
import '../core/l10n/app_l10n.dart';
import '../core/sound/sound_service.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/liquid_glass.dart';
import 'settings/hub_theme_controls.dart';
import 'settings/hub_toggle_tile.dart';

/// Crystal-clear iOS-style Liquid Glass general settings sheet:
/// high-blur translucent glass bubble with sculpted double specular rim and
/// frosted inner tiles (dice color lives inside each dice game's own lobby).
Future<void> showHubSettingsSheet(BuildContext context) {
  final isDarkOuter = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: isDarkOuter ? 0.30 : 0.14),
    builder: (sheetContext) {
      bool isMuted = SoundService.instance.isMuted;
      bool hapticsEnabled = HapticsService.instance.isEnabled;

      return StatefulBuilder(
        builder: (modalContext, setModalState) {
          final appScope = AppThemeScope.maybeOf(modalContext);
          final localeScope = AppLocaleScope.maybeOf(modalContext);
          final activeLocale = localeScope?.locale ?? AppLocale.fa;
          final en = activeLocale.isEnglish;
          final activeMode = appScope?.themeMode ?? ThemeMode.system;
          final activeAccent = appScope?.accentId ?? AppAccentId.liquidBlue;
          final isAmoledDark = appScope?.amoledDark ?? false;
          final c = AppThemeScope.colorsOf(modalContext);

          return LiquidGlassSheet(
            borderRadius: 32,
            blurSigma: 28,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [c.ribbonMid, c.accent],
                          ),
                          border: Border.all(
                            color: Colors.white
                                .withValues(alpha: c.isDark ? 0.38 : 0.78),
                            width: 1.1,
                          ),
                        ),
                        child: Icon(
                          Icons.settings_rounded,
                          color: c.onAccent,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          en
                              ? '${AppConfig.appName} Settings'
                              : 'تنظیمات عمومی ${AppConfig.appName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      LiquidGlassIconButton(
                        key: const ValueKey('hub_settings_close_button'),
                        icon: Icons.close_rounded,
                        tooltip: en ? 'Close' : 'بستن',
                        size: 34,
                        color: c.textPrimary,
                        onTap: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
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
                        ? 'True neutral black keeping your accent color'
                        : 'پس‌زمینه مشکی خالص خنثی با حفظ رنگ تم',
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
                  const SizedBox(height: 14),
                  Text(
                    en
                        ? '${AppConfig.appName} • v${AppConfig.appVersion} • ${AppConfig.creatorNameEn}'
                        : '${AppConfig.appName} • نسخه ${AppConfig.appVersion} • ناشر و تولیدکننده: ${AppConfig.creatorNameFa}',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: c.textMuted),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
