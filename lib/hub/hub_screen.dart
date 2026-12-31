import 'package:material_ui/material_ui.dart';

import '../core/announcements/announcements_service.dart';
import '../core/announcements/announcements_sheet.dart';
import '../core/config/app_config.dart';
import '../core/l10n/app_l10n.dart';
import '../core/orientation/orientation_service.dart';
import '../core/sound/sound_service.dart';
import '../core/storage/prefs_service.dart';
import '../core/theme/app_theme.dart';
import '../core/update/update_service.dart';
import '../core/widgets/liquid_glass.dart';
import '../core/widgets/update_dialog.dart';
import '../games/takht_e_jamshid/ui/widgets/khatam_painter.dart';
import 'app_intro_overlay.dart';
import 'game_registry.dart';
import 'hub_settings_sheet.dart';
import 'stats_sheet.dart';

/// Modern 2026–2027 Liquid Glass Portrait Hub for "Mini Game".
/// Minimal, airy, translucent surfaces with pinned favorite games,
/// instant update prompt banner, announcements bell, stats, and FA/EN support.
class HubScreen extends StatefulWidget {
  const HubScreen({super.key, this.showIntro = false});

  final bool showIntro;

  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen> {
  final SoundService _sound = SoundService.instance;
  late bool _showingIntro;
  int _unreadAnnouncements = 0;
  ReleaseUpdateInfo? _availableUpdate;
  bool _updateDialogShown = false;
  Set<String> _favoriteIds = {};

  @override
  void initState() {
    super.initState();
    _showingIntro = widget.showIntro;
    OrientationService.setPortrait();
    _loadFavorites();
    _checkForAppUpdateInBackground();
    _loadAnnouncements();
    if (!_showingIntro && widget.showIntro) {
      _maybeShowWhatsNew();
    }
  }

  Future<void> _loadFavorites() async {
    final favs = await PrefsService.instance.loadFavoriteGameIds();
    if (!mounted) return;
    setState(() => _favoriteIds = favs);
  }

  Future<void> _toggleFavorite(String gameId) async {
    final next = Set<String>.from(_favoriteIds);
    if (next.contains(gameId)) {
      next.remove(gameId);
    } else {
      next.add(gameId);
    }
    setState(() => _favoriteIds = next);
    await PrefsService.instance.saveFavoriteGameIds(next);
  }

  Future<void> _loadAnnouncements() async {
    await AnnouncementsService.instance.loadAndRefresh();
    if (!mounted) return;
    setState(() {
      _unreadAnnouncements = AnnouncementsService.instance.unreadCount;
    });
  }

  Future<void> _maybeShowWhatsNew() async {
    final shouldShow = await AnnouncementsService.instance.checkAndMarkWhatsNew();
    if (!mounted || !shouldShow) return;
    await showWhatsNewDialog(context);
  }

  Future<void> _openAnnouncements() async {
    await showAnnouncementsSheet(context);
    if (!mounted) return;
    setState(() {
      _unreadAnnouncements = AnnouncementsService.instance.unreadCount;
    });
  }

  Future<void> _checkForAppUpdateInBackground() async {
    if (!UpdateService.instance.isSupported) return;
    final res = await UpdateService.instance.checkForUpdate(manual: false);
    if (!mounted) return;
    if (res.status == UpdateCheckStatus.updateAvailable && res.update != null) {
      setState(() => _availableUpdate = res.update);
      if (!_showingIntro && !_updateDialogShown) {
        _presentUpdateDialog(res.update!);
      }
    }
  }

  void _presentUpdateDialog(ReleaseUpdateInfo info) {
    if (_updateDialogShown || !mounted) return;
    _updateDialogShown = true;
    showDialog<void>(
      context: context,
      builder: (_) => UpdateAvailableDialog(info: info),
    );
  }

  Future<void> _launchGame(GameEntry game) async {
    if (!game.isAvailable || game.builder == null) return;
    if (game.orientation == GameOrientation.landscape) {
      OrientationService.setLandscape();
    } else {
      OrientationService.setPortrait();
    }
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 190),
        reverseTransitionDuration: const Duration(milliseconds: 155),
        pageBuilder: (_, _, _) => game.builder!(context),
        transitionsBuilder: (_, anim, _, child) {
          if (anim.status == AnimationStatus.completed) return child;
          final curved =
              CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.035),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
    OrientationService.setPortrait();
    if (mounted) setState(() {});
  }

  Future<void> _openSettings() async {
    await showHubSettingsSheet(context);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final available = List<GameEntry>.from(GameRegistry.availableGames)
      ..sort((a, b) {
        final af = _favoriteIds.contains(a.id) ? 0 : 1;
        final bf = _favoriteIds.contains(b.id) ? 0 : 1;
        return af.compareTo(bf);
      });

    return Scaffold(
      body: Stack(
        children: [
          // Flowing 3D glossy glass ribbon backdrop (RepaintBoundary cached)
          LiquidGlassBackdrop(colors: c),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Liquid Glass Header Bar
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [c.ribbonMid, c.accent],
                              ),
                              border: Border.all(
                                color: Colors.white
                                    .withValues(alpha: c.isDark ? 0.36 : 0.72),
                                width: 1.15,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: c.accent.withValues(
                                    alpha: c.isDark ? 0.42 : 0.28,
                                  ),
                                  blurRadius: 16,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.extension_rounded,
                              color: c.onAccent,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              AppConfig.appName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.2,
                                color: c.accentStrong,
                              ),
                            ),
                          ),
                          LiquidGlassIconButton(
                            key: const ValueKey('hub_announcements_button'),
                            icon: Icons.notifications_none_rounded,
                            tooltip: en ? 'Announcements' : 'اعلان‌ها',
                            size: 38,
                            badgeCount: _unreadAnnouncements,
                            onTap: _openAnnouncements,
                          ),
                          const SizedBox(width: 6),
                          LiquidGlassIconButton(
                            key: const ValueKey('hub_stats_button'),
                            icon: Icons.bar_chart_rounded,
                            tooltip: en ? 'Offline Stats' : 'آمار بازی‌ها',
                            size: 38,
                            onTap: () => showLocalStatsSheet(context),
                          ),
                          const SizedBox(width: 6),
                          LiquidGlassIconButton(
                            key: const ValueKey('hub_mute_button'),
                            icon: _sound.isMuted
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                            tooltip: _sound.isMuted
                                ? (en ? 'Unmute' : 'روشن کردن صدا')
                                : (en ? 'Mute' : 'بی‌صدا کردن'),
                            size: 38,
                            color: _sound.isMuted
                                ? c.textMuted.withValues(alpha: 0.65)
                                : c.accentStrong,
                            onTap: () => setState(() => _sound.toggleMute()),
                          ),
                          const SizedBox(width: 6),
                          LiquidGlassIconButton(
                            key: const ValueKey('hub_settings_button'),
                            icon: Icons.settings_rounded,
                            tooltip: en ? 'Settings' : 'تنظیمات عمومی',
                            size: 38,
                            onTap: _openSettings,
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      if (_availableUpdate != null) ...[
                        _UpdateAvailableBanner(
                          info: _availableUpdate!,
                          colors: c,
                          en: en,
                          onTap: () => showDialog<void>(
                            context: context,
                            builder: (_) =>
                                UpdateAvailableDialog(info: _availableUpdate!),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],

                      // Scrollable 2-column Liquid Glass Game Grid
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Text(
                                  en ? 'Available Games' : 'بازی‌های آماده',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: c.textMuted,
                                  ),
                                ),
                              ),
                              for (int idx = 0; idx < available.length; idx++) ...[
                                TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0.0, end: 1.0),
                                  duration:
                                      Duration(milliseconds: 165 + idx * 32),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, value, child) {
                                    if (value >= 0.999) return child!;
                                    return Opacity(
                                      opacity: value,
                                      child: Transform.translate(
                                        offset: Offset(0, (1 - value) * 10),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: RepaintBoundary(
                                    child: _GlassGameCard(
                                      game: available[idx],
                                      colors: c,
                                      isFavorite: _favoriteIds
                                          .contains(available[idx].id),
                                      onToggleFavorite: () =>
                                          _toggleFavorite(available[idx].id),
                                      onTap: () => _launchGame(available[idx]),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),
                      Text(
                        en
                            ? '${AppConfig.appName} • v${AppConfig.appVersion} • ${AppConfig.creatorNameEn}'
                            : '${AppConfig.appName} • نسخه ${AppConfig.appVersion} • ناشر و تولیدکننده: ${AppConfig.creatorNameFa}',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 10.5, color: c.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_showingIntro)
            Positioned.fill(
              child: AppIntroOverlay(
                onCompleted: () {
                  if (!mounted) return;
                  setState(() => _showingIntro = false);
                  _maybeShowWhatsNew();
                  if (_availableUpdate != null && !_updateDialogShown) {
                    _presentUpdateDialog(_availableUpdate!);
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _GlassGameCard extends StatelessWidget {
  const _GlassGameCard({
    required this.game,
    required this.colors,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
  });

  final GameEntry game;
  final AppResolvedColors colors;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final en = AppL10n.isEn(context);
    return LiquidPressScale(
      onTap: onTap,
      child: LiquidGlassCard(
        key: ValueKey('game_card_${game.id}'),
        borderRadius: 24,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        borderColor: isFavorite
            ? colors.accentStrong.withValues(alpha: 0.75)
            : null,
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: game.id == 'takht_e_jamshid'
                    ? (colors.isDark
                        ? const Color(0xCC241108)
                        : Colors.white.withValues(alpha: 0.56))
                    : game.accentColor
                        .withValues(alpha: colors.isDark ? 0.22 : 0.14),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: Colors.white
                      .withValues(alpha: colors.isDark ? 0.28 : 0.85),
                  width: 1.15,
                ),
              ),
              child: Center(
                child: game.id == 'takht_e_jamshid'
                    ? const KhatamStarEmblem(size: 26)
                    : Icon(game.icon, size: 24, color: game.accentColor),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      AppL10n.gameTitle(context, game.id),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  if (game.badgeLabel == 'جدید') ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: game.accentColor
                            .withValues(alpha: colors.isDark ? 0.26 : 0.18),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: game.accentColor
                              .withValues(alpha: colors.isDark ? 0.42 : 0.30),
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        en ? 'NEW' : 'جدید',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: colors.isDark
                              ? Color.lerp(
                                  game.accentColor, Colors.white, 0.30)!
                              : Color.lerp(
                                  game.accentColor, Colors.black, 0.34)!,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              key: ValueKey('fav_${game.id}'),
              tooltip: en ? 'Pin Favorite' : 'پین کردن',
              onPressed: onToggleFavorite,
              visualDensity: VisualDensity.compact,
              icon: Icon(
                isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                color: isFavorite ? colors.accentStrong : colors.textMuted,
                size: 20,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.ribbonMid, colors.accent],
                ),
                border: Border.all(
                  color: Colors.white
                      .withValues(alpha: colors.isDark ? 0.34 : 0.68),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.accent
                        .withValues(alpha: colors.isDark ? 0.32 : 0.24),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                Icons.play_arrow_rounded,
                size: 19,
                color: colors.onAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpdateAvailableBanner extends StatelessWidget {
  const _UpdateAvailableBanner({
    required this.info,
    required this.colors,
    required this.en,
    required this.onTap,
  });

  final ReleaseUpdateInfo info;
  final AppResolvedColors colors;
  final bool en;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LiquidPressScale(
      onTap: onTap,
      child: LiquidGlassCard(
        key: const ValueKey('hub_update_banner'),
        borderRadius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        borderColor: colors.accentStrong.withValues(alpha: 0.72),
        child: Row(
          children: [
            Icon(Icons.system_update_rounded,
                color: colors.accentStrong, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                en
                    ? 'Update ${info.tagName} available — tap to update'
                    : 'نسخه جدید ${info.tagName} آماده است — به‌روزرسانی کنید',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: colors.accentStrong),
          ],
        ),
      ),
    );
  }
}
