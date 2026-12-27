import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/board_theme.dart';
import 'khatam_painter.dart';

/// Handcrafted "درباره بازی" dialog crediting محمد محرمی as publisher & creator.
class TakhtehAboutDialog extends StatelessWidget {
  const TakhtehAboutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final p = BoardThemeScope.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 340),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [p.woodFrameMid, p.woodFrameDark, p.woodDarkest],
            ),
            border: Border.all(color: p.goldBright, width: 1.6),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.8),
                blurRadius: 20,
              ),
            ],
          ),
          child: CustomPaint(
            foregroundPainter: KhatamFramePainter(
              palette: p,
              borderRadius: 18,
              stripInset: 3,
              stripWidth: 5,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const KhatamStarEmblem(size: 26),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'درباره تخت جمشید',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: p.goldBright,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: p.woodDarkest.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: p.goldAccent.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'ناشر و تولیدکننده: محمد محرمی',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: p.goldBright,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${AppConfig.appName} • تخت جمشید • نسخه ${AppConfig.appVersionFa}',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: p.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'بازی دو نفره آفلاین تخته‌نرد ایرانی با قوانین کامل، جدول امتیاز مسابقه و چهار تم اصیل ایرانی — بدون تبلیغ و بدون امکانات تجاری.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: p.textCream,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    key: const ValueKey('about_close_button'),
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 5,
                      ),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('بستن'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
