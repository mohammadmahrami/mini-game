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
        'New full offline Chess game with 3-level Minimax AI on Isolate & full rules',
        'Clean Portrait lobby for Takht-e Jamshid (rotates to Landscape only on Play)',
        'Human-like AI thinking & move pacing across all 6 offline games',
        'In-app Announcements bell & automatic What\'s New changelog',
        'Smooth animated cold-start intro & staggered Hub cards',
      ];
    }
    return const [
      'بازی کامل شطرنج آفلاین با تمام قوانین و هوش مصنوعی 3 سطحی روی Isolate',
      'لابی عمودی جدید و تمیز برای تخت جمشید (چرخیدن به افقی فقط موقع شروع بازی)',
      'سرعت طبیعی و انسانی‌تر حرکات هوش مصنوعی در هر 6 بازی',
      'بخش اعلان‌ها و تازه‌های برنامه در هدر Hub (بدون نیاز به سرور)',
      'انیمیشن نرم ورود برنامه و نمایش تدریجی کارت‌های بازی',
    ];
  }
}
