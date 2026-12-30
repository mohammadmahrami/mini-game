import 'package:material_ui/material_ui.dart';

/// Supported UI languages for Mini Game.
/// Per project standard, digits stay Western Arabic (0-9) in BOTH languages.
enum AppLocale {
  fa('fa', 'فارسی', TextDirection.rtl),
  en('en', 'English', TextDirection.ltr);

  const AppLocale(this.storageKey, this.label, this.direction);

  final String storageKey;
  final String label;
  final TextDirection direction;

  bool get isEnglish => this == AppLocale.en;
  Locale get flutterLocale =>
      this == AppLocale.en ? const Locale('en', 'US') : const Locale('fa', 'IR');

  static AppLocale fromStorageKey(String? raw) {
    if (raw == 'en') return AppLocale.en;
    return AppLocale.fa;
  }
}

/// Lightweight, zero-dependency localization scope propagated across the app.
class AppLocaleScope extends InheritedWidget {
  const AppLocaleScope({
    super.key,
    required this.locale,
    required this.onSelectLocale,
    required super.child,
  });

  final AppLocale locale;
  final ValueChanged<AppLocale> onSelectLocale;

  static AppLocaleScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppLocaleScope>();

  static AppLocale localeOf(BuildContext context) =>
      maybeOf(context)?.locale ?? AppLocale.fa;

  static bool isEn(BuildContext context) => localeOf(context).isEnglish;

  @override
  bool updateShouldNotify(AppLocaleScope oldWidget) =>
      locale != oldWidget.locale;
}

/// Concise bilingual lookup helper keeping all UI strings clean and centralized.
/// All numbers remain English digits (0-9) regardless of active [AppLocale].
class AppL10n {
  const AppL10n._();

  static AppLocale localeOf(BuildContext context) =>
      AppLocaleScope.localeOf(context);

  static bool isEn(BuildContext context) => AppLocaleScope.isEn(context);

  /// Picks [en] when English is active, otherwise [fa].
  static String t(BuildContext context, String fa, String en) =>
      isEn(context) ? en : fa;

  static String themeModeLabel(BuildContext context, ThemeMode mode) {
    final en = isEn(context);
    switch (mode) {
      case ThemeMode.system:
        return en ? 'System' : 'سیستم';
      case ThemeMode.dark:
        return en ? 'Dark' : 'تاریک';
      case ThemeMode.light:
        return en ? 'Light' : 'روشن';
    }
  }

  static String gameTitle(BuildContext context, String gameId) {
    final en = isEn(context);
    switch (gameId) {
      case 'takht_e_jamshid':
        return en ? 'Takht-e Jamshid' : 'تخت جمشید';
      case 'snakes_and_ladders':
        return en ? 'Snakes & Ladders' : 'مار و پله';
      case 'mensch':
      case 'ludo_mench':
        return en ? 'Mensch (Ludo)' : 'منچ';
      case 'connect_four':
        return en ? 'Connect 4' : 'چهار در یک';
      case 'othello':
        return en ? 'Othello (Reversi)' : 'اتللو';
      case 'chess':
        return en ? 'Chess' : 'شطرنج';
      case 'hokm':
        return en ? 'Hokm' : 'حکم';
      case 'game_2048':
        return '2048';
      default:
        return gameId;
    }
  }

  static String gameSubtitle(BuildContext context, String gameId) {
    final en = isEn(context);
    switch (gameId) {
      case 'takht_e_jamshid':
        return en
            ? 'Persian Backgammon • 2P & AI'
            : 'تخته‌نرد ایرانی • دونفره و هوش مصنوعی';
      case 'snakes_and_ladders':
        return en
            ? 'Classic 10x10 • 2-4 Players & AI'
            : 'کلاسیک 10x10 • 2 تا 4 نفره و هوش مصنوعی';
      case 'mensch':
      case 'ludo_mench':
        return en
            ? '4-Player Offline • Safe Squares & AI'
            : 'چهارنفره آفلاین با هوش مصنوعی و خانه‌های امن';
      case 'connect_four':
        return en
            ? '7x6 Gravity Grid • 2P & Minimax AI'
            : 'شبکه 7x6 • دونفره و هوش مصنوعی';
      case 'othello':
        return en
            ? '8x8 Flip Strategy • 2P & Smart AI'
            : 'صفحه 8x8 • دونفره و هوش مصنوعی';
      case 'chess':
        return en
            ? 'Full Rules • 2P & Minimax Isolate AI'
            : 'قوانین کامل • دونفره و هوش مصنوعی';
      case 'hokm':
        return en
            ? 'Classic Iranian 4-Player Card Game'
            : 'بازی کارتی اصیل ایرانی • 4 نفره';
      case 'game_2048':
        return en
            ? 'Classic Solo Slide & Merge Puzzle'
            : 'پازل رکوردی تک‌نفره';
      default:
        return '';
    }
  }
}
