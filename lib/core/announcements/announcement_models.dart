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
        'Discard Saved Game across all 8 game modes (with confirmation dialog) right from each lobby or header',
        'Snakes & Ladders natural pacing: human-like AI pause, dice tumble, square-by-square hop animation, smooth snake/ladder glides & clear Challenge shift timing',
        'Hokm illustrated court cards (King, Queen, Jack) with crisp vector suit icons, classic pip grids (2–10) & dual corner indices',
        'True pre-v2.2 (v2.1-level) 120Hz menu & sheet smoothness: zero live BackdropFilter passes in cards, sheets, announcements, stats & settings',
      ];
    }
    return const [
      'امکان حذف بازی ذخیره‌شده (با پنجره تأیید) برای هر 8 بازی مستقیماً از لابی یا نوار بالا',
      'سرعت طبیعی و قابل‌دنبال در مار و پله: مکث هوش مصنوعی، انیمیشن چرخش تاس، پرش خانه به خانه، سر خوردن نرم روی مار/نردبان و تغییر واضح در حالت چالشی',
      'کارت‌های تصویری جدید در حکم (شاه، بی‌بی و سرباز) با آیکون‌های وکتوری شفاف، چیدمان کلاسیک خال‌ها (2 تا 10) و شماره دوگوشه',
      'بازگشت روانی 120 هرتزی مشابه نسخه 2.1 در منوها، اعلان‌ها و پنجره‌ها با حذف کامل بلورهای سنگین',
    ];
  }
}
