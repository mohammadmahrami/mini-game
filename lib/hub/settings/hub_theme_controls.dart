import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_l10n.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/liquid_glass.dart';

/// Language selector card (Persian RTL / English LTR) styled as Liquid Glass.
class HubLanguageCard extends StatelessWidget {
  const HubLanguageCard({
    super.key,
    required this.colors,
    required this.selectedLocale,
    required this.onSelectLocale,
  });

  final AppResolvedColors colors;
  final AppLocale selectedLocale;
  final ValueChanged<AppLocale> onSelectLocale;

  @override
  Widget build(BuildContext context) {
    final en = selectedLocale.isEnglish;
    return LiquidGlassInnerTile(
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      child: Row(
        children: [
          Icon(Icons.translate_rounded, size: 19, color: colors.accentStrong),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              en ? 'Language' : 'زبان برنامه',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          for (final loc in AppLocale.values)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 5),
              child: _GlassPillOption(
                optionKey: ValueKey('hub_lang_${loc.storageKey}'),
                label: loc.label,
                isSelected: selectedLocale == loc,
                colors: colors,
                onTap: () => onSelectLocale(loc),
              ),
            ),
        ],
      ),
    );
  }
}

/// Appearance mode selector (System / Dark / Light) styled as Liquid Glass.
class HubAppearanceModeCard extends StatelessWidget {
  const HubAppearanceModeCard({
    super.key,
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

    return LiquidGlassInnerTile(
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppL10n.t(context, 'حالت روشنایی برنامه:', 'Appearance Mode:'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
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
                    label: AppL10n.themeModeLabel(context, options[i].$1),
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

class _GlassPillOption extends StatelessWidget {
  const _GlassPillOption({
    required this.optionKey,
    required this.label,
    required this.isSelected,
    required this.colors,
    required this.onTap,
  });

  final Key optionKey;
  final String label;
  final bool isSelected;
  final AppResolvedColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = colors.isDark;
    return GestureDetector(
      key: optionKey,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(99),
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.ribbonMid, colors.accent],
                )
              : null,
          color: isSelected
              ? null
              : Colors.white.withValues(alpha: isDark ? 0.08 : 0.42),
          border: Border.all(
            color: isSelected
                ? Colors.white.withValues(alpha: isDark ? 0.36 : 0.72)
                : Colors.white.withValues(alpha: isDark ? 0.16 : 0.78),
            width: 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? colors.onAccent : colors.textPrimary,
          ),
        ),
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
    final isDark = colors.isDark;
    return GestureDetector(
      key: buttonKey,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.ribbonMid, colors.accent],
                )
              : null,
          color: isSelected
              ? null
              : Colors.white.withValues(alpha: isDark ? 0.08 : 0.42),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: isSelected
                ? Colors.white.withValues(alpha: isDark ? 0.40 : 0.76)
                : Colors.white.withValues(alpha: isDark ? 0.16 : 0.78),
            width: isSelected ? 1.2 : 0.95,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: colors.accent
                        .withValues(alpha: isDark ? 0.34 : 0.22),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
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
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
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

class _AccentPill extends StatelessWidget {
  const _AccentPill({
    required this.spec,
    required this.isSelected,
    required this.isDark,
    required this.colors,
    required this.en,
    required this.onTap,
  });

  final AppAccentSpec spec;
  final bool isSelected;
  final bool isDark;
  final AppResolvedColors colors;
  final bool en;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey('app_accent_${spec.id.storageKey}'),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? spec.swatch.withValues(alpha: isDark ? 0.30 : 0.18)
              : Colors.white.withValues(alpha: isDark ? 0.07 : 0.44),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: isSelected
                ? spec.swatch.withValues(alpha: isDark ? 0.88 : 0.78)
                : Colors.white.withValues(alpha: isDark ? 0.16 : 0.80),
            width: isSelected ? 1.45 : 0.95,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: spec.swatch,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.92),
                  width: 1.0,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                spec.id.label(isEn: en),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Curated accent color palette picker for Mini Game shell & Hub.
class HubAccentPaletteCard extends StatelessWidget {
  const HubAccentPaletteCard({
    super.key,
    required this.colors,
    required this.selectedAccent,
    required this.onSelectAccent,
  });

  final AppResolvedColors colors;
  final AppAccentId selectedAccent;
  final ValueChanged<AppAccentId> onSelectAccent;

  @override
  Widget build(BuildContext context) {
    final en = AppL10n.isEn(context);
    final isDark = colors.isDark;
    return LiquidGlassInnerTile(
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppL10n.t(context, 'رنگ تم اپلیکیشن:', 'Accent Color:'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (int row = 0; row < AppAccents.all.length; row += 2)
                Row(
                  children: [
                    for (int col = 0;
                        col < 2 && row + col < AppAccents.all.length;
                        col++) ...[
                      if (col > 0) const SizedBox(width: 6),
                      Expanded(
                        child: _AccentPill(
                          spec: AppAccents.all[row + col],
                          isSelected:
                              selectedAccent == AppAccents.all[row + col].id,
                          isDark: isDark,
                          colors: colors,
                          en: en,
                          onTap: () =>
                              onSelectAccent(AppAccents.all[row + col].id),
                        ),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
