import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/orientation/orientation_service.dart';
import '../core/sound/sound_service.dart';
import '../core/theme/board_theme.dart';
import '../core/update/update_service.dart';
import '../core/widgets/update_dialog.dart';
import '../games/takht_e_jamshid/ui/widgets/khatam_painter.dart';
import 'game_registry.dart';
import 'hub_settings_sheet.dart';

/// Modern, minimal Portrait Hub screen for "Mini Game".
/// Hosts active games (currently "تخت جمشید") plus subtle upcoming cards,
/// quick general settings, and non-blocking Android GitHub Releases updates.
class HubScreen extends StatefulWidget {
  const HubScreen({super.key});

  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen> {
  final SoundService _sound = SoundService.instance;

  @override
  void initState() {
    super.initState();
    OrientationService.setPortrait();
    _checkForAppUpdateInBackground();
  }

  Future<void> _checkForAppUpdateInBackground() async {
    if (!UpdateService.instance.isSupported) return;
    final res = await UpdateService.instance.checkForUpdate(manual: false);
    if (!mounted) return;
    if (res.status == UpdateCheckStatus.updateAvailable && res.update != null) {
      showDialog<void>(
        context: context,
        builder: (_) => UpdateAvailableDialog(info: res.update!),
      );
    }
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
    final p = BoardThemeScope.of(context);
    final available = GameRegistry.availableGames;
    final upcoming = GameRegistry.upcomingGames;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.35),
            radius: 1.2,
            colors: [p.backgroundWarm, p.backgroundDeep],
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
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [p.goldBright, p.goldAccent],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: p.goldAccent.withValues(alpha: 0.35),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.extension_rounded,
                            color: p.woodDarkest,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppConfig.appName,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.3,
                                  color: p.goldBright,
                                ),
                              ),
                              Text(
                                'مجموعه بازی‌های آفلاین و بدون تبلیغ',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: p.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _HubIconButton(
                          buttonKey: const ValueKey('hub_mute_button'),
                          tooltip: _sound.isMuted
                              ? 'روشن کردن صدا'
                              : 'بی‌صدا کردن',
                          icon: _sound.isMuted
                              ? Icons.volume_off_rounded
                              : Icons.volume_up_rounded,
                          color: _sound.isMuted
                              ? p.textMuted.withValues(alpha: 0.65)
                              : p.goldBright,
                          palette: p,
                          onTap: () => setState(() => _sound.toggleMute()),
                        ),
                        const SizedBox(width: 8),
                        _HubIconButton(
                          buttonKey: const ValueKey('hub_settings_button'),
                          tooltip: 'تنظیمات عمومی',
                          icon: Icons.tune_rounded,
                          color: p.goldBright,
                          palette: p,
                          onTap: _openSettings,
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // Scrollable Games Section
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'بازی‌های آماده',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: p.textMuted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            for (final game in available) ...[
                              _FeaturedGameCard(
                                game: game,
                                palette: p,
                                onTap: () => _launchGame(game),
                              ),
                              const SizedBox(height: 14),
                            ],
                            if (upcoming.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'بازی‌های آینده',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: p.textMuted,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  for (int i = 0; i < upcoming.length; i++) ...[
                                    Expanded(
                                      child: _UpcomingGameCard(
                                        game: upcoming[i],
                                        palette: p,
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
                      '${AppConfig.appName} • نسخه ${AppConfig.appVersionFa} • ناشر و تولیدکننده: ${AppConfig.creatorNameFa}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: p.textMuted.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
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
    required this.palette,
    required this.onTap,
  });

  final Key buttonKey;
  final String tooltip;
  final IconData icon;
  final Color color;
  final BoardPalette palette;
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
            color: palette.woodFrameDark.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: palette.goldAccent.withValues(alpha: 0.5),
            ),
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
    required this.palette,
    required this.onTap,
  });

  final GameEntry game;
  final BoardPalette palette;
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
            colors: [
              palette.woodFrameHighlight,
              palette.woodFrameDark,
              palette.woodDarkest,
            ],
          ),
          border: Border.all(color: palette.goldBright, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: CustomPaint(
          foregroundPainter: KhatamFramePainter(
            palette: palette,
            borderRadius: 20,
            stripInset: 3.0,
            stripWidth: 5.0,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: palette.woodDarkest.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: palette.goldAccent.withValues(alpha: 0.75),
                        ),
                      ),
                      child: const Center(child: KhatamStarEmblem(size: 32)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  game.titleFa,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: palette.goldBright,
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
                                    color: palette.emeraldHighlight
                                        .withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: palette.emeraldBright
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                  child: Text(
                                    game.badgeLabel!,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: palette.emeraldBright,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            game.subtitleFa,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: palette.textCream.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: onTap,
                    icon: const Icon(Icons.play_arrow_rounded, size: 22),
                    label: const Text('ورود به بازی'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UpcomingGameCard extends StatelessWidget {
  const _UpcomingGameCard({
    required this.game,
    required this.palette,
  });

  final GameEntry game;
  final BoardPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('game_card_${game.id}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.woodDarkest.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: palette.goldDark.withValues(alpha: 0.35),
        ),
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
                  color: game.accentColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: game.accentColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Icon(
                  game.icon,
                  size: 20,
                  color: game.accentColor.withValues(alpha: 0.85),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: palette.woodFrameDark.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: palette.goldDark.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  game.badgeLabel ?? 'به‌زودی',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: palette.textMuted,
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
              color: palette.textCream.withValues(alpha: 0.82),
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
              color: palette.textMuted.withValues(alpha: 0.78),
            ),
          ),
        ],
      ),
    );
  }
}
