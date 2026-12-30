import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/liquid_glass.dart';

/// Reusable translucent Liquid Glass toggle tile used inside [HubSettingsSheet].
class HubToggleTile extends StatelessWidget {
  const HubToggleTile({
    super.key,
    required this.tileKey,
    required this.colors,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.isActive,
    required this.badgeText,
    required this.onTap,
    this.useAccentBadge = false,
  });

  final Key tileKey;
  final AppResolvedColors colors;
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool isActive;
  final String badgeText;
  final VoidCallback onTap;
  final bool useAccentBadge;

  @override
  Widget build(BuildContext context) {
    final isDark = colors.isDark;
    final badgeBg = isActive
        ? (useAccentBadge
            ? colors.accent
            : colors.success.withValues(alpha: isDark ? 0.28 : 0.20))
        : Colors.white.withValues(alpha: isDark ? 0.08 : 0.50);
    final badgeFg = isActive
        ? (useAccentBadge
            ? colors.onAccent
            : (isDark
                ? Color.lerp(colors.success, Colors.white, 0.25)!
                : Color.lerp(colors.success, Colors.black, 0.25)!))
        : colors.textMuted;
    final badgeBorder = isActive
        ? (useAccentBadge
            ? Colors.white.withValues(alpha: isDark ? 0.36 : 0.72)
            : colors.success.withValues(alpha: 0.58))
        : Colors.white.withValues(alpha: isDark ? 0.18 : 0.78);

    return GestureDetector(
      key: tileKey,
      onTap: onTap,
      child: LiquidGlassInnerTile(
        borderRadius: 18,
        highlighted: isActive && useAccentBadge,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(
              icon,
              size: 19,
              color: isActive ? colors.accentStrong : colors.textMuted,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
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
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: badgeBorder),
              ),
              child: Text(
                badgeText,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: badgeFg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
