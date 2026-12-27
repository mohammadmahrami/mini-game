import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_l10n.dart';
import '../../../../core/orientation/orientation_service.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/board_theme.dart';
import '../../engine/engine.dart';
import '../widgets/about_dialog.dart';
import '../widgets/home/rules_dialog.dart';
import '../widgets/home/settings_sheet.dart';
import '../widgets/home/theme_preview_card.dart';
import '../widgets/khatam_painter.dart';
import 'game_screen.dart';

/// Clean, compact Portrait lobby for "تخت جمشید" (Persian Backgammon).
/// Transitions smoothly to Landscape ONLY when launching or resuming a match,
/// and restores Portrait safely upon returning.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.restorePortraitOnExit = true,
  });

  final bool restorePortraitOnExit;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _whiteNameController =
      TextEditingController(text: MatchController.defaultWhiteName);
  final TextEditingController _blackNameController =
      TextEditingController(text: MatchController.defaultBlackName);
  int _targetScore = 5;
  bool _tabletopMode = false;
  bool _autoMoveSingle = false;
  bool _vsAi = false;
  AiDifficulty _aiDifficulty = AiDifficulty.medium;
  SavedGameSession? _savedSession;

  @override
  void initState() {
    super.initState();
    OrientationService.setPortrait();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final results = await Future.wait<Object?>([
      PrefsService.instance.loadMatchPreferences(),
      PrefsService.instance.loadGameSession(),
    ]);
    final prefs = results[0]! as MatchPreferences;
    final session = results[1] as SavedGameSession?;
    if (!mounted) return;
    setState(() {
      _whiteNameController.text = prefs.whiteName;
      _blackNameController.text = prefs.blackName;
      _targetScore = prefs.targetScore;
      _tabletopMode = prefs.tabletopMode;
      _autoMoveSingle = prefs.autoMoveSingle;
      _vsAi = prefs.vsAi;
      _aiDifficulty = prefs.aiDifficulty;
      _savedSession = session;
    });
  }

  void _persistPrefs(BoardThemeId? themeId) {
    PrefsService.instance.saveMatchPreferences(
      whiteName: _whiteNameController.text,
      blackName: _blackNameController.text,
      targetScore: _targetScore,
      themeId: themeId,
      tabletopMode: _tabletopMode,
      vsAi: _vsAi,
      aiDifficulty: _aiDifficulty,
    );
  }

  Future<void> _launchMatch(Widget gameScreen) async {
    OrientationService.setLandscape();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => gameScreen),
    );
    OrientationService.setPortrait();
    await _loadSavedData();
  }

  Future<void> _startNewGame() async {
    final activeTheme = BoardThemeScope.of(context).id;
    final en = AppL10n.isEn(context);
    _persistPrefs(activeTheme);
    PrefsService.instance.clearSavedGameSession();
    final blackDisplayName = _vsAi
        ? (en
            ? 'AI (${_aiDifficulty.storageKey})'
            : 'هوش مصنوعی (${_aiDifficulty.titleFa})')
        : _blackNameController.text;
    final match = MatchController(
      whiteName: _whiteNameController.text,
      blackName: blackDisplayName,
      targetScore: _targetScore,
    );
    await _launchMatch(
      GameScreen(
        matchController: match,
        requireOpeningRoll: true,
        vsAi: _vsAi,
        aiDifficulty: _aiDifficulty,
        tabletopMode: _tabletopMode,
        autoMoveSingle: _autoMoveSingle,
      ),
    );
  }

  Future<void> _resumeSavedGame() async {
    final session = _savedSession;
    if (session == null) return;
    await _launchMatch(
      GameScreen(
        controller: session.game,
        matchController: session.match,
        requireOpeningRoll: true,
        vsAi: session.vsAi,
        aiDifficulty: session.aiDifficulty,
        tabletopMode: _tabletopMode,
        autoMoveSingle: _autoMoveSingle,
      ),
    );
  }

  Future<void> _clearSavedMatch() async {
    await PrefsService.instance.clearSavedGameSession();
    if (!mounted) return;
    setState(() => _savedSession = null);
  }

  void _openSettingsSheet() {
    final activeTheme = BoardThemeScope.of(context).id;
    showHomeSettingsSheet(
      context: context,
      whiteNameController: _whiteNameController,
      blackNameController: _blackNameController,
      initialTargetScore: _targetScore,
      initialTabletopMode: _tabletopMode,
      initialAutoMoveSingle: _autoMoveSingle,
      onTargetScoreChanged: (target) {
        if (!mounted) return;
        setState(() => _targetScore = target);
      },
      onTabletopModeChanged: (enabled) {
        if (!mounted) return;
        setState(() => _tabletopMode = enabled);
      },
      onAutoMoveSingleChanged: (enabled) {
        if (!mounted) return;
        setState(() => _autoMoveSingle = enabled);
      },
      onChanged: () => _persistPrefs(activeTheme),
    );
  }

  void _openRulesDialog() {
    showDialog<void>(context: context, builder: (_) => const RulesDialog());
  }

  void _openAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => const TakhtehAboutDialog(),
    );
  }

  @override
  void dispose() {
    if (widget.restorePortraitOnExit) {
      OrientationService.setPortrait();
    }
    _whiteNameController.dispose();
    _blackNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = BoardThemeScope.of(context);
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final themeScope = BoardThemeScope.maybeScope(context);
    final canPopToHub = Navigator.of(context).canPop();

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && widget.restorePortraitOnExit) {
          OrientationService.setPortrait();
        }
      },
      child: Scaffold(
        backgroundColor: c.bgBottom,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: canPopToHub
              ? IconButton(
                  key: const ValueKey('back_to_hub_button'),
                  tooltip: en ? 'Back to Hub' : 'بازگشت به Hub',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.arrow_back_rounded, color: c.accentStrong),
                )
              : null,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const KhatamStarEmblem(size: 22),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  en ? 'Takht-e Jamshid' : 'تخت جمشید',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              key: const ValueKey('rules_sheet_button'),
              tooltip: en ? 'Rules' : 'قوانین',
              onPressed: _openRulesDialog,
              icon: Icon(Icons.menu_book_rounded, color: c.accentStrong),
            ),
            IconButton(
              key: const ValueKey('settings_sheet_button'),
              tooltip: en ? 'Settings' : 'تنظیمات',
              onPressed: _openSettingsSheet,
              icon: Icon(Icons.tune_rounded, color: c.accentStrong),
            ),
            IconButton(
              key: const ValueKey('about_game_button'),
              tooltip: en ? 'About' : 'درباره بازی',
              onPressed: _openAboutDialog,
              icon: Icon(Icons.info_outline_rounded, color: c.accentStrong),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
            children: [
              // Resume card when unfinished game exists
              if (_savedSession != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.accentStrong, width: 1.4),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.play_circle_filled_rounded,
                              color: c.accentStrong),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              en
                                  ? 'Unfinished match saved'
                                  : 'بازی نیمه‌تمام ذخیره شده',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                          TextButton(
                            key: const ValueKey('clear_saved_game_button'),
                            onPressed: _clearSavedMatch,
                            child: Text(
                              en ? 'Discard' : 'حذف',
                              style: TextStyle(color: c.danger, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        key: const ValueKey('resume_game_button'),
                        onPressed: _resumeSavedGame,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(en ? 'Resume Match' : 'ادامه بازی نیمه‌تمام'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Mode & Difficulty & Target Card
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      en ? 'Game Mode' : 'حالت بازی',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            key: const ValueKey('mode_two_player'),
                            label: Center(
                              child: Text(en ? '2 Players' : 'دونفره آفلاین'),
                            ),
                            selected: !_vsAi,
                            onSelected: (_) {
                              setState(() => _vsAi = false);
                              _persistPrefs(p.id);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            key: const ValueKey('mode_vs_ai'),
                            label: Center(
                              child: Text(en ? 'vs AI' : 'هوش مصنوعی'),
                            ),
                            selected: _vsAi,
                            onSelected: (_) {
                              setState(() => _vsAi = true);
                              _persistPrefs(p.id);
                            },
                          ),
                        ),
                      ],
                    ),
                    if (_vsAi) ...[
                      const SizedBox(height: 12),
                      Text(
                        en ? 'AI Difficulty' : 'سطح هوش مصنوعی',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (final diff in AiDifficulty.values)
                            Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                child: ChoiceChip(
                                  key: ValueKey('ai_diff_${diff.storageKey}'),
                                  label: Center(
                                    child: Text(
                                      en
                                          ? _diffEn(diff)
                                          : diff.titleFa,
                                    ),
                                  ),
                                  selected: _aiDifficulty == diff,
                                  onSelected: (_) {
                                    setState(() => _aiDifficulty = diff);
                                    _persistPrefs(p.id);
                                  },
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(
                          en ? 'Match Target:' : 'هدف مسابقه:',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: c.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        for (final target in MatchController.availableTargets)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(start: 6),
                            child: ChoiceChip(
                              key: ValueKey('target_$target'),
                              label: Text('$target'),
                              selected: _targetScore == target,
                              onSelected: (_) {
                                setState(() => _targetScore = target);
                                _persistPrefs(p.id);
                              },
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      en ? 'Board Theme' : 'تم تخته',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.85,
                      children: [
                        for (final themePalette in BoardThemes.all)
                          ThemePreviewCard(
                            cardKey: ValueKey(
                              'theme_${themePalette.id.storageKey}',
                            ),
                            themePalette: themePalette,
                            isSelected: themePalette.id == p.id,
                            onTap: () {
                              themeScope?.onSelectTheme(themePalette.id);
                              _persistPrefs(themePalette.id);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        key: const ValueKey('start_game_button'),
                        onPressed: _startNewGame,
                        icon: const Icon(Icons.casino_rounded),
                        label: Text(
                          en ? 'Start New Game' : 'شروع بازی جدید',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                en
                    ? 'Publisher & Creator: ${AppConfig.creatorNameEn}'
                    : 'ناشر و تولیدکننده: ${AppConfig.creatorNameFa}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: c.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _diffEn(AiDifficulty diff) {
  switch (diff) {
    case AiDifficulty.easy:
      return 'Easy';
    case AiDifficulty.medium:
      return 'Medium';
    case AiDifficulty.hard:
      return 'Hard';
  }
}
