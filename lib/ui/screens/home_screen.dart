import 'package:material_ui/material_ui.dart';

import '../../engine/engine.dart';
import '../board_theme.dart';
import '../persian_text.dart';
import '../storage/prefs_service.dart';
import '../widgets/about_dialog.dart';
import '../widgets/checker_widget.dart';
import '../widgets/khatam_painter.dart';
import 'game_screen.dart';

/// Handcrafted Persian home screen for "تخت جمشید" featuring:
/// - Editable persisted player names
/// - Selectable match target (3, 5, 7)
/// - 4 authentic Persian board themes with miniature visual previews
/// - Publisher/creator credit ("محمد محرمی") and About dialog
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _whiteNameController =
      TextEditingController(text: MatchController.defaultWhiteName);
  final TextEditingController _blackNameController =
      TextEditingController(text: MatchController.defaultBlackName);
  int _targetScore = 5;

  @override
  void initState() {
    super.initState();
    _loadSavedPrefs();
  }

  Future<void> _loadSavedPrefs() async {
    final prefs = await PrefsService.instance.loadMatchPreferences();
    if (!mounted) return;
    setState(() {
      _whiteNameController.text = prefs.whiteName;
      _blackNameController.text = prefs.blackName;
      _targetScore = prefs.targetScore;
    });
  }

  void _persistPrefs(BoardThemeId? themeId) {
    PrefsService.instance.saveMatchPreferences(
      whiteName: _whiteNameController.text,
      blackName: _blackNameController.text,
      targetScore: _targetScore,
      themeId: themeId,
    );
  }

  void _startGame() {
    final activeTheme = BoardThemeScope.of(context).id;
    _persistPrefs(activeTheme);
    final match = MatchController(
      whiteName: _whiteNameController.text,
      blackName: _blackNameController.text,
      targetScore: _targetScore,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(matchController: match),
      ),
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
    _whiteNameController.dispose();
    _blackNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = BoardThemeScope.of(context);
    final themeScope = BoardThemeScope.maybeScope(context);

    return Scaffold(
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 680),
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
                    padding: const EdgeInsets.fromLTRB(22, 14, 22, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header row: Title + Emblem + About button
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const CheckerWidget(
                                  player: Player.white,
                                  size: 23,
                                ),
                                const SizedBox(width: 8),
                                const KhatamStarEmblem(size: 32),
                                const SizedBox(width: 8),
                                Text(
                                  'تخت جمشید',
                                  style: TextStyle(
                                    fontSize: 24,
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
                                const SizedBox(width: 8),
                                const CheckerWidget(
                                  player: Player.black,
                                  size: 23,
                                ),
                              ],
                            ),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: OutlinedButton.icon(
                                key: const ValueKey('about_game_button'),
                                onPressed: _openAboutDialog,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: p.goldBright,
                                  side: BorderSide(
                                    color: p.goldAccent.withValues(alpha: 0.6),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  minimumSize: const Size(0, 28),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.info_outline_rounded,
                                  size: 14,
                                ),
                                label: const Text(
                                  'درباره بازی',
                                  style: TextStyle(fontSize: 11),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Player names + Target score row
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: _PlayerNameField(
                                fieldKey: const ValueKey('white_name_field'),
                                controller: _whiteNameController,
                                player: Player.white,
                                label: 'نام بازیکن سفید',
                                palette: p,
                                onChanged: (_) => _persistPrefs(p.id),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 3,
                              child: _PlayerNameField(
                                fieldKey: const ValueKey('black_name_field'),
                                controller: _blackNameController,
                                player: Player.black,
                                label: 'نام بازیکن مشکی',
                                palette: p,
                                onChanged: (_) => _persistPrefs(p.id),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // Match target selector
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 4,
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
                                    _TargetChip(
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
                        // 4 Board Themes with miniature visual previews
                        Row(
                          children: [
                            for (int i = 0; i < BoardThemes.all.length; i++) ...[
                              Expanded(
                                child: _ThemePreviewCard(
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
                        const SizedBox(height: 11),
                        // Start button + Publisher credit row
                        Row(
                          children: [
                            Expanded(
                              flex: 5,
                              child: SizedBox(
                                height: 40,
                                child: ElevatedButton.icon(
                                  key: const ValueKey('start_game_button'),
                                  onPressed: _startGame,
                                  icon: const Icon(
                                    Icons.play_arrow_rounded,
                                    size: 24,
                                  ),
                                  label: const Text(
                                    'شروع بازی',
                                    style: TextStyle(fontSize: 15.5),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              'ناشر و تولیدکننده: محمد محرمی',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: p.textMuted,
                              ),
                            ),
                          ],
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
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  const _ThemePreviewCard({
    required this.cardKey,
    required this.themePalette,
    required this.isSelected,
    required this.onTap,
  });

  final Key cardKey;
  final BoardPalette themePalette;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = BoardThemeScope.of(context);
    return InkWell(
      key: cardKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: active.woodDarkest.withValues(alpha: isSelected ? 0.92 : 0.65),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: isSelected
                ? active.goldBright
                : active.goldDark.withValues(alpha: 0.45),
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Miniature board swatch
            Container(
              height: 40,
              width: double.infinity,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: themePalette.woodFrameDark,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: themePalette.goldAccent,
                  width: 1.0,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3.5),
                child: CustomPaint(
                  painter: _MiniBoardSwatchPainter(themePalette),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isSelected) ...[
                  Icon(
                    Icons.check_circle_rounded,
                    size: 12,
                    color: active.goldBright,
                  ),
                  const SizedBox(width: 3),
                ],
                Flexible(
                  child: Text(
                    themePalette.shortTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? active.goldBright : active.textCream,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniBoardSwatchPainter extends CustomPainter {
  const _MiniBoardSwatchPainter(this.p);

  final BoardPalette p;

  @override
  void paint(Canvas canvas, Size size) {
    // Playing surface
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = p.boardSurfaceMid,
    );

    // 4 mini triangles top & bottom
    final colW = size.width / 4;
    for (int i = 0; i < 4; i++) {
      final isDarkTop = i.isEven;
      final topPath = Path()
        ..moveTo(i * colW, 0)
        ..lineTo((i + 1) * colW, 0)
        ..lineTo((i + 0.5) * colW, size.height * 0.44)
        ..close();
      canvas.drawPath(
        topPath,
        Paint()..color = isDarkTop ? p.triangleDarkTop : p.triangleLightTop,
      );

      final botPath = Path()
        ..moveTo(i * colW, size.height)
        ..lineTo((i + 1) * colW, size.height)
        ..lineTo((i + 0.5) * colW, size.height * 0.56)
        ..close();
      canvas.drawPath(
        botPath,
        Paint()..color = isDarkTop ? p.triangleLightTop : p.triangleDarkTop,
      );
    }

    // Center mini bar
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: 4,
        height: size.height,
      ),
      Paint()..color = p.woodDarkest,
    );

    // Two mini checkers (ivory & ebony)
    final r = size.height * 0.19;
    final whitePos = Offset(size.width * 0.25, size.height * 0.72);
    final blackPos = Offset(size.width * 0.75, size.height * 0.28);

    canvas.drawCircle(whitePos, r, Paint()..color = p.ivoryBase);
    canvas.drawCircle(
      whitePos,
      r,
      Paint()
        ..color = p.ivoryRim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    canvas.drawCircle(blackPos, r, Paint()..color = p.ebonyBase);
    canvas.drawCircle(
      blackPos,
      r,
      Paint()
        ..color = p.ebonyRim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniBoardSwatchPainter oldDelegate) =>
      oldDelegate.p.id != p.id;
}

class _PlayerNameField extends StatelessWidget {
  const _PlayerNameField({
    required this.fieldKey,
    required this.controller,
    required this.player,
    required this.label,
    required this.palette,
    required this.onChanged,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final Player player;
  final String label;
  final BoardPalette palette;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      maxLength: 16,
      onChanged: onChanged,
      style: TextStyle(
        color: palette.textCream,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        counterText: '',
        labelText: label,
        labelStyle: TextStyle(
          color: palette.textMuted,
          fontSize: 11.5,
        ),
        filled: true,
        fillColor: palette.woodDarkest.withValues(alpha: 0.72),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(7),
          child: CheckerWidget(player: player, size: 17),
        ),
        prefixIconConstraints:
            const BoxConstraints(minWidth: 30, minHeight: 30),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: palette.goldDark.withValues(alpha: 0.65),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: palette.goldBright,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

class _TargetChip extends StatelessWidget {
  const _TargetChip({
    required this.chipKey,
    required this.target,
    required this.isSelected,
    required this.palette,
    required this.onTap,
  });

  final Key chipKey;
  final int target;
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? palette.goldAccent
              : palette.woodFrameDark.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? palette.goldBright
                : palette.goldDark.withValues(alpha: 0.5),
            width: isSelected ? 1.4 : 0.9,
          ),
        ),
        child: Text(
          toPersianDigits(target),
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: isSelected ? palette.woodDarkest : palette.textCream,
          ),
        ),
      ),
    );
  }
}
