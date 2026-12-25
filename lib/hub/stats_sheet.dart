import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_l10n.dart';
import '../core/stats/stats_service.dart';
import '../core/theme/app_theme.dart';
import 'game_registry.dart';

/// Clean bottom sheet showing offline played/won counters for all 3 games,
/// with a reset action. All numbers stay in English digits (0-9).
Future<void> showLocalStatsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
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

          return SafeArea(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: c.surface,
                border: Border.all(color: c.borderStrong, width: 1.3),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  Row(
                    children: [
                      Icon(Icons.bar_chart_rounded,
                          color: c.accentStrong, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          en ? 'Offline Stats' : 'آمار آفلاین بازی‌ها',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: c.accentStrong,
                          ),
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('stats_close_button'),
                        onPressed: () => Navigator.of(sheetCtx).pop(),
                        icon: Icon(Icons.close_rounded, color: c.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: c.accent.withValues(alpha: c.isDark ? 0.16 : 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.borderStrong),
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
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: c.surfaceMuted,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: c.border),
                          ),
                          child: Row(
                            children: [
                              Icon(game.icon,
                                  size: 20, color: game.accentColor),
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
                                    FontFeature.tabularFigures()
                                  ],
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const ValueKey('stats_reset_button'),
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
            fontWeight: FontWeight.bold,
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
