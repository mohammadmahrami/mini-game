import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/board_theme.dart';
import '../khatam_painter.dart';

/// Concise Persian Backgammon rules modal dialog.
class RulesDialog extends StatelessWidget {
  const RulesDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final p = BoardThemeScope.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 350),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [p.woodFrameMid, p.woodFrameDark, p.woodDarkest],
          ),
          border: Border.all(color: p.goldBright, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.8),
              blurRadius: 22,
            ),
          ],
        ),
        child: CustomPaint(
          foregroundPainter: KhatamFramePainter(
            palette: p,
            borderRadius: 20,
            stripInset: 4,
            stripWidth: 5,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.menu_book_rounded,
                      color: p.goldBright,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'قوانین تخته‌نرد ایرانی',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: p.goldBright,
                        ),
                      ),
                    ),
                    TextButton(
                      key: const ValueKey('rules_close_button'),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        'بستن',
                        style: TextStyle(
                          color: p.goldBright,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _RuleBullet(
                          palette: p,
                          title: 'قرعه شروع و تاس جفت:',
                          body:
                              'ابتدای دست با قرعه تک‌تاس شروع‌کننده مشخص می‌شود و همان دو تاس حرکت اول است. هر تاس جفت معادل ۴ حرکت هم‌اندازه است.',
                        ),
                        _RuleBullet(
                          palette: p,
                          title: 'زدن مهره و بار (Bar):',
                          body:
                              'فرود آمدن روی مهره تک حریف، آن را به بار وسط می‌فرستد. بازیکن تا همه مهره‌های روی بار را وارد تخته نکند، اجازه حرکت دیگری ندارد.',
                        ),
                        _RuleBullet(
                          palette: p,
                          title: 'خروج مهره (Bearing Off):',
                          body:
                              'تنها زمانی که هر ۱۵ مهره شما در ۶ خانه خودی جمع شوند، می‌توانید مهره‌ها را از تخته خارج کنید.',
                        ),
                        _RuleBullet(
                          palette: p,
                          title: 'امتیازدهی پایان دست:',
                          body:
                              'برد عادی ۱ امتیاز، مارس (حریف هیچ مهره‌ای خارج نکرده) ۲ امتیاز، و سگ‌مارس (حریف مهره‌ای در بار یا خانه شما دارد) ۳ امتیاز دارد.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RuleBullet extends StatelessWidget {
  const _RuleBullet({
    required this.palette,
    required this.title,
    required this.body,
  });

  final BoardPalette palette;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 12,
            height: 1.5,
            color: palette.textCream,
          ),
          children: [
            TextSpan(
              text: '• $title ',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: palette.goldBright,
              ),
            ),
            TextSpan(text: body),
          ],
        ),
      ),
    );
  }
}
