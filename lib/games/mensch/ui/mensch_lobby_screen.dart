import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/board_theme.dart';
import '../../../core/widgets/dice_color_picker.dart';
import '../engine/mensch_engine.dart';
import 'mensch_board_widget.dart';
import 'mensch_screen.dart';

/// Portrait entry/lobby screen for offline Mensch / Ludo («منچ»).
class MenschEntryScreen extends StatefulWidget {
  const MenschEntryScreen({super.key});

  @override
  State<MenschEntryScreen> createState() => _MenschEntryScreenState();
}

class _MenschEntryScreenState extends State<MenschEntryScreen> {
  int _playerCount = 2;
  final List<bool> _isAiFlags = [false, true, true, true];
  bool _safeSquaresEnabled = true;
  MenschGameController? _savedSession;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final raw = await PrefsService.instance.loadMenschSessionJson();
    final restored = MenschGameController.tryDecodeJson(raw);
    if (!mounted) return;
    setState(() => _savedSession = restored);
  }

  Future<void> _openGame(MenschGameController controller) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MenschGameScreen(controller: controller),
      ),
    );
    if (mounted) _loadSaved();
  }

  void _startNewGame() {
    final en = AppL10n.isEn(context);
    final colorNames = en
        ? const ['Red', 'Green', 'Yellow', 'Blue']
        : const ['قرمز', 'سبز', 'زرد', 'آبی'];
    final colorIndices =
        _playerCount == 2 ? [0, 2] : [for (var i = 0; i < _playerCount; i++) i];
    final players = [
      for (var i = 0; i < _playerCount; i++)
        MenschPlayer(
          id: i,
          colorIndex: colorIndices[i],
          name: i == 0
              ? (en
                  ? 'You (${colorNames[colorIndices[i]]})'
                  : 'شما (${colorNames[colorIndices[i]]})')
              : (_isAiFlags[i]
                  ? (en
                      ? 'AI (${colorNames[colorIndices[i]]})'
                      : 'هوش (${colorNames[colorIndices[i]]})')
                  : (en ? 'Player ${i + 1}' : 'بازیکن ${i + 1}')),
          isAi: i == 0 ? false : _isAiFlags[i],
        ),
    ];
    final ctrl = MenschGameController(
      players: players,
      safeSquaresEnabled: _safeSquaresEnabled,
    );
    PrefsService.instance.saveMenschSessionJson(ctrl.encodeJson());
    _openGame(ctrl);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final colorNames = en
        ? const ['Red', 'Green', 'Yellow', 'Blue']
        : const ['قرمز', 'سبز', 'زرد', 'آبی'];
    final previewColors =
        _playerCount == 2 ? [0, 2] : [for (var i = 0; i < _playerCount; i++) i];

    return Scaffold(
      backgroundColor: c.bgBottom,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          key: const ValueKey('mensch_back_button'),
          tooltip: en ? 'Back' : 'بازگشت',
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back_rounded, color: c.accentStrong),
        ),
        title: Text(
          en ? 'Mensch (Ludo)' : 'منچ',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: c.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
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
                                ? 'Unfinished Mensch game saved'
                                : 'بازی منچ نیمه‌تمام ذخیره شده',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      key: const ValueKey('mensch_resume_button'),
                      onPressed: () => _openGame(_savedSession!),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(en ? 'Resume Game' : 'ادامه بازی قبلی'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    en ? 'Players' : 'تعداد بازیکنان',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final count in [2, 3, 4])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Center(
                                child: Text(en ? '$count Players' : '$count نفره'),
                              ),
                              selected: _playerCount == count,
                              onSelected: (_) =>
                                  setState(() => _playerCount = count),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const Divider(height: 22),
                  DiceColorPickerCard(
                    selectedColor: BoardThemeScope.diceColorOf(context),
                    palette: BoardThemeScope.of(context),
                    appColors: c,
                    onSelected: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    en
                        ? 'Player Setup (Human / AI)'
                        : 'ترکیب بازیکنان (انسان / هوش مصنوعی)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < _playerCount; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: menschColors[previewColors[i]],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              i == 0
                                  ? (en
                                      ? 'You (${colorNames[previewColors[i]]})'
                                      : 'شما (${colorNames[previewColors[i]]})')
                                  : (en
                                      ? 'Player ${i + 1} (${colorNames[previewColors[i]]})'
                                      : 'بازیکن ${i + 1} (${colorNames[previewColors[i]]})'),
                              style: TextStyle(
                                color: c.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (i > 0)
                            SegmentedButton<bool>(
                              segments: [
                                ButtonSegment(
                                  value: false,
                                  label: Text(en ? 'Human' : 'انسان'),
                                ),
                                ButtonSegment(
                                  value: true,
                                  label: Text(en ? 'AI' : 'هوش'),
                                ),
                              ],
                              selected: {_isAiFlags[i]},
                              onSelectionChanged: (sel) =>
                                  setState(() => _isAiFlags[i] = sel.first),
                            ),
                        ],
                      ),
                    ),
                  const Divider(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              en
                                  ? 'Safe Squares (★)'
                                  : 'خانه‌های امن (ستاره‌دار ★)',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              en
                                  ? 'Pawns on start stars cannot be captured'
                                  : 'در خانه‌های شروع هر رنگ، مهره‌ها زده نمی‌شوند',
                              style:
                                  TextStyle(fontSize: 11.5, color: c.textMuted),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _safeSquaresEnabled,
                        onChanged: (v) =>
                            setState(() => _safeSquaresEnabled = v),
                      ),
                    ],
                  ),
                  const Divider(height: 22),
                  DiceColorPickerCard(
                    selectedColor: BoardThemeScope.diceColorOf(context),
                    palette: BoardThemeScope.of(context),
                    appColors: c,
                    onSelected: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      key: const ValueKey('mensch_start_button'),
                      onPressed: _startNewGame,
                      icon: const Icon(Icons.grid_view_rounded),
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
          ],
        ),
      ),
    );
  }
}
