import 'dart:convert';

/// A single notice fetched from `announcements.json` in the GitHub repository.
class AnnouncementItem {
  const AnnouncementItem({
    required this.id,
    required this.date,
    required this.titleFa,
    required this.titleEn,
    required this.bodyFa,
    required this.bodyEn,
    this.tag = '',
  });

  factory AnnouncementItem.fromJson(Map<String, dynamic> json) {
    return AnnouncementItem(
      id: (json['id'] as String?)?.trim() ?? '',
      date: (json['date'] as String?)?.trim() ?? '',
      titleFa: (json['titleFa'] as String?)?.trim() ?? '',
      titleEn: (json['titleEn'] as String?)?.trim() ?? '',
      bodyFa: (json['bodyFa'] as String?)?.trim() ?? '',
      bodyEn: (json['bodyEn'] as String?)?.trim() ?? '',
      tag: (json['tag'] as String?)?.trim() ?? '',
    );
  }

  final String id;
  final String date;
  final String titleFa;
  final String titleEn;
  final String bodyFa;
  final String bodyEn;
  final String tag;

  String title({required bool isEn}) =>
      isEn ? (titleEn.isNotEmpty ? titleEn : titleFa) : (titleFa.isNotEmpty ? titleFa : titleEn);

  String body({required bool isEn}) =>
      isEn ? (bodyEn.isNotEmpty ? bodyEn : bodyFa) : (bodyFa.isNotEmpty ? bodyFa : bodyEn);

  /// Parses `announcements.json` safely, ignoring malformed entries.
  static List<AnnouncementItem> parseList(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(rawJson);
      final list = decoded is Map<String, dynamic>
          ? decoded['announcements']
          : (decoded is List ? decoded : null);
      if (list is! List) return const [];
      return [
        for (final item in list)
          if (item is Map<String, dynamic> &&
              ((item['id'] as String?)?.trim().isNotEmpty ?? false))
            AnnouncementItem.fromJson(item),
      ];
    } catch (_) {
      return const [];
    }
  }
}

/// Pure testable gate that decides whether the one-time "What's New" dialog
/// should appear for [currentVersion] given [lastSeenVersion].
class WhatsNewGate {
  const WhatsNewGate._();

  static bool shouldShow({
    required String currentVersion,
    required String? lastSeenVersion,
  }) {
    final cleanCurrent = currentVersion.trim();
    if (cleanCurrent.isEmpty) return false;
    final cleanSeen = lastSeenVersion?.trim() ?? '';
    return cleanSeen != cleanCurrent;
  }

  static List<String> changelogForCurrentVersion({required bool isEn}) {
    if (isEn) {
      return const [
        'Uniform sculpted Military Chess set (default) + Classic, Modern & Royal styles',
        '5 piece color sets & 5 modern framed board themes with live preview',
        'Smooth sliding move animations, White/Black/Random side choice & Hint button',
        'Offline opening book & slower, more natural human-like AI pacing across all games',
        'Security hardening: strict HTTPS updater checks, size caps & APK path validation',
      ];
    }
    return const [
      'ست جدید مهره‌های مجسمه‌ای نظامی (پیش‌فرض) در کنار کلاسیک، مدرن و سلطنتی',
      '5 ترکیب رنگ مهره و 5 طرح صفحه مدرن با پیش‌نمایش زنده',
      'انیمیشن نرم حرکت مهره‌ها، انتخاب رنگ سفید/مشکی/تصادفی و دکمه راهنما',
      'کتابچه شروع بازی آفلاین و سرعت طبیعی‌تر هوش مصنوعی در همه بازی‌ها',
      'سخت‌سازی امنیتی: اجبار HTTPS در آپدیت، سقف حجم دانلود و بررسی مسیر APK',
    ];
  }
}
