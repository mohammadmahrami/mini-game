import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/app_config.dart';
import 'core/orientation/orientation_service.dart';
import 'core/sound/sound_service.dart';
import 'core/storage/prefs_service.dart';
import 'core/theme/board_theme.dart';
import 'core/theme/theme.dart';
import 'hub/hub_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await OrientationService.setPortrait();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const MiniGameApp());
}

/// Root widget for the Mini Game suite.
/// Starts in Portrait mode on [HubScreen] and manages shared theme, dice color,
/// and mute preferences across all registered mini-games.
class MiniGameApp extends StatefulWidget {
  const MiniGameApp({
    super.key,
    this.initialTheme = BoardThemeId.classicWood,
    this.home,
  });

  final BoardThemeId initialTheme;

  /// Optional override used by targeted game widget tests.
  final Widget? home;

  @override
  State<MiniGameApp> createState() => _MiniGameAppState();
}

/// Backward-compatible alias kept for existing tests/references.
typedef PersianBackgammonApp = MiniGameApp;

class _MiniGameAppState extends State<MiniGameApp> {
  late BoardThemeId _themeId;
  DiceColorId _diceColorId = DiceColorId.classic;

  @override
  void initState() {
    super.initState();
    _themeId = widget.initialTheme;
    _loadSavedStartupPrefs();
  }

  Future<void> _loadSavedStartupPrefs() async {
    final prefs = await PrefsService.instance.loadMatchPreferences();
    SoundService.instance.setMuted(prefs.isMuted, persist: false);
    if (!mounted) return;
    if (prefs.themeId != _themeId || prefs.diceColorId != _diceColorId) {
      setState(() {
        _themeId = prefs.themeId;
        _diceColorId = prefs.diceColorId;
      });
    }
  }

  void _handleSelectTheme(BoardThemeId next) {
    if (_themeId == next) return;
    setState(() => _themeId = next);
    PrefsService.instance.saveTheme(next);
  }

  void _handleSelectDiceColor(DiceColorId next) {
    if (_diceColorId == next) return;
    setState(() => _diceColorId = next);
    PrefsService.instance.saveDiceColor(next);
  }

  @override
  Widget build(BuildContext context) {
    final palette = BoardThemes.of(_themeId);
    return BoardThemeScope(
      palette: palette,
      onSelectTheme: _handleSelectTheme,
      diceColorId: _diceColorId,
      onSelectDiceColor: _handleSelectDiceColor,
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        locale: const Locale('fa', 'IR'),
        supportedLocales: const [Locale('fa', 'IR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: buildTakhtehTheme(palette),
        home: widget.home ?? const HubScreen(),
      ),
    );
  }
}
