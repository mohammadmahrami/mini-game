import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_l10n.dart';
import '../core/stats/stats_service.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/liquid_glass.dart';
import 'game_registry.dart';

/// Crystal Liquid Glass bottom sheet showing offline played/won counters for
/// all active games, with a reset action. All numbers stay in digits (0-9).
Future<void> showLocalStatsSheet(BuildContext context) {
  final isDarkOuter = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: isDarkOuter ? 0.30 : 0.14),
    builder: (sheetCtx) {
      var stats = StatsService.instance.cached;
      var requestedRefresh = false;
      return StatefulBuilder(
        builder: (modalCtx, setModalState) {
          if (!requestedRefresh) {
            requestedRefresh = true;
            StatsService.instance.load().then((fresh) {
              if (modalCtx.mounted) {
                setModalState(() => stats = fresh);
              }
            });
          }
          final c = AppThemeScope.colorsOf(modalCtx);
          final en = AppL10n.isEn(modalCtx);

          return LiquidGlassSheet(
            borderRadius: 32,
            blurSigma: 12,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.bar_chart_rounded,
                        color: c.accentStrong,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          en ? 'Offline Stats' : 'آمار آفلاین بازی‌ها',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      LiquidGlassIconButton(
                        key: const ValueKey('stats_close_button'),
                        icon: Icons.close_rounded,
                        tooltip: en ? 'Close' : 'بستن',
                        size: 34,
                        color: c.textPrimary,
                        onTap: () => Navigator.of(sheetCtx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LiquidGlassInnerTile(
                    borderRadius: 18,
                    highlighted: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatTotal(
                          label: en ? 'Total Games' : 'کل بازی‌ها',
                          value: '${stats.totalPlayed}',
                          colors: c,
                        ),
                        _StatTotal(
                          label: en ? 'Total Wins' : 'کل بردها',
                          value: '${stats.totalWins}',
                          colors: c,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final game in GameRegistry.availableGames) ...[
                    Builder(
                      builder: (_) {
                        final entry = stats.entryFor(game.id);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: LiquidGlassInnerTile(
                            borderRadius: 16,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  game.icon,
                                  size: 20,
                                  color: game.accentColor,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    AppL10n.gameTitle(modalCtx, game.id),
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                                Text(
                                  en
                                      ? 'Played: ${entry.played}  •  Wins: ${entry.wins}'
                                      : 'بازی: ${entry.played}  •  برد: ${entry.wins}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                    color: c.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const ValueKey('stats_reset_button'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.danger,
                      side: BorderSide(color: c.danger.withValues(alpha: 0.55)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: stats.totalPlayed == 0
                        ? null
                        : () async {
                            await StatsService.instance.resetAll();
                            setModalState(
                              () => stats = const LocalStatsSnapshot(),
                            );
                          },
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(en ? 'Reset All Stats' : 'ریست آمار بازی‌ها'),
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

class _StatTotal extends StatelessWidget {
  const _StatTotal({
    required this.label,
    required this.value,
    required this.colors,
  });

  final String label;
  final String value;
  final AppResolvedColors colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
            color: colors.accentStrong,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11.5, color: colors.textMuted),
        ),
      ],
    );
  }
}
