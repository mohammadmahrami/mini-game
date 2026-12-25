import 'package:material_ui/material_ui.dart';

import '../../../../core/orientation/orientation_service.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../core/theme/board_theme.dart';
import '../../../../core/utils/persian_text.dart';
import '../../engine/engine.dart';
import '../widgets/about_dialog.dart';
import '../widgets/checker_widget.dart';
import '../widgets/home/rules_dialog.dart';
import '../widgets/home/settings_sheet.dart';
import '../widgets/home/theme_preview_card.dart';
import '../widgets/khatam_painter.dart';
import 'game_screen.dart';

/// Landscape Persian lobby for "تخت جمشید" (Backgammon) inside Mini Game.
/// Switches device orientation to landscape on entry and restores portrait
/// when returning to the Mini Game Hub.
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
    OrientationService.setLandscape();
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

  Future<void> _startNewGame() async {
    final activeTheme = BoardThemeScope.of(context).id;
    _persistPrefs(activeTheme);
    PrefsService.instance.clearSavedGameSession();
    final blackDisplayName = _vsAi
        ? 'هوش مصنوعی (${_aiDifficulty.titleFa})'
        : _blackNameController.text;
    final match = MatchController(
      whiteName: _whiteNameController.text,
      blackName: blackDisplayName,
      targetScore: _targetScore,
    );
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          matchController: match,
          requireOpeningRoll: true,
          vsAi: _vsAi,
          aiDifficulty: _aiDifficulty,
          tabletopMode: _tabletopMode,
          autoMoveSingle: _autoMoveSingle,
        ),
      ),
    );
    await _loadSavedData();
  }

  Future<void> _resumeSavedGame() async {
    final session = _savedSession;
    if (session == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          controller: session.game,
          matchController: session.match,
          requireOpeningRoll: true,
          vsAi: session.vsAi,
          aiDifficulty: session.aiDifficulty,
          tabletopMode: _tabletopMode,
          autoMoveSingle: _autoMoveSingle,
        ),
      ),
    );
    await _loadSavedData();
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
    showDialog<void>(
      context: context,
      builder: (_) => const RulesDialog(),
    );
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
    final themeScope = BoardThemeScope.maybeScope(context);
    final saved = _savedSession;
    final canReturnToHub = Navigator.of(context).canPop();

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && widget.restorePortraitOnExit) {
          OrientationService.setPortrait();
        }
      },
      child: Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.05,
            colors: [p.backgroundWarm, p.backgroundDeep],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 670),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [p.woodFrameMid, p.woodFrameDark, p.woodDarkest],
                  ),
                  border: Border.all(color: p.goldDark, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.75),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: CustomPaint(
                  foregroundPainter: KhatamFramePainter(
                    palette: p,
                    borderRadius: 20,
                    stripInset: 3.2,
                    stripWidth: 5.5,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 13, 22, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header + Back-to-Hub + Mode Selector
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (canReturnToHub) ...[
                                    Tooltip(
                                      message: 'بازگشت به Mini Game',
                                      child: InkWell(
                                        key:
                                            const ValueKey('back_to_hub_button'),
                                        onTap: () =>
                                            Navigator.of(context).pop(),
                                        borderRadius: BorderRadius.circular(9),
                                        child: Container(
                                          width: 30,
                                          height: 30,
                                          decoration: BoxDecoration(
                                            color: p.woodDarkest.withValues(
                                              alpha: 0.75,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(9),
                                            border: Border.all(
                                              color: p.goldAccent.withValues(
                                                alpha: 0.55,
                                              ),
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 16,
                                            color: p.goldBright,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  const CheckerWidget(
                                    player: Player.white,
                                    size: 21,
                                  ),
                                  const SizedBox(width: 6),
                                  const KhatamStarEmblem(size: 28),
                                  const SizedBox(width: 7),
                                  Text(
                                    'تخت جمشید',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: p.goldBright,
                                      shadows: const [
                                        Shadow(
                                          color: Colors.black87,
                                          blurRadius: 5,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const CheckerWidget(
                                    player: Player.black,
                                    size: 21,
                                  ),
                                ],
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: _GameModeBar(
                                palette: p,
                                vsAi: _vsAi,
                                difficulty: _aiDifficulty,
                                onSelectMode: (vsAi) {
                                  setState(() => _vsAi = vsAi);
                                  _persistPrefs(p.id);
                                },
                                  onSelectDifficulty: (diff) {
                                    setState(() => _aiDifficulty = diff);
                                    _persistPrefs(p.id);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Primary CTA row + Quick target score selector
                        Row(
                          children: [
                            if (saved != null) ...[
                              Expanded(
                                flex: 5,
                                child: SizedBox(
                                  height: 40,
                                  child: ElevatedButton.icon(
                                    key: const ValueKey('resume_game_button'),
                                    onPressed: _resumeSavedGame,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: p.emeraldHighlight,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.restore_rounded,
                                      size: 19,
                                    ),
                                    label: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        'ادامه بازی (${formatDigits(saved.match.whiteScore)}-${formatDigits(saved.match.blackScore)})',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              flex: 5,
                              child: SizedBox(
                                height: 40,
                                child: ElevatedButton.icon(
                                  key: const ValueKey('start_game_button'),
                                  onPressed: _startNewGame,
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.play_arrow_rounded,
                                    size: 23,
                                  ),
                                  label: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      saved != null ? 'بازی جدید' : 'شروع بازی',
                                      style: const TextStyle(fontSize: 14.5),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: p.woodDarkest.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: p.goldDark.withValues(alpha: 0.55),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'هدف:',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: p.textMuted,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  for (final target
                                      in MatchController.availableTargets) ...[
                                    TargetScoreChip(
                                      chipKey: ValueKey('target_$target'),
                                      target: target,
                                      isSelected: _targetScore == target,
                                      palette: p,
                                      onTap: () {
                                        setState(() => _targetScore = target);
                                        _persistPrefs(p.id);
                                      },
                                    ),
                                    if (target !=
                                        MatchController.availableTargets.last)
                                      const SizedBox(width: 4),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Quick Theme Selector (4 miniature visual previews)
                        Row(
                          children: [
                            for (int i = 0; i < BoardThemes.all.length; i++) ...[
                              Expanded(
                                child: ThemePreviewCard(
                                  cardKey: ValueKey(
                                    'theme_${BoardThemes.all[i].id.storageKey}',
                                  ),
                                  themePalette: BoardThemes.all[i],
                                  isSelected: p.id == BoardThemes.all[i].id,
                                  onTap: () {
                                    themeScope
                                        ?.onSelectTheme(BoardThemes.all[i].id);
                                  },
                                ),
                              ),
                              if (i < BoardThemes.all.length - 1)
                                const SizedBox(width: 7),
                            ],
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Minimal Footer: Settings / Rules / About + Publisher credit
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  _HomeFooterButton(
                                    buttonKey: const ValueKey(
                                      'settings_sheet_button',
                                    ),
                                    icon: Icons.tune_rounded,
                                    label: 'تنظیمات',
                                    palette: p,
                                    onTap: _openSettingsSheet,
                                  ),
                                  _HomeFooterButton(
                                    buttonKey: const ValueKey(
                                      'rules_sheet_button',
                                    ),
                                    icon: Icons.menu_book_rounded,
                                    label: 'قوانین',
                                    palette: p,
                                    onTap: _openRulesDialog,
                                  ),
                                  _HomeFooterButton(
                                    buttonKey: const ValueKey(
                                      'about_game_button',
                                    ),
                                    icon: Icons.info_outline_rounded,
                                    label: 'درباره بازی',
                                    palette: p,
                                    onTap: _openAboutDialog,
                                  ),
                                ],
                              ),
                              Text(
                                'ناشر و تولیدکننده: محمد محرمی',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: p.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _GameModeBar extends StatelessWidget {
  const _GameModeBar({
    required this.palette,
    required this.vsAi,
    required this.difficulty,
    required this.onSelectMode,
    required this.onSelectDifficulty,
  });

  final BoardPalette palette;
  final bool vsAi;
  final AiDifficulty difficulty;
  final ValueChanged<bool> onSelectMode;
  final ValueChanged<AiDifficulty> onSelectDifficulty;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      decoration: BoxDecoration(
        color: palette.woodDarkest.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: palette.goldDark.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ModeChip(
            chipKey: const ValueKey('mode_two_player'),
            icon: Icons.people_rounded,
            label: 'دونفره',
            isSelected: !vsAi,
            palette: palette,
            onTap: () => onSelectMode(false),
          ),
          const SizedBox(width: 4),
          _ModeChip(
            chipKey: const ValueKey('mode_vs_ai'),
            icon: Icons.smart_toy_rounded,
            label: 'هوش مصنوعی',
            isSelected: vsAi,
            palette: palette,
            onTap: () => onSelectMode(true),
          ),
          if (vsAi) ...[
            const SizedBox(width: 5),
            Container(
              width: 1,
              height: 18,
              color: palette.goldDark.withValues(alpha: 0.5),
            ),
            const SizedBox(width: 5),
            for (final diff in AiDifficulty.values) ...[
              _ModeChip(
                chipKey: ValueKey('ai_${diff.storageKey}'),
                label: diff.titleFa,
                isSelected: difficulty == diff,
                palette: palette,
                onTap: () => onSelectDifficulty(diff),
              ),
              if (diff != AiDifficulty.values.last) const SizedBox(width: 3),
            ],
          ],
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.chipKey,
    this.icon,
    required this.label,
    required this.isSelected,
    required this.palette,
    required this.onTap,
  });

  final Key chipKey;
  final IconData? icon;
  final String label;
  final bool isSelected;
  final BoardPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: chipKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 110),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? palette.goldAccent
              : palette.woodFrameDark.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? palette.goldBright
                : palette.goldDark.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13,
                color: isSelected ? palette.woodDarkest : palette.goldBright,
              ),
              const SizedBox(width: 3),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isSelected ? palette.woodDarkest : palette.textCream,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeFooterButton extends StatelessWidget {
  const _HomeFooterButton({
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.palette,
    required this.onTap,
  });

  final Key buttonKey;
  final IconData icon;
  final String label;
  final BoardPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      key: buttonKey,
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.goldBright,
        side: BorderSide(
          color: palette.goldAccent.withValues(alpha: 0.55),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        minimumSize: const Size(0, 30),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
        ),
      ),
      icon: Icon(icon, size: 14),
      label: Text(label, style: const TextStyle(fontSize: 11)),
    );
  }
}
