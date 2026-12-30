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
        'Fixed lag and stutter introduced in v2.2.0 across Hub, sheets, and all 8 games',
        'Removed heavy per-card and per-button live GPU BackdropFilter blur passes for locked 120Hz smoothness',
        'Optimized Liquid Glass ribbon backdrop, Chess piece shadows, sliding animations, Hokm hand & 2048 grid with RepaintBoundary',
        'Kept all 8 games, features, themes, and game rules 100% intact',
      ];
    }
    return const [
      'رفع کامل مشکل کندی و لگ پس از نسخه 2.2.0 در صفحه اصلی، منوها و همه بازی‌ها',
      'حذف لایه‌های سنگین بلور هم‌زمان (BackdropFilter) از کارت‌ها و دکمه‌ها برای اجرای کاملاً روان 120 هرتز',
      'بهینه‌سازی پس‌زمینه لیکوئید گلس، سایه مهره‌های شطرنج، حرکت مهره‌ها، دست کارت حکم و جدول 2048 با RepaintBoundary',
      'حفظ کامل تمام 8 بازی، ظاهر لیکوئید گلس، امکانات و منطق بازی‌ها بدون هیچ تغییری',
    ];
  }
}
