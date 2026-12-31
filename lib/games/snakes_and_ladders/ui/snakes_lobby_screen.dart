import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/board_theme.dart';
import '../../../core/widgets/dice_color_picker.dart';
import '../engine/snakes_engine.dart';
import 'snakes_board_widget.dart';
import 'snakes_screen.dart';

/// Portrait entry/lobby screen for offline Snakes & Ladders («مار و پله»).
class SnakesEntryScreen extends StatefulWidget {
  const SnakesEntryScreen({super.key});

  @override
  State<SnakesEntryScreen> createState() => _SnakesEntryScreenState();
}

class _SnakesEntryScreenState extends State<SnakesEntryScreen> {
  int _playerCount = 2;
  final List<bool> _isAiFlags = [false, true, true, true];
  bool _requireSixToStart = false;
  bool _challengeMode = false;
  SnakesGameController? _savedSession;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final raw = await PrefsService.instance.loadSnakesSessionJson();
    final restored = SnakesGameController.tryDecodeJson(raw);
    if (!mounted) return;
    setState(() => _savedSession = restored);
  }

  Future<void> _openGame(SnakesGameController controller) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SnakesGameScreen(controller: controller),
      ),
    );
    if (mounted) _loadSaved();
  }

  void _startNewGame() {
    final en = AppL10n.isEn(context);
    final players = [
      for (var i = 0; i < _playerCount; i++)
        SnakesPlayer(
          id: i,
          name: i == 0
              ? (en ? 'You' : 'شما')
              : (_isAiFlags[i]
                  ? (en ? 'AI $i' : 'هوش مصنوعی $i')
                  : (en ? 'Player ${i + 1}' : 'بازیکن ${i + 1}')),
          isAi: i == 0 ? false : _isAiFlags[i],
        ),
    ];
    final ctrl = SnakesGameController(
      players: players,
      requireSixToStart: _requireSixToStart,
      challengeMode: _challengeMode,
    );
    PrefsService.instance.saveSnakesSessionJson(ctrl.encodeJson());
    _openGame(ctrl);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);

    return Scaffold(
      backgroundColor: c.bgBottom,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          key: const ValueKey('snakes_back_button'),
          tooltip: en ? 'Back' : 'بازگشت',
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back_rounded, color: c.accentStrong),
        ),
        title: Text(
          en ? 'Snakes & Ladders' : 'مار و پله',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: c.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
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
                        Icon(
                          Icons.play_circle_filled_rounded,
                          color: c.accentStrong,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            en
                                ? 'Unfinished game saved'
                                : 'بازی نیمه‌تمام ذخیره شده',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        if (_savedSession!.challengeMode)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: c.accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              en ? 'Challenge' : 'چالشی',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: c.accentStrong,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      key: const ValueKey('snakes_resume_button'),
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
                    en ? 'Game Mode' : 'حالت بازی',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          key: const ValueKey('snakes_mode_classic'),
                          label: Center(
                            child: Text(en ? 'Classic' : 'کلاسیک'),
                          ),
                          selected: !_challengeMode,
                          onSelected: (_) =>
                              setState(() => _challengeMode = false),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          key: const ValueKey('snakes_mode_challenge'),
                          avatar: Icon(
                            Icons.auto_awesome_rounded,
                            size: 16,
                            color: _challengeMode
                                ? c.accentStrong
                                : c.textMuted,
                          ),
                          label: Center(
                            child: Text(
                              en ? 'Challenge' : 'حالت چالشی',
                            ),
                          ),
                          selected: _challengeMode,
                          onSelected: (_) =>
                              setState(() => _challengeMode = true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _challengeMode
                        ? (en
                            ? 'Dynamic Shift: Snakes and ladders relocate to new random squares after every dice roll!'
                            : 'جابه‌جایی پویا: بعد از هر پرتاب تاس، جای تمام مارها و نردبان‌ها به‌صورت تصادفی تغییر می‌کند!')
                        : (en
                            ? 'Fixed traditional 10x10 Snakes & Ladders board.'
                            : 'چیدمان استاندارد و ثابت مارها و نردبان‌ها در صفحه 10x10.'),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: _challengeMode ? c.accentStrong : c.textMuted,
                      fontWeight:
                          _challengeMode ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                  const Divider(height: 22),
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
                                child: Text(
                                  en ? '$count Players' : '$count نفره',
                                ),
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
                              color: snakesPlayerColors[i],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              i == 0
                                  ? (en ? 'Player 1 (You)' : 'بازیکن 1 (شما)')
                                  : (en ? 'Player ${i + 1}' : 'بازیکن ${i + 1}'),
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
                                  ? 'Require 6 to Start'
                                  : 'شروع فقط با آوردن 6',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              en
                                  ? 'Players must roll a 6 before entering square 1'
                                  : 'بازیکنان تا وقتی 6 نیاورند وارد خانه 1 نمی‌شوند',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: c.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _requireSixToStart,
                        onChanged: (v) =>
                            setState(() => _requireSixToStart = v),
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
                      key: const ValueKey('snakes_start_button'),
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
          ],
        ),
      ),
    );
  }
}
