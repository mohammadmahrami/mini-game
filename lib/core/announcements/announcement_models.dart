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

  static const int _maxRawJsonLength = 256 * 1024;
  static const int _maxItems = 50;

  static String _cap(Object? raw, int maxLen) {
    if (raw is! String) return '';
    final trimmed = raw.trim();
    return trimmed.length <= maxLen ? trimmed : trimmed.substring(0, maxLen);
  }

  factory AnnouncementItem.fromJson(Map<String, dynamic> json) {
    return AnnouncementItem(
      id: _cap(json['id'], 80),
      date: _cap(json['date'], 32),
      titleFa: _cap(json['titleFa'], 200),
      titleEn: _cap(json['titleEn'], 200),
      bodyFa: _cap(json['bodyFa'], 2000),
      bodyEn: _cap(json['bodyEn'], 2000),
      tag: _cap(json['tag'], 32),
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

  /// Parses `announcements.json` safely, ignoring malformed or oversized entries.
  static List<AnnouncementItem> parseList(String? rawJson) {
    if (rawJson == null ||
        rawJson.trim().isEmpty ||
        rawJson.length > _maxRawJsonLength) {
      return const [];
    }
    try {
      final decoded = jsonDecode(rawJson);
      final list = decoded is Map<String, dynamic>
          ? decoded['announcements']
          : (decoded is List ? decoded : null);
      if (list is! List) return const [];
      final items = <AnnouncementItem>[];
      for (final item in list) {
        if (items.length >= _maxItems) break;
        if (item is Map<String, dynamic>) {
          final parsed = AnnouncementItem.fromJson(item);
          if (parsed.id.isNotEmpty &&
              (parsed.titleFa.isNotEmpty || parsed.titleEn.isNotEmpty)) {
            items.add(parsed);
          }
        }
      }
      return items;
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
        'Snakes & Ladders Shifting Challenge Mode: snakes and ladders dynamically relocate after every roll!',
        'Modern 4-seat Hokm table: face-down opponent card fans, dealing/pickup/sweep animations, Trump Cut flash & Last Trick viewer',
        'Chess SAN move history strip + one-tap Copy PGN, and 2048 Arrow/WASD keyboard controls for Web & Desktop',
        'Locked 120Hz Liquid Glass fluidity: zero live BackdropFilter stalls in cards, menus & route transitions',
        'Full security hardening: strict GitHub repo URL allowlisting and safe schema/bounds validation on all saved states',
      ];
    }
    return const [
      'حالت چالشی جدید در مار و پله: جابه‌جایی پویا و تصادفی تمام مارها و نردبان‌ها بعد از هر پرتاب تاس!',
      'میز مدرن 4 نفره در حکم: نمایش کارت‌های بسته حریفان و یار، انیمیشن پخش/برداشتن/جمع‌کردن دست، نشان «برش» و دکمه «دست قبلی»',
      'نوار تاریخچه حرکت‌های شطرنج (SAN) با کپی سریع PGN و پشتیبانی کیبورد (فلش‌ها و WASD) در بازی 2048',
      'روانی کامل 120 هرتز در منوها و لیکوئید گلس بدون هیچ‌گونه افت فریم یا بلور سنگین',
      'سخت‌سازی امنیتی کامل در آپدیتر و اعتبارسنجی امن تمام فایل‌های ذخیره بازی‌ها',
    ];
  }
}
