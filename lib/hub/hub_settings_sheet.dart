import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/sound/sound_service.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/board_theme.dart';
import '../core/widgets/dice_color_picker.dart';
import '../core/widgets/update_check_row.dart';

/// General Mini Game settings bottom sheet featuring:
/// - Live ThemeMode selector (System / Dark / Light)
/// - Live 5-palette Accent Color picker
/// - Global Sound toggle, Shared Dice Color picker & Android Update Check
Future<void> showHubSettingsSheet(BuildContext context) {
  final boardPalette = BoardThemeScope.of(context);
  final boardScope = BoardThemeScope.maybeScope(context);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      bool isMuted = SoundService.instance.isMuted;
      DiceColorId diceColor = boardScope?.diceColorId ?? DiceColorId.classic;

      return StatefulBuilder(
        builder: (modalContext, setModalState) {
          final appScope = AppThemeScope.maybeOf(modalContext);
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
                        Icon(
                          Icons.settings_rounded,
                          color: c.accentStrong,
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
                              color: c.accentStrong,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('hub_settings_close_button'),
                          tooltip: 'بستن',
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          icon: Icon(
                            Icons.close_rounded,
                            color: c.textPrimary,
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

                    // ThemeMode selector (System / Dark / Light)
                    _AppearanceModeCard(
                      colors: c,
                      selectedMode: activeMode,
                      onSelectMode: (mode) {
                        appScope?.onSelectThemeMode(mode);
                        setModalState(() {});
                      },
                    ),
                    const SizedBox(height: 10),

                    // Pure Black / AMOLED Dark toggle
                    _AmoledDarkTile(
                      colors: c,
                      enabled: isAmoledDark,
                      onTap: () {
                        appScope?.onToggleAmoledDark(!isAmoledDark);
                        setModalState(() {});
                      },
                    ),
                    const SizedBox(height: 10),

                    // Accent color palette picker (5 curated palettes)
                    _AccentPaletteCard(
                      colors: c,
                      selectedAccent: activeAccent,
                      onSelectAccent: (accent) {
                        appScope?.onSelectAccent(accent);
                        setModalState(() {});
                      },
                    ),
                    const SizedBox(height: 10),

                    // Global sound toggle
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
                          color: c.surfaceMuted,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: isMuted ? c.border : c.borderStrong,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isMuted
                                  ? Icons.volume_off_rounded
                                  : Icons.volume_up_rounded,
                              size: 20,
                              color: isMuted ? c.textMuted : c.accentStrong,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'افکت‌های صوتی بازی‌ها',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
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
                                    ? c.surfaceElevated
                                    : c.successBg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isMuted
                                      ? c.border
                                      : c.success.withValues(alpha: 0.6),
                                ),
                              ),
                              child: Text(
                                isMuted ? 'بی‌صدا' : 'روشن',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: isMuted ? c.textMuted : c.success,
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
                      '${AppConfig.appName} • نسخه ${AppConfig.appVersionFa} • ناشر و تولیدکننده: ${AppConfig.creatorNameFa}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: c.textMuted,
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

class _AppearanceModeCard extends StatelessWidget {
  const _AppearanceModeCard({
    required this.colors,
    required this.selectedMode,
    required this.onSelectMode,
  });

  final AppResolvedColors colors;
  final ThemeMode selectedMode;
  final ValueChanged<ThemeMode> onSelectMode;

  @override
  Widget build(BuildContext context) {
    final options = <(ThemeMode, IconData)>[
      (ThemeMode.system, Icons.brightness_auto_rounded),
      (ThemeMode.dark, Icons.dark_mode_rounded),
      (ThemeMode.light, Icons.light_mode_rounded),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'حالت روشنایی برنامه:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (int i = 0; i < options.length; i++) ...[
                Expanded(
                  child: _ThemeModeButton(
                    buttonKey: ValueKey(
                      'theme_mode_${themeModeToStorageKey(options[i].$1)}',
                    ),
                    label: themeModeTitleFa(options[i].$1),
                    icon: options[i].$2,
                    isSelected: selectedMode == options[i].$1,
                    colors: colors,
                    onTap: () => onSelectMode(options[i].$1),
                  ),
                ),
                if (i < options.length - 1) const SizedBox(width: 6),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemeModeButton extends StatelessWidget {
  const _ThemeModeButton({
    required this.buttonKey,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.colors,
    required this.onTap,
  });

  final Key buttonKey;
  final String label;
  final IconData icon;
  final bool isSelected;
  final AppResolvedColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: buttonKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected ? colors.accent : colors.surfaceElevated,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: isSelected ? colors.accentStrong : colors.border,
            width: isSelected ? 1.4 : 0.9,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? colors.onAccent : colors.textMuted,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? colors.onAccent : colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmoledDarkTile extends StatelessWidget {
  const _AmoledDarkTile({
    required this.colors,
    required this.enabled,
    required this.onTap,
  });

  final AppResolvedColors colors;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const ValueKey('hub_amoled_dark_toggle'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: colors.surfaceMuted,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: enabled ? colors.borderStrong : colors.border,
            width: enabled ? 1.3 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.contrast_rounded,
              size: 19,
              color: enabled ? colors.accentStrong : colors.textMuted,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'دارک کامل (AMOLED مشکی)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: enabled ? colors.accentStrong : colors.textPrimary,
                    ),
                  ),
                  Text(
                    'پس‌زمینه مشکی خالص خنثی با حفظ رنگ تم انتخابی شما',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: enabled ? colors.accent : colors.surfaceElevated,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: enabled ? colors.accentStrong : colors.border,
                ),
              ),
              child: Text(
                enabled ? 'روشن' : 'خاموش',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: enabled ? colors.onAccent : colors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccentPaletteCard extends StatelessWidget {
  const _AccentPaletteCard({
    required this.colors,
    required this.selectedAccent,
    required this.onSelectAccent,
  });

  final AppResolvedColors colors;
  final AppAccentId selectedAccent;
  final ValueChanged<AppAccentId> onSelectAccent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'رنگ تم اپلیکیشن:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final spec in AppAccents.all)
                _AccentChip(
                  chipKey: ValueKey('app_accent_${spec.id.storageKey}'),
                  spec: spec,
                  isSelected: selectedAccent == spec.id,
                  colors: colors,
                  onTap: () => onSelectAccent(spec.id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccentChip extends StatelessWidget {
  const _AccentChip({
    required this.chipKey,
    required this.spec,
    required this.isSelected,
    required this.colors,
    required this.onTap,
  });

  final Key chipKey;
  final AppAccentSpec spec;
  final bool isSelected;
  final AppResolvedColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: chipKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? colors.accent.withValues(alpha: colors.isDark ? 0.26 : 0.14)
              : colors.surfaceElevated,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: isSelected ? colors.accentStrong : colors.border,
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
                color: spec.swatch,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.7),
                  width: 0.9,
                ),
              ),
            ),
            const SizedBox(width: 5),
            Text(
              spec.id.titleFa,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? colors.accentStrong : colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
