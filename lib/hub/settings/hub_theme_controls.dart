import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_l10n.dart';
import '../../core/theme/app_theme.dart';

/// Language selector card (Persian RTL / English LTR).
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Icon(Icons.translate_rounded, size: 19, color: colors.accentStrong),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              en ? 'Language' : 'زبان برنامه',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          for (final loc in AppLocale.values)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4),
              child: ChoiceChip(
                key: ValueKey('hub_lang_${loc.storageKey}'),
                label: Text(loc.label, style: const TextStyle(fontSize: 11.5)),
                selected: selectedLocale == loc,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => onSelectLocale(loc),
              ),
            ),
        ],
      ),
    );
  }
}

/// Appearance mode selector (System / Dark / Light).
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
            AppL10n.t(context, 'حالت روشنایی برنامه:', 'Appearance Mode:'),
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

/// 5-palette accent color picker for Mini Game shell & Hub.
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
            AppL10n.t(context, 'رنگ تم اپلیکیشن:', 'Accent Color:'),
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
                InkWell(
                  key: ValueKey('app_accent_${spec.id.storageKey}'),
                  onTap: () => onSelectAccent(spec.id),
                  borderRadius: BorderRadius.circular(9),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: selectedAccent == spec.id
                          ? colors.accent
                              .withValues(alpha: colors.isDark ? 0.26 : 0.14)
                          : colors.surfaceElevated,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: selectedAccent == spec.id
                            ? colors.accentStrong
                            : colors.border,
                        width: selectedAccent == spec.id ? 1.4 : 0.9,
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
                            fontWeight: selectedAccent == spec.id
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: selectedAccent == spec.id
                                ? colors.accentStrong
                                : colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
