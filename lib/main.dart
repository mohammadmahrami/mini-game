import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/app_config.dart';
import 'core/haptics/haptics_service.dart';
import 'core/l10n/app_l10n.dart';
import 'core/orientation/orientation_service.dart';
import 'core/sound/sound_service.dart';
import 'core/stats/stats_service.dart';
import 'core/storage/prefs_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/board_theme.dart';
import 'hub/hub_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await OrientationService.setPortrait();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const MiniGameApp(showIntro: true));
}

/// Root widget for the Mini Game suite.
/// Starts in Portrait mode on [HubScreen] and manages:
/// - Global app appearance ([ThemeMode]: system / dark / light) and [AppAccentId]
/// - Shared game preferences ([BoardThemeId], [DiceColorId], mute state)
class MiniGameApp extends StatefulWidget {
  const MiniGameApp({
    super.key,
    this.initialTheme = BoardThemeId.classicWood,
    this.initialThemeMode = ThemeMode.system,
    this.initialAccent = AppAccentId.liquidBlue,
    this.initialAmoledDark = false,
    this.initialLocale = AppLocale.fa,
    this.showIntro = false,
    this.home,
  });

  final BoardThemeId initialTheme;
  final ThemeMode initialThemeMode;
  final AppAccentId initialAccent;
  final bool initialAmoledDark;
  final AppLocale initialLocale;
  final bool showIntro;

  /// Optional override used by targeted game widget tests.
  final Widget? home;

  @override
  State<MiniGameApp> createState() => _MiniGameAppState();
}

/// Backward-compatible alias kept for existing tests/references.
typedef PersianBackgammonApp = MiniGameApp;

class _MiniGameAppState extends State<MiniGameApp> {
  late BoardThemeId _themeId;
  late ThemeMode _appThemeMode;
  late AppAccentId _appAccentId;
  late bool _amoledDark;
  late AppLocale _appLocale;
  DiceColorId _diceColorId = DiceColorId.classic;

  @override
  void initState() {
    super.initState();
    _themeId = widget.initialTheme;
    _appThemeMode = widget.initialThemeMode;
    _appAccentId = widget.initialAccent;
    _amoledDark = widget.initialAmoledDark;
    _appLocale = widget.initialLocale;
    _loadSavedStartupPrefs();
  }

  Future<void> _loadSavedStartupPrefs() async {
    final prefs = await PrefsService.instance.loadMatchPreferences();
    SoundService.instance.setMuted(prefs.isMuted, persist: false);
    HapticsService.instance.setEnabled(prefs.hapticsEnabled, persist: false);
    StatsService.instance.load();
    if (!mounted) return;
    if (prefs.themeId != _themeId ||
        prefs.diceColorId != _diceColorId ||
        prefs.appThemeMode != _appThemeMode ||
        prefs.appAccentId != _appAccentId ||
        prefs.amoledDark != _amoledDark ||
        prefs.appLocale != _appLocale) {
      setState(() {
        _themeId = prefs.themeId;
        _diceColorId = prefs.diceColorId;
        _appThemeMode = prefs.appThemeMode;
        _appAccentId = prefs.appAccentId;
        _amoledDark = prefs.amoledDark;
        _appLocale = prefs.appLocale;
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

  void _handleSelectAppThemeMode(ThemeMode next) {
    if (_appThemeMode == next) return;
    setState(() => _appThemeMode = next);
    PrefsService.instance.saveAppThemeMode(next);
  }

  void _handleSelectAppAccent(AppAccentId next) {
    if (_appAccentId == next) return;
    setState(() => _appAccentId = next);
    PrefsService.instance.saveAppAccentId(next);
  }

  void _handleToggleAmoledDark(bool next) {
    if (_amoledDark == next) return;
    setState(() => _amoledDark = next);
    PrefsService.instance.saveAmoledDark(next);
  }

  void _handleSelectLocale(AppLocale next) {
    if (_appLocale == next) return;
    setState(() => _appLocale = next);
    PrefsService.instance.saveAppLocale(next);
  }

  @override
  Widget build(BuildContext context) {
    final boardPalette = BoardThemes.of(_themeId);
    return AppLocaleScope(
      locale: _appLocale,
      onSelectLocale: _handleSelectLocale,
      child: AppThemeScope(
        themeMode: _appThemeMode,
        accentId: _appAccentId,
        amoledDark: _amoledDark,
        onSelectThemeMode: _handleSelectAppThemeMode,
        onSelectAccent: _handleSelectAppAccent,
        onToggleAmoledDark: _handleToggleAmoledDark,
        child: BoardThemeScope(
          palette: boardPalette,
          onSelectTheme: _handleSelectTheme,
          diceColorId: _diceColorId,
          onSelectDiceColor: _handleSelectDiceColor,
          child: MaterialApp(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            locale: _appLocale.flutterLocale,
            supportedLocales: const [
              Locale('fa', 'IR'),
              Locale('en', 'US'),
            ],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            themeMode: _appThemeMode,
            theme: buildAppTheme(Brightness.light, _appAccentId),
            darkTheme: buildAppTheme(
              Brightness.dark,
              _appAccentId,
              amoledDark: _amoledDark,
            ),
            home: widget.home ?? HubScreen(showIntro: widget.showIntro),
          ),
        ),
      ),
    );
  }
}
