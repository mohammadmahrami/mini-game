import 'package:material_ui/material_ui.dart';

import '../core/announcements/announcements_service.dart';
import '../core/announcements/announcements_sheet.dart';
import '../core/config/app_config.dart';
import '../core/l10n/app_l10n.dart';
import '../core/orientation/orientation_service.dart';
import '../core/sound/sound_service.dart';
import '../core/theme/app_theme.dart';
import '../core/update/update_service.dart';
import '../core/widgets/update_dialog.dart';
import '../games/takht_e_jamshid/ui/widgets/khatam_painter.dart';
import 'app_intro_overlay.dart';
import 'game_registry.dart';
import 'hub_settings_sheet.dart';
import 'stats_sheet.dart';

/// Modern, minimal Portrait Hub screen for "Mini Game".
/// Adapts live to Dark / Light / System / AMOLED mode, FA/EN, and 5 accents.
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

  @override
  void initState() {
    super.initState();
    _showingIntro = widget.showIntro;
    OrientationService.setPortrait();
    _checkForAppUpdateInBackground();
    _loadAnnouncements();
    if (!_showingIntro && widget.showIntro) {
      _maybeShowWhatsNew();
    }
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
      MaterialPageRoute<void>(builder: game.builder!),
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
    final available = GameRegistry.availableGames;
    final upcoming = GameRegistry.upcomingGames;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.35),
                radius: 1.25,
                colors: [c.bgTop, c.bgBottom],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Minimal Brand Header + Quick Controls
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [c.accentStrong, c.accent],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: c.accent.withValues(
                                      alpha: c.isDark ? 0.35 : 0.22,
                                    ),
                                    blurRadius: 12,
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppConfig.appName,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.3,
                                      color: c.accentStrong,
                                    ),
                                  ),
                                  Text(
                                    en
                                        ? 'Offline, fast & ad-free games'
                                        : 'مجموعه بازی‌های آفلاین و بدون تبلیغ',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: c.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _BellIconButton(
                              unreadCount: _unreadAnnouncements,
                              tooltip: en ? 'Announcements' : 'اعلان‌ها',
                              colors: c,
                              onTap: _openAnnouncements,
                            ),
                            const SizedBox(width: 5),
                            _HubIconButton(
                              buttonKey: const ValueKey('hub_stats_button'),
                              tooltip: en ? 'Offline Stats' : 'آمار بازی‌ها',
                              icon: Icons.bar_chart_rounded,
                              color: c.accentStrong,
                              colors: c,
                              onTap: () => showLocalStatsSheet(context),
                            ),
                            const SizedBox(width: 5),
                            _HubIconButton(
                              buttonKey: const ValueKey('hub_mute_button'),
                              tooltip: _sound.isMuted
                                  ? (en ? 'Unmute' : 'روشن کردن صدا')
                                  : (en ? 'Mute' : 'بی‌صدا کردن'),
                              icon: _sound.isMuted
                                  ? Icons.volume_off_rounded
                                  : Icons.volume_up_rounded,
                              color: _sound.isMuted
                                  ? c.textMuted.withValues(alpha: 0.65)
                                  : c.accentStrong,
                              colors: c,
                              onTap: () => setState(() => _sound.toggleMute()),
                            ),
                            const SizedBox(width: 5),
                            _HubIconButton(
                              buttonKey: const ValueKey('hub_settings_button'),
                              tooltip: en ? 'Settings' : 'تنظیمات عمومی',
                              icon: Icons.tune_rounded,
                              color: c.accentStrong,
                              colors: c,
                              onTap: _openSettings,
                            ),
                          ],
                        ),

                    const SizedBox(height: 16),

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
                      const SizedBox(height: 12),
                    ],

                    // Scrollable Games Section
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              en ? 'Available Games' : 'بازی‌های آماده',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: c.textMuted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            for (int idx = 0; idx < available.length; idx++) ...[
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0.0, end: 1.0),
                                duration:
                                    Duration(milliseconds: 220 + idx * 55),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, child) => Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, (1 - value) * 14),
                                    child: child,
                                  ),
                                ),
                                child: _FeaturedGameCard(
                                  game: available[idx],
                                  colors: c,
                                  onTap: () => _launchGame(available[idx]),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (upcoming.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'بازی‌های آینده',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: c.textMuted,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  for (int i = 0; i < upcoming.length; i++) ...[
                                    Expanded(
                                      child: _UpcomingGameCard(
                                        game: upcoming[i],
                                        colors: c,
                                      ),
                                    ),
                                    if (i < upcoming.length - 1)
                                      const SizedBox(width: 10),
                                  ],
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Clean Footer
                    Text(
                      en
                          ? '${AppConfig.appName} • v${AppConfig.appVersion} • Creator: ${AppConfig.creatorNameEn}'
                          : '${AppConfig.appName} • نسخه ${AppConfig.appVersion} • ناشر و تولیدکننده: ${AppConfig.creatorNameFa}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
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

class _BellIconButton extends StatelessWidget {
  const _BellIconButton({
    required this.unreadCount,
    required this.tooltip,
    required this.colors,
    required this.onTap,
  });

  final int unreadCount;
  final String tooltip;
  final AppResolvedColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _HubIconButton(
          buttonKey: const ValueKey('hub_announcements_button'),
          tooltip: tooltip,
          icon: Icons.notifications_none_rounded,
          color: colors.accentStrong,
          colors: colors,
          onTap: onTap,
        ),
        if (unreadCount > 0)
          Positioned(
            top: -2,
            right: -2,
            child: Container(
              key: const ValueKey('hub_unread_dot'),
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.danger,
                border: Border.all(color: colors.bgTop, width: 1.5),
              ),
            ),
          ),
      ],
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
    return InkWell(
      key: const ValueKey('hub_update_banner'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: colors.accent.withValues(alpha: colors.isDark ? 0.22 : 0.14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.accentStrong, width: 1.3),
        ),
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

class _HubIconButton extends StatelessWidget {
  const _HubIconButton({
    required this.buttonKey,
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.colors,
    required this.onTap,
  });

  final Key buttonKey;
  final String tooltip;
  final IconData icon;
  final Color color;
  final AppResolvedColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        key: buttonKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: colors.isDark ? 0.9 : 1.0),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: colors.border),
            boxShadow: colors.isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Icon(icon, size: 20, color: color),
        ),
      ),
    );
  }
}

class _FeaturedGameCard extends StatelessWidget {
  const _FeaturedGameCard({
    required this.game,
    required this.colors,
    required this.onTap,
  });

  final GameEntry game;
  final AppResolvedColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: ValueKey('game_card_${game.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors.isDark
                ? [colors.surfaceElevated, colors.surface]
                : [colors.surface, colors.surfaceElevated],
          ),
          border: Border.all(color: colors.borderStrong, width: 1.4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: colors.isDark ? 0.45 : 0.09),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: game.id == 'takht_e_jamshid'
                          ? (colors.isDark
                              ? const Color(0xFF241108)
                              : colors.accent.withValues(alpha: 0.12))
                          : game.accentColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: game.id == 'takht_e_jamshid'
                            ? colors.accent.withValues(alpha: 0.55)
                            : game.accentColor.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Center(
                      child: game.id == 'takht_e_jamshid'
                          ? const KhatamStarEmblem(size: 28)
                          : Icon(
                              game.icon,
                              size: 26,
                              color: game.accentColor,
                            ),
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
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: colors.accentStrong,
                            ),
                          ),
                        ),
                        if (game.badgeLabel != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.successBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: colors.success.withValues(alpha: 0.6),
                              ),
                            ),
                            child: Text(
                              AppL10n.t(context, 'آماده بازی', 'Playable'),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: colors.success,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ElevatedButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.play_arrow_rounded, size: 22),
                  label: Text(AppL10n.t(context, 'ورود به بازی', 'Play Now')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingGameCard extends StatelessWidget {
  const _UpcomingGameCard({
    required this.game,
    required this.colors,
  });

  final GameEntry game;
  final AppResolvedColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('game_card_${game.id}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: colors.isDark ? 0.72 : 0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
        boxShadow: colors.isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: game.accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: game.accentColor.withValues(alpha: 0.4),
                  ),
                ),
                child: Icon(
                  game.icon,
                  size: 20,
                  color: game.accentColor,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: colors.border),
                ),
                child: Text(
                  game.badgeLabel ?? 'به‌زودی',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: colors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            game.titleFa,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            game.subtitleFa,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              height: 1.35,
              color: colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
