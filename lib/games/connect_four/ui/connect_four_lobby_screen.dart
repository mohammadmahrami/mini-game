import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/theme/app_theme.dart';
import '../engine/connect_four_engine.dart';
import 'connect_four_screen.dart';

/// Portrait entry/lobby screen for Connect 4 («چهار در یک»).
class ConnectFourEntryScreen extends StatefulWidget {
  const ConnectFourEntryScreen({super.key});

  @override
  State<ConnectFourEntryScreen> createState() => _ConnectFourEntryScreenState();
}

class _ConnectFourEntryScreenState extends State<ConnectFourEntryScreen> {
  bool _vsAi = true;
  C4Difficulty _difficulty = C4Difficulty.medium;
  ConnectFourController? _saved;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final raw = await PrefsService.instance.loadConnectFourSessionJson();
    final ctrl = ConnectFourController.tryDecodeJson(raw);
    if (!mounted) return;
    setState(() => _saved = ctrl);
  }

  Future<void> _openGame(ConnectFourController ctrl) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConnectFourGameScreen(controller: ctrl),
      ),
    );
    if (mounted) _loadSaved();
  }

  void _startNew() {
    final ctrl = ConnectFourController(
      vsAi: _vsAi,
      difficulty: _difficulty,
    );
    PrefsService.instance.saveConnectFourSessionJson(ctrl.encodeJson());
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
          key: const ValueKey('c4_back_button'),
          tooltip: en ? 'Back' : 'بازگشت',
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back_rounded, color: c.accentStrong),
        ),
        title: Text(
          en ? 'Connect 4' : 'چهار در یک',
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
                      key: const ValueKey('c4_resume_button'),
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
                        for (final diff in C4Difficulty.values)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: ChoiceChip(
                                key: ValueKey('c4_diff_${diff.storageKey}'),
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
                      key: const ValueKey('c4_start_button'),
                      onPressed: _startNew,
                      icon: const Icon(Icons.view_column_rounded),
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
