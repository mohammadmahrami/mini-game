import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/haptics/haptics_service.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/sound/sound_service.dart';
import '../../../core/stats/stats_service.dart';
import '../../../core/storage/prefs_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/liquid_glass.dart';
import '../../../core/widgets/win_confetti.dart';
import '../engine/hokm_engine.dart';
import 'hokm_card_widget.dart';

export 'hokm_lobby_screen.dart';

/// Active Persian Hokm card table with Liquid Glass HUD, human-like AI pacing,
/// Kot detection, confetti win celebration, haptics, and Local Stats.
class HokmGameScreen extends StatefulWidget {
  const HokmGameScreen({
    super.key,
    required this.controller,
  });

  final HokmController controller;

  @override
  State<HokmGameScreen> createState() => _HokmGameScreenState();
}

class _HokmGameScreenState extends State<HokmGameScreen> {
  final SoundService _sound = SoundService.instance;
  Timer? _aiTimer;
  List<TrickCard> _lastCompletedTrick = const [];
  String? _statusNote;

  HokmController get _game => widget.controller;

  @override
  void initState() {
    super.initState();
    _scheduleAiIfNeeded();
  }

  @override
  void dispose() {
    _aiTimer?.cancel();
    super.dispose();
  }

  void _persist() {
    if (_game.phase == HokmPhase.matchOver) {
      PrefsService.instance.clearHokmSession();
    } else {
      PrefsService.instance.saveHokmSessionJson(_game.encodeJson());
    }
  }

  String _seatName(int seat, bool en) {
    if (seat == 0) return en ? 'You' : 'شما';
    if (seat == 2) return en ? 'Partner' : 'یار';
    if (seat == 1) return en ? 'East' : 'راست';
    return en ? 'West' : 'چپ';
  }

  void _scheduleAiIfNeeded() {
    _aiTimer?.cancel();
    if (!mounted) return;
    if (_game.phase == HokmPhase.choosingHokm && _game.hakemSeat != 0) {
      _aiTimer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted || _game.phase != HokmPhase.choosingHokm) return;
        final suit = HokmAi.chooseHokmSuit(_game.handOf(_game.hakemSeat));
        _chooseHokm(suit);
      });
    } else if (_game.phase == HokmPhase.playing && _game.currentSeat != 0) {
      _aiTimer = Timer(const Duration(milliseconds: 650), () {
        if (!mounted ||
            _game.phase != HokmPhase.playing ||
            _game.currentSeat == 0) {
          return;
        }
        final card = HokmAi.chooseCard(_game);
        _playCard(card);
      });
    }
  }

  void _chooseHokm(HokmSuit suit) {
    final en = AppL10n.isEn(context);
    if (!_game.chooseHokm(suit)) return;
    _sound.play(GameSound.dice);
    HapticsService.instance.lightTap();
    setState(() {
      _statusNote = en
          ? 'Hokm is ${suit.labelEn} ${suit.symbol}'
          : 'حکم: ${suit.labelFa} ${suit.symbol}';
    });
    _persist();
    _scheduleAiIfNeeded();
  }

  void _playCard(HokmCard card) {
    final en = AppL10n.isEn(context);
    final res = _game.playCard(card);
    _sound.play(GameSound.move);
    HapticsService.instance.lightTap();

    if (res != null) {
      _lastCompletedTrick = res.cards;
      final winnerName = _seatName(res.winnerSeat, en);
      if (res.roundFinished) {
        final wonByUs = res.winningTeam == 0;
        if (wonByUs) {
          _sound.play(GameSound.win);
          HapticsService.instance.win();
        } else {
          _sound.play(GameSound.hit);
          HapticsService.instance.impact();
        }
        if (_game.phase == HokmPhase.matchOver) {
          StatsService.instance.recordGame('hokm', won: _game.matchWinnerTeam == 0);
        }
        _statusNote = res.isKot
            ? (en
                ? 'KOT! Team ${res.winningTeam == 0 ? "You" : "AI"} +${res.pointsAwarded} pts'
                : 'کت! تیم ${res.winningTeam == 0 ? "شما" : "حریف"} +${res.pointsAwarded} امتیاز')
            : (en
                ? 'Team ${res.winningTeam == 0 ? "You" : "AI"} wins round!'
                : 'تیم ${res.winningTeam == 0 ? "شما" : "حریف"} این دست را برد!');
      } else {
        _statusNote = en
            ? '$winnerName takes the trick!'
            : '$winnerName این دست را برد!';
      }
      setState(() {});
      _persist();
      if (!res.roundFinished) {
        _aiTimer = Timer(const Duration(milliseconds: 850), () {
          if (!mounted) return;
          setState(() => _lastCompletedTrick = const []);
          _scheduleAiIfNeeded();
        });
      }
      return;
    }

    setState(() {});
    _persist();
    _scheduleAiIfNeeded();
  }

  Future<void> _confirmEndGame() async {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        title: Text(en ? 'End Game & Start New' : 'پایان بازی و شروع جدید',
            style: TextStyle(color: c.textPrimary, fontSize: 16)),
        content: Text(
          en
              ? 'This will close the current match and clear its saved progress.'
              : 'بازی فعلی بسته می‌شود و ذخیره آن پاک خواهد شد.',
          style: TextStyle(color: c.textMuted, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(en ? 'Cancel' : 'انصراف'),
          ),
          ElevatedButton(
            key: const ValueKey('hokm_confirm_end_button'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: c.danger,
              foregroundColor: Colors.white,
            ),
            child: Text(en ? 'End Game' : 'پایان بازی'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _aiTimer?.cancel();
    PrefsService.instance.clearHokmSession();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final myHand = _game.handOf(0);
    final legalCards = _game.legalCardsFor(0).toSet();
    final displayedTrick = _game.currentTrick.isNotEmpty
        ? _game.currentTrick
        : _lastCompletedTrick;
    final showConfetti =
        _game.phase == HokmPhase.matchOver && _game.matchWinnerTeam == 0;

    return Scaffold(
      backgroundColor: c.isDark ? const Color(0xFF0A241A) : const Color(0xFF0F4C36),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Liquid Glass Bar
                  Row(
                    children: [
                      LiquidGlassIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: en ? 'Back' : 'بازگشت',
                        size: 36,
                        color: Colors.white,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _game.hokmSuit != null
                              ? '${en ? "Hokm" : "حکم"}: ${_game.hokmSuit!.symbol} ${en ? _game.hokmSuit!.labelEn : _game.hokmSuit!.labelFa}'
                              : (en ? 'Hokm' : 'حکم'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      LiquidGlassIconButton(
                        icon: _sound.isMuted
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                        tooltip: 'Sound',
                        size: 36,
                        color: Colors.white,
                        onTap: () => setState(() => _sound.toggleMute()),
                      ),
                      const SizedBox(width: 6),
                      LiquidGlassIconButton(
                        icon: Icons.exit_to_app_rounded,
                        tooltip: en ? 'End' : 'پایان',
                        size: 36,
                        color: Colors.redAccent.shade100,
                        onTap: _confirmEndGame,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Score & tricks bar
                  LiquidGlassCard(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    tintColor: Colors.black.withValues(alpha: 0.25),
                    borderColor: Colors.white.withValues(alpha: 0.2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          en
                              ? 'Us: ${_game.team0Rounds}/${_game.targetRounds} (${_game.team0Tricks} tricks)'
                              : 'ما: ${_game.team0Rounds}/${_game.targetRounds} (${_game.team0Tricks} دست)',
                          style: const TextStyle(
                            color: Color(0xFF86EFAC),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          en
                              ? 'Them: ${_game.team1Rounds}/${_game.targetRounds} (${_game.team1Tricks})'
                              : 'حریف: ${_game.team1Rounds}/${_game.targetRounds} (${_game.team1Tricks})',
                          style: const TextStyle(
                            color: Color(0xFFFCA5A5),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Center card table
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_statusNote != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(
                                _statusNote!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          if (_game.phase == HokmPhase.choosingHokm &&
                              _game.hakemSeat == 0)
                            LiquidGlassCard(
                              tintColor: Colors.black.withValues(alpha: 0.35),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    en
                                        ? 'You are Hakem! Choose Trump Suit:'
                                        : 'شما حاکم هستید! حکم را انتخاب کنید:',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 10,
                                    children: [
                                      for (final s in HokmSuit.values)
                                        ElevatedButton(
                                          key: ValueKey('hokm_pick_${s.name}'),
                                          onPressed: () => _chooseHokm(s),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            foregroundColor: s.isRed
                                                ? Colors.red.shade700
                                                : Colors.black87,
                                          ),
                                          child: Text(
                                            '${s.symbol} ${en ? s.labelEn : s.labelFa}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            )
                          else if (_game.phase == HokmPhase.roundOver ||
                              _game.phase == HokmPhase.matchOver)
                            LiquidGlassCard(
                              tintColor: Colors.black.withValues(alpha: 0.42),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _game.phase == HokmPhase.matchOver
                                        ? (_game.matchWinnerTeam == 0
                                            ? (en
                                                ? 'You Won the Match!'
                                                : 'تیم شما برنده مسابقه شد!')
                                            : (en
                                                ? 'Opponents Won the Match'
                                                : 'تیم حریف برنده مسابقه شد'))
                                        : (_game.lastRoundWinnerTeam == 0
                                            ? (en
                                                ? 'Round Won! (+${_game.lastRoundPoints})'
                                                : 'این دست را بردید! (+${_game.lastRoundPoints})')
                                            : (en
                                                ? 'Round Lost (+${_game.lastRoundPoints})'
                                                : 'این دست به حریف رسید (+${_game.lastRoundPoints})')),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton.icon(
                                    key: const ValueKey('hokm_next_button'),
                                    onPressed: () {
                                      setState(() {
                                        _lastCompletedTrick = const [];
                                        if (_game.phase ==
                                            HokmPhase.matchOver) {
                                          _game.resetMatch();
                                        } else {
                                          _game.startNewRound();
                                        }
                                      });
                                      _persist();
                                      _scheduleAiIfNeeded();
                                    },
                                    icon: const Icon(Icons.play_arrow_rounded),
                                    label: Text(
                                      _game.phase == HokmPhase.matchOver
                                          ? (en ? 'Play Again' : 'مسابقه جدید')
                                          : (en ? 'Next Round' : 'دست بعدی'),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else if (displayedTrick.isNotEmpty)
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                for (final tc in displayedTrick)
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      HokmCardWidget(
                                        card: tc.card,
                                        width: 58,
                                        height: 84,
                                        isTrump:
                                            tc.card.suit == _game.hokmSuit,
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        _seatName(tc.seat, en),
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            )
                          else
                            Text(
                              _game.currentSeat == 0
                                  ? (en
                                      ? 'Your turn — tap a card'
                                      : 'نوبت شما — یک کارت را لمس کنید')
                                  : (en
                                      ? '${_seatName(_game.currentSeat, true)} thinking...'
                                      : 'نوبت ${_seatName(_game.currentSeat, false)}...'),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Player Hand (horizontal scrollable crisp cards)
                  RepaintBoundary(
                    child: SizedBox(
                      height: 98,
                      child: Center(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (final card in myHand)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 2.5),
                                  child: HokmCardWidget(
                                    key: ValueKey(
                                      'hokm_card_${card.suit.name}_${card.rank}',
                                    ),
                                    card: card,
                                    width: 56,
                                    height: 84,
                                    isLegal: _game.phase != HokmPhase.playing ||
                                        (_game.currentSeat == 0 &&
                                            legalCards.contains(card)),
                                    isTrump: card.suit == _game.hokmSuit,
                                    onTap: () => _playCard(card),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          WinConfettiOverlay(active: showConfetti),
        ],
      ),
    );
  }
}
