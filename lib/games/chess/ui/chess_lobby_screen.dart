import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/theme/app_theme.dart';
import '../engine/chess_engine.dart';
import 'chess_board_widget.dart';
import 'chess_screen.dart';
import 'chess_style.dart';
import 'chess_style_sheet.dart';

/// Portrait entry/lobby screen for Chess («شطرنج») with live board & piece
/// customization preview.
class ChessEntryScreen extends StatefulWidget {
  const ChessEntryScreen({super.key});

  @override
  State<ChessEntryScreen> createState() => _ChessEntryScreenState();
}

class _ChessEntryScreenState extends State<ChessEntryScreen> {
  bool _vsAi = true;
  ChessDifficulty _difficulty = ChessDifficulty.medium;
  ChessColorChoice _colorChoice = ChessColorChoice.white;
  ChessGameController? _saved;
  ChessVisualSettings _visualSettings = const ChessVisualSettings();

  @override
  void initState() {
    super.initState();
    _loadSaved();
    _loadVisualSettings();
  }

  Future<void> _loadSaved() async {
    final raw = await PrefsService.instance.loadChessSessionJson();
    final ctrl = ChessGameController.tryDecodeJson(raw);
    if (!mounted) return;
    setState(() => _saved = ctrl);
  }

  Future<void> _loadVisualSettings() async {
    final styleKey = await PrefsService.instance.loadChessPieceStyleKey();
    final colorKey = await PrefsService.instance.loadChessPieceColorKey();
    final boardKey = await PrefsService.instance.loadChessBoardThemeKey();
    if (!mounted) return;
    setState(() {
      _visualSettings = ChessVisualSettings(
        pieceStyle: ChessPieceStyle.fromStorageKey(styleKey),
        pieceColorSet: ChessPieceColorSet.fromStorageKey(colorKey),
        boardTheme: ChessBoardTheme.fromStorageKey(boardKey),
      );
    });
  }

  void _saveVisualSettings(ChessVisualSettings next) {
    setState(() => _visualSettings = next);
    PrefsService.instance.saveChessPieceStyleKey(next.pieceStyle.storageKey);
    PrefsService.instance.saveChessPieceColorKey(next.pieceColorSet.storageKey);
    PrefsService.instance.saveChessBoardThemeKey(next.boardTheme.storageKey);
  }

  Future<void> _openStylePicker() async {
    await showChessStyleSheet(
      context,
      initial: _visualSettings,
      onChanged: _saveVisualSettings,
    );
  }

  Future<void> _openGame(ChessGameController ctrl) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChessGameScreen(
          controller: ctrl,
          initialVisualSettings: _visualSettings,
        ),
      ),
    );
    if (mounted) {
      _loadSaved();
      _loadVisualSettings();
    }
  }

  void _startNew() {
    final ctrl = ChessGameController(
      vsAi: _vsAi,
      difficulty: _difficulty,
      humanColor: _vsAi ? _colorChoice.resolve() : ChessColorChoice.white.resolve(),
    );
    PrefsService.instance.saveChessSessionJson(ctrl.encodeJson());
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
          key: const ValueKey('chess_back_button'),
          tooltip: en ? 'Back' : 'بازگشت',
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back_rounded, color: c.accentStrong),
        ),
        title: Text(
          en ? 'Chess' : 'شطرنج',
          style: TextStyle(fontWeight: FontWeight.w800, color: c.textPrimary),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (_saved != null) ...[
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
                    Text(
                      en ? 'Unfinished game saved' : 'بازی نیمه‌تمام ذخیره شده',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      key: const ValueKey('chess_resume_button'),
                      onPressed: () => _openGame(_saved!),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(en ? 'Resume Game' : 'ادامه بازی قبلی'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            // Live board & piece style card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.palette_rounded,
                          size: 18, color: c.accentStrong),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          en ? 'Board & Piece Style' : 'استایل مهره و صفحه',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      TextButton(
                        key: const ValueKey('chess_lobby_style_button'),
                        onPressed: _openStylePicker,
                        child: Text(en ? 'Customize' : 'تغییر'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: _openStylePicker,
                    borderRadius: BorderRadius.circular(14),
                    child: ChessStylePreviewStrip(settings: _visualSettings),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _MetaPill(
                        label: en
                            ? _visualSettings.pieceStyle.labelEn
                            : _visualSettings.pieceStyle.labelFa,
                        colors: c,
                      ),
                      _MetaPill(
                        label: en
                            ? _visualSettings.pieceColorSet.labelEn
                            : _visualSettings.pieceColorSet.labelFa,
                        colors: c,
                      ),
                      _MetaPill(
                        label: en
                            ? _visualSettings.boardTheme.labelEn
                            : _visualSettings.boardTheme.labelFa,
                        colors: c,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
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
                    en ? 'Mode' : 'حالت بازی',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: Center(
                            child: Text(en ? 'vs AI' : 'تک‌نفره (هوش مصنوعی)'),
                          ),
                          selected: _vsAi,
                          onSelected: (_) => setState(() => _vsAi = true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: Center(
                            child: Text(en ? '2 Players' : 'دونفره آفلاین'),
                          ),
                          selected: !_vsAi,
                          onSelected: (_) => setState(() => _vsAi = false),
                        ),
                      ),
                    ],
                  ),
                  if (_vsAi) ...[
                    const SizedBox(height: 14),
                    Text(
                      en ? 'Your Color' : 'رنگ مهره شما',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final choice in ChessColorChoice.values)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: ChoiceChip(
                                key: ValueKey('chess_side_${choice.storageKey}'),
                                label: Center(
                                  child: Text(en ? choice.labelEn : choice.labelFa),
                                ),
                                selected: _colorChoice == choice,
                                onSelected: (_) =>
                                    setState(() => _colorChoice = choice),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      en ? 'AI Difficulty' : 'سطح هوش مصنوعی',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final diff in ChessDifficulty.values)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: ChoiceChip(
                                key: ValueKey('chess_diff_${diff.storageKey}'),
                                label: Center(
                                  child: Text(en ? diff.labelEn : diff.labelFa),
                                ),
                                selected: _difficulty == diff,
                                onSelected: (_) =>
                                    setState(() => _difficulty = diff),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      key: const ValueKey('chess_start_button'),
                      onPressed: _startNew,
                      icon: const Icon(Icons.castle_rounded),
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

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label, required this.colors});

  final String label;
  final AppResolvedColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colors.accent.withValues(alpha: colors.isDark ? 0.16 : 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: colors.textMuted,
        ),
      ),
    );
  }
}
