import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../l10n/app_l10n.dart';
import '../theme/app_theme.dart';
import '../widgets/liquid_glass.dart';
import 'announcements_service.dart';

/// Crystal Liquid Glass bottom sheet displaying cached/live announcements.
Future<void> showAnnouncementsSheet(BuildContext context) async {
  await AnnouncementsService.instance.markAllRead();
  if (!context.mounted) return;
  final isDarkOuter = Theme.of(context).brightness == Brightness.dark;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: isDarkOuter ? 0.30 : 0.14),
    builder: (sheetCtx) {
      final c = AppThemeScope.colorsOf(sheetCtx);
      final en = AppL10n.isEn(sheetCtx);
      final items = AnnouncementsService.instance.items;

      return LiquidGlassSheet(
        borderRadius: 32,
        blurSigma: 12,
        maxHeight: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.notifications_active_rounded,
                    color: c.accentStrong, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    en ? 'Announcements & News' : 'اعلان‌ها و تازه‌ها',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                LiquidGlassIconButton(
                  key: const ValueKey('announcements_close_button'),
                  icon: Icons.close_rounded,
                  tooltip: en ? 'Close' : 'بستن',
                  size: 34,
                  color: c.textPrimary,
                  onTap: () => Navigator.of(sheetCtx).pop(),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Flexible(
              child: items.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        en
                            ? 'No announcements yet. Connect to the internet to check for new notices.'
                            : 'فعلاً اعلان جدیدی ثبت نشده است. با اتصال به اینترنت اعلان‌های جدید دریافت می‌شوند.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.textMuted, fontSize: 13),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const BouncingScrollPhysics(),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, idx) {
                        final item = items[idx];
                        return LiquidGlassInnerTile(
                          borderRadius: 16,
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  if (item.tag.isNotEmpty) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: c.accent.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        item.tag,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: c.accentStrong,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  Expanded(
                                    child: Text(
                                      item.title(isEn: en),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                item.body(isEn: en),
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.45,
                                  color: c.textMuted,
                                ),
                              ),
                              if (item.date.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  item.date,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: c.textMuted.withValues(alpha: 0.75),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      );
    },
  );
}

/// Crisp one-time "What's New" dialog displayed automatically after an update.
Future<void> showWhatsNewDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final c = AppThemeScope.colorsOf(ctx);
      final en = AppL10n.isEn(ctx);
      final bullets = WhatsNewGate.changelogForCurrentVersion(isEn: en);

      return AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.borderStrong, width: 1.4),
        ),
        title: Row(
          children: [
            Icon(Icons.auto_awesome_rounded, color: c.accentStrong, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                en
                    ? 'What\'s New in v${AppConfig.appVersion}'
                    : 'تازه‌های نسخه ${AppConfig.appVersion}',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                  color: c.accentStrong,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final line in bullets)
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('• ',
                          style: TextStyle(
                              color: c.accentStrong,
                              fontWeight: FontWeight.bold)),
                      Expanded(
                        child: Text(
                          line,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.45,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            key: const ValueKey('whats_new_ok_button'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(en ? 'Awesome!' : 'عالیه!'),
          ),
        ],
      );
    },
  );
}
