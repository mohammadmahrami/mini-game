import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/theme/app_theme.dart';
import '../engine/othello_engine.dart';
import 'othello_screen.dart';

/// Portrait entry/lobby screen for Othello / Reversi («اتللو»).
class OthelloEntryScreen extends StatefulWidget {
  const OthelloEntryScreen({super.key});

  @override
  State<OthelloEntryScreen> createState() => _OthelloEntryScreenState();
}

class _OthelloEntryScreenState extends State<OthelloEntryScreen> {
  bool _vsAi = true;
  OthelloDifficulty _difficulty = OthelloDifficulty.medium;
  bool _showFlipPreview = true;
  OthelloController? _saved;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final raw = await PrefsService.instance.loadOthelloSessionJson();
    final ctrl = OthelloController.tryDecodeJson(raw);
    if (!mounted) return;
    setState(() => _saved = ctrl);
  }

  Future<void> _openGame(OthelloController ctrl) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OthelloGameScreen(
          controller: ctrl,
          showFlipPreview: _showFlipPreview,
        ),
      ),
    );
    if (mounted) _loadSaved();
  }

  void _startNew() {
    final ctrl = OthelloController(vsAi: _vsAi, difficulty: _difficulty);
    PrefsService.instance.saveOthelloSessionJson(ctrl.encodeJson());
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
          key: const ValueKey('othello_back_button'),
          tooltip: en ? 'Back' : 'بازگشت',
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back_rounded, color: c.accentStrong),
        ),
        title: Text(
          en ? 'Othello (Reversi)' : 'اتللو',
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
                      key: const ValueKey('othello_resume_button'),
                      onPressed: () => _openGame(_saved!),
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
                        for (final diff in OthelloDifficulty.values)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: ChoiceChip(
                                key: ValueKey('othello_diff_${diff.storageKey}'),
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
                  const Divider(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          en
                              ? 'Show flip count on legal moves'
                              : 'نمایش تعداد مهره‌های قابل برگشت',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      Switch(
                        value: _showFlipPreview,
                        onChanged: (v) => setState(() => _showFlipPreview = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      key: const ValueKey('othello_start_button'),
                      onPressed: _startNew,
                      icon: const Icon(Icons.contrast_rounded),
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
