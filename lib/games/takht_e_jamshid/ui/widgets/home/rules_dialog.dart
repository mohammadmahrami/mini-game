import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/app_l10n.dart';
import '../../../../../core/theme/board_theme.dart';
import '../khatam_painter.dart';

/// Concise bilingual Backgammon rules modal dialog (Western digits 0-9).
class RulesDialog extends StatelessWidget {
  const RulesDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final p = BoardThemeScope.of(context);
    final en = AppL10n.isEn(context);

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
                        en ? 'Persian Backgammon Rules' : 'قوانین تخته‌نرد ایرانی',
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
                        en ? 'Close' : 'بستن',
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
                          title: en ? 'Opening Roll & Doubles:' : 'قرعه شروع و تاس جفت:',
                          body: en
                              ? 'A single-die opening roll decides who starts using both dice. Doubles grant 4 moves of that value.'
                              : 'ابتدای دست با قرعه تک‌تاس شروع‌کننده مشخص می‌شود و همان دو تاس حرکت اول است. هر تاس جفت معادل 4 حرکت هم‌اندازه است.',
                        ),
                        _RuleBullet(
                          palette: p,
                          title: en ? 'Hitting & Bar:' : 'زدن مهره و بار (Bar):',
                          body: en
                              ? 'Landing on a single opponent checker (blot) sends it to the bar. You must re-enter all bar checkers before other moves.'
                              : 'فرود آمدن روی مهره تک حریف، آن را به بار وسط می‌فرستد. بازیکن تا همه مهره‌های روی بار را وارد تخته نکند، اجازه حرکت دیگری ندارد.',
                        ),
                        _RuleBullet(
                          palette: p,
                          title: en ? 'Bearing Off:' : 'خروج مهره (Bearing Off):',
                          body: en
                              ? 'You may bear off only when all 15 of your checkers are inside your 6-point home board.'
                              : 'تنها زمانی که هر 15 مهره شما در 6 خانه خودی جمع شوند، می‌توانید مهره‌ها را از تخته خارج کنید.',
                        ),
                        _RuleBullet(
                          palette: p,
                          title: en ? 'Match Scoring:' : 'امتیازدهی پایان دست:',
                          body: en
                              ? 'Single win: 1 pt, Gammon (opponent bore off 0): 2 pts, Backgammon (opponent has checker on bar or your home): 3 pts.'
                              : 'برد عادی 1 امتیاز، مارس (حریف هیچ مهره‌ای خارج نکرده) 2 امتیاز، و سگ‌مارس (حریف مهره‌ای در بار یا خانه شما دارد) 3 امتیاز دارد.',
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
