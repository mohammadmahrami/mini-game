import '../config/app_config.dart';
import '../storage/prefs_service.dart';
import 'announcement_models.dart';
import 'announcements_backend_io.dart'
    if (dart.library.js_interop) 'announcements_backend_web.dart' as backend;

export 'announcement_models.dart';

/// Serverless announcements & What's New service backed by GitHub raw JSON
/// and offline [PrefsService] caching.
class AnnouncementsService {
  AnnouncementsService._();

  static final AnnouncementsService instance = AnnouncementsService._();

  List<AnnouncementItem> _items = const [];
  Set<String> _readIds = {};

  List<AnnouncementItem> get items => List.unmodifiable(_items);
  Set<String> get readIds => Set.unmodifiable(_readIds);

  int get unreadCount =>
      _items.where((item) => !_readIds.contains(item.id)).length;

  /// Loads cached announcements and read state offline, then refreshes from
  /// GitHub raw URL if reachable.
  Future<List<AnnouncementItem>> loadAndRefresh() async {
    _readIds = await PrefsService.instance.loadReadAnnouncementIds();
    final cachedRaw = await PrefsService.instance.loadAnnouncementsCacheJson();
    if (cachedRaw != null && cachedRaw.trim().isNotEmpty) {
      _items = AnnouncementItem.parseList(cachedRaw);
    }

    final remoteRaw = await backend.fetchAnnouncementsRaw(
      AppConfig.announcementsJsonUrl,
      timeout: const Duration(seconds: 5),
    );
    if (remoteRaw != null) {
      final parsed = AnnouncementItem.parseList(remoteRaw);
      if (parsed.isNotEmpty) {
        _items = parsed;
        await PrefsService.instance.saveAnnouncementsCacheJson(remoteRaw);
      }
    }
    return _items;
  }

  Future<void> markAllRead() async {
    if (_items.isEmpty) return;
    _readIds = {..._readIds, for (final item in _items) item.id};
    await PrefsService.instance.saveReadAnnouncementIds(_readIds);
  }

  /// Checks whether the one-time "What's New" dialog should be shown for
  /// [AppConfig.appVersion], and marks it as seen once checked.
  Future<bool> checkAndMarkWhatsNew() async {
    final lastSeen = await PrefsService.instance.loadLastSeenVersion();
    final shouldShow = WhatsNewGate.shouldShow(
      currentVersion: AppConfig.appVersion,
      lastSeenVersion: lastSeen,
    );
    if (shouldShow) {
      await PrefsService.instance.saveLastSeenVersion(AppConfig.appVersion);
    }
    return shouldShow;
  }
}
