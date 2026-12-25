import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'ui/board_theme.dart';
import 'ui/screens/home_screen.dart';
import 'ui/sound/sound_service.dart';
import 'ui/storage/prefs_service.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const PersianBackgammonApp());
}

class PersianBackgammonApp extends StatefulWidget {
  const PersianBackgammonApp({
    super.key,
    this.initialTheme = BoardThemeId.classicWood,
  });

  final BoardThemeId initialTheme;

  @override
  State<PersianBackgammonApp> createState() => _PersianBackgammonAppState();
}

class _PersianBackgammonAppState extends State<PersianBackgammonApp> {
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
        title: 'تخت جمشید',
        debugShowCheckedModeBanner: false,
        locale: const Locale('fa', 'IR'),
        supportedLocales: const [Locale('fa', 'IR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: buildTakhtehTheme(palette),
        home: const HomeScreen(),
      ),
    );
  }
}
