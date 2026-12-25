import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Reusable compact toggle tile used inside [HubSettingsSheet].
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
    final badgeBg = isActive
        ? (useAccentBadge ? colors.accent : colors.successBg)
        : colors.surfaceElevated;
    final badgeFg = isActive
        ? (useAccentBadge ? colors.onAccent : colors.success)
        : colors.textMuted;
    final badgeBorder = isActive
        ? (useAccentBadge
            ? colors.accentStrong
            : colors.success.withValues(alpha: 0.6))
        : colors.border;

    return InkWell(
      key: tileKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: colors.surfaceMuted,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: isActive ? colors.borderStrong : colors.border,
            width: isActive ? 1.3 : 1.0,
          ),
        ),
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
                      fontWeight: FontWeight.w600,
                      color: isActive && useAccentBadge
                          ? colors.accentStrong
                          : colors.textPrimary,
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
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(8),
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
