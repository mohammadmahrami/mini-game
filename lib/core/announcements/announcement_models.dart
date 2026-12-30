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
        'New Persian Hokm (4-player team card game) with deal 5 -> choose trump -> deal 8, Kot & Hakem rotation',
        'New offline 2048 puzzle with swipe controls, undo step, best score & save/resume',
        'Crystal Liquid Glass 2026-2027 redesign with flowing 3D glass ribbon backdrop & new Liquid Blue theme',
        'Frosted translucent Settings, Stats & Announcements sheets + dice color picker moved inside each dice game',
        'Pinned favorite games, offline JSON backup/restore, Smart Hints & 120Hz Win Confetti',
      ];
    }
    return const [
      'بازی جدید حکم ایرانی (4 نفره تیمی) با پخش 5+8 کارت، انتخاب حکم، کت، حاکم‌کت و هوش مصنوعی',
      'بازی جدید 2048 آفلاین با کنترل لمسی، برگشت حرکت، ذخیره رکورد و ادامه بازی',
      'بازطراحی کامل لیکوئید گلس کریستالی با پس‌زمینه موج شیشه‌ای سه‌بعدی و تم جدید آبی کریستالی',
      'شیت‌های شیشه‌ای شفاف برای تنظیمات، آمار و اعلان‌ها و انتقال انتخاب رنگ تاس به داخل هر بازی تاس‌دار',
      'پین‌کردن بازی‌های محبوب، بکاپ/بازیابی JSON آفلاین، راهنمای هوشمند و افکت کانفتی برد 120 هرتز',
    ];
  }
}
