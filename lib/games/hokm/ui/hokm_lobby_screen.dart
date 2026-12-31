import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/liquid_glass.dart';
import '../../../core/widgets/saved_game_card.dart';
import '../engine/hokm_engine.dart';
import 'hokm_screen.dart';

/// Clean Portrait lobby screen for Persian Hokm («حکم»).
class HokmEntryScreen extends StatefulWidget {
  const HokmEntryScreen({super.key});

  @override
  State<HokmEntryScreen> createState() => _HokmEntryScreenState();
}

class _HokmEntryScreenState extends State<HokmEntryScreen> {
  int _targetRounds = 7;
  HokmController? _saved;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final raw = await PrefsService.instance.loadHokmSessionJson();
    final ctrl = HokmController.tryDecodeJson(raw);
    if (!mounted) return;
    setState(() => _saved = ctrl);
  }

  Future<void> _openGame(HokmController ctrl) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HokmGameScreen(controller: ctrl),
      ),
    );
    if (mounted) _loadSaved();
  }

  void _startNew() {
    final ctrl = HokmController(targetRounds: _targetRounds);
    PrefsService.instance.saveHokmSessionJson(ctrl.encodeJson());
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
          key: const ValueKey('hokm_back_button'),
          tooltip: en ? 'Back' : 'بازگشت',
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back_rounded, color: c.accentStrong),
        ),
        title: Text(
          en ? 'Hokm' : 'حکم',
          style: TextStyle(fontWeight: FontWeight.w800, color: c.textPrimary),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (_saved != null) ...[
              SavedGameResumeCard(
                title:
                    en ? 'Unfinished match saved' : 'دست نیمه‌تمام ذخیره شده',
                resumeLabel: en ? 'Resume Match' : 'ادامه بازی قبلی',
                resumeKey: const ValueKey('hokm_resume_button'),
                deleteKey: const ValueKey('hokm_delete_saved_button'),
                onResume: () => _openGame(_saved!),
                onDeleteConfirmed: () async {
                  await PrefsService.instance.clearHokmSession();
                  if (mounted) setState(() => _saved = null);
                },
              ),
              const SizedBox(height: 14),
            ],
            LiquidGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    en ? 'Match Target (Rounds)' : 'تعداد دست‌های برد مسابقه',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final t in [3, 5, 7])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              key: ValueKey('hokm_target_$t'),
                              label: Center(
                                child: Text(en ? '$t Rounds' : '$t دست'),
                              ),
                              selected: _targetRounds == t,
                              onSelected: (_) =>
                                  setState(() => _targetRounds = t),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    en
                        ? 'You + Partner AI vs 2 Opponent AIs • Kot (7-0) = 2 pts • Hakem-Kot = 3 pts'
                        : 'شما و یار هوش مصنوعی در برابر 2 حریف • کت (7-0) = 2 امتیاز • حاکم‌کت = 3 امتیاز',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.45,
                      color: c.textMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      key: const ValueKey('hokm_start_button'),
                      onPressed: _startNew,
                      icon: const Icon(Icons.style_rounded),
                      label: Text(
                        en ? 'Start New Game' : 'شروع بازی حکم',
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
