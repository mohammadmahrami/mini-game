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
import 'hokm_table_center.dart';

export 'hokm_lobby_screen.dart';

/// Modernized 4-seat Persian Hokm card room with face-down opponent/partner
/// fans, dealing & card-pickup/slide/sweep animations, برش (Trump Cut) flash,
/// Last Trick («دست قبلی») review dialog, Kot scoring, confetti, and Stats.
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
  Timer? _liftTimer;
  Timer? _sweepTimer;
  Timer? _cutBadgeTimer;

  List<TrickCard> _lingeringTrick = const [];
  int? _liftingSeat;
  int? _sweepToSeat;
  bool _showTrumpCut = false;
  int _dealingWave = 1;
  String? _statusNote;

  HokmController get _game => widget.controller;

  @override
  void initState() {
    super.initState();
    _scheduleAiIfNeeded();
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }

  void _cancelTimers() {
    _aiTimer?.cancel();
    _liftTimer?.cancel();
    _sweepTimer?.cancel();
    _cutBadgeTimer?.cancel();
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
    _liftTimer?.cancel();
    if (!mounted) return;
    if (_game.phase == HokmPhase.choosingHokm && _game.hakemSeat != 0) {
      _aiTimer = Timer(const Duration(milliseconds: 850), () {
        if (!mounted || _game.phase != HokmPhase.choosingHokm) return;
        final suit = HokmAi.chooseHokmSuit(_game.handOf(_game.hakemSeat));
        _chooseHokm(suit);
      });
    } else if (_game.phase == HokmPhase.playing && _game.currentSeat != 0) {
      final aiSeat = _game.currentSeat;
      _aiTimer = Timer(const Duration(milliseconds: 480), () {
        if (!mounted ||
            _game.phase != HokmPhase.playing ||
            _game.currentSeat != aiSeat) {
          return;
        }
        setState(() => _liftingSeat = aiSeat);
        _liftTimer = Timer(const Duration(milliseconds: 170), () {
          if (!mounted ||
              _game.phase != HokmPhase.playing ||
              _game.currentSeat != aiSeat) {
            return;
          }
          setState(() => _liftingSeat = null);
          final card = HokmAi.chooseCard(_game);
          _playCard(card);
        });
      });
    }
  }

  void _chooseHokm(HokmSuit suit) {
    final en = AppL10n.isEn(context);
    if (!_game.chooseHokm(suit)) return;
    _sound.play(GameSound.dice);
    HapticsService.instance.lightTap();
    setState(() {
      _dealingWave++;
      _statusNote = en
          ? 'Hokm is ${suit.labelEn} ${suit.symbol}'
          : 'حکم: ${suit.labelFa} ${suit.symbol}';
    });
    _persist();
    _scheduleAiIfNeeded();
  }

  void _triggerTrumpCutFlash() {
    _cutBadgeTimer?.cancel();
    _showTrumpCut = true;
    _cutBadgeTimer = Timer(const Duration(milliseconds: 950), () {
      if (!mounted) return;
      setState(() => _showTrumpCut = false);
    });
  }

  void _playCard(HokmCard card) {
    final en = AppL10n.isEn(context);
    final res = _game.playCard(card);
    if (_game.lastPlayWasTrumpCut) {
      _sound.play(GameSound.hit);
      HapticsService.instance.impact();
      _triggerTrumpCutFlash();
    } else {
      _sound.play(GameSound.move);
      HapticsService.instance.lightTap();
    }

    if (res != null) {
      _lingeringTrick = res.cards;
      _sweepToSeat = null;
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
          StatsService.instance.recordGame(
            'hokm',
            won: _game.matchWinnerTeam == 0,
          );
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
        _sweepTimer?.cancel();
        _sweepTimer = Timer(const Duration(milliseconds: 620), () {
          if (!mounted) return;
          setState(() => _sweepToSeat = res.winnerSeat);
          _aiTimer = Timer(const Duration(milliseconds: 230), () {
            if (!mounted) return;
            setState(() {
              _lingeringTrick = const [];
              _sweepToSeat = null;
            });
            _scheduleAiIfNeeded();
          });
        });
      }
      return;
    }

    setState(() {});
    _persist();
    _scheduleAiIfNeeded();
  }

  void _showLastTrickDialog() {
    final last = _game.lastCompletedTrick;
    if (last.isEmpty) return;
    final en = AppL10n.isEn(context);
    final winner = _game.lastTrickWinner;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0C3526),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
        title: Row(
          children: [
            const Icon(Icons.history_rounded, color: Color(0xFFFDE68A), size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                en ? 'Last Trick' : 'دست قبلی',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (final tc in last)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  HokmCardWidget(
                    card: tc.card,
                    width: 54,
                    height: 78,
                    isTrump: tc.card.suit == _game.hokmSuit,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (tc.seat == winner) ...[
                        const Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: Color(0xFFFBBF24),
                        ),
                        const SizedBox(width: 2),
                      ],
                      Text(
                        _seatName(tc.seat, en),
                        style: TextStyle(
                          color: tc.seat == winner
                              ? const Color(0xFFFDE68A)
                              : Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
        actions: [
          TextButton(
            key: const ValueKey('hokm_last_trick_close_button'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              en ? 'Close' : 'بستن',
              style: const TextStyle(color: Color(0xFFFDE68A)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmEndGame() async {
    final c = AppThemeScope.colorsOf(context);
    final en = AppL10n.isEn(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        title: Text(
          en ? 'End Game & Start New' : 'پایان بازی و شروع جدید',
          style: TextStyle(color: c.textPrimary, fontSize: 16),
        ),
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
    _cancelTimers();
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
        : _lingeringTrick;
    final hasLastTrick = _game.lastCompletedTrick.isNotEmpty;
    final showConfetti =
        _game.phase == HokmPhase.matchOver && _game.matchWinnerTeam == 0;

    return Scaffold(
      backgroundColor:
          c.isDark ? const Color(0xFF0A241A) : const Color(0xFF0F4C36),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Liquid Glass HUD Bar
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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      GestureDetector(
                        key: const ValueKey('hokm_last_trick_button'),
                        onTap: hasLastTrick ? _showLastTrickDialog : null,
                        child: Opacity(
                          opacity: hasLastTrick ? 1.0 : 0.42,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.28),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.history_rounded,
                                  size: 14,
                                  color: Color(0xFFFDE68A),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  en ? 'Last Trick' : 'دست قبلی',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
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
                  const SizedBox(height: 6),

                  // Score & tricks bar
                  LiquidGlassCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
                            fontFeatures: [FontFeature.tabularFigures()],
                            fontSize: 12,
                          ),
                        ),
                        if (_statusNote != null)
                          Flexible(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              child: Text(
                                _statusNote!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFFFDE68A),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                        Text(
                          en
                              ? 'Them: ${_game.team1Rounds}/${_game.targetRounds} (${_game.team1Tricks})'
                              : 'حریف: ${_game.team1Rounds}/${_game.targetRounds} (${_game.team1Tricks})',
                          style: const TextStyle(
                            color: Color(0xFFFCA5A5),
                            fontWeight: FontWeight.bold,
                            fontFeatures: [FontFeature.tabularFigures()],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),

                  // North Seat (Partner — seat 2)
                  Center(
                    child: HokmOpponentFanWidget(
                      key: const ValueKey('hokm_fan_seat_2'),
                      seatLabel: _seatName(2, en),
                      cardCount: _game.cardCountOf(2),
                      isActiveTurn: _game.phase == HokmPhase.playing &&
                          _game.currentSeat == 2,
                      isHakem: _game.hakemSeat == 2,
                      isPartner: true,
                      liftingCard: _liftingSeat == 2,
                      pullOffset: const Offset(0, 12),
                    ),
                  ),

                  // Middle 4-Player Table Row: [West (3) | Center Arena | East (1)]
                  Expanded(
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        children: [
                          HokmOpponentFanWidget(
                            key: const ValueKey('hokm_fan_seat_3'),
                            seatLabel: _seatName(3, en),
                            cardCount: _game.cardCountOf(3),
                            isActiveTurn: _game.phase == HokmPhase.playing &&
                                _game.currentSeat == 3,
                            isHakem: _game.hakemSeat == 3,
                            isPartner: false,
                            isVertical: true,
                            liftingCard: _liftingSeat == 3,
                            pullOffset: const Offset(12, 0),
                          ),
                          Expanded(
                            child: Center(
                              child: Directionality(
                                textDirection:
                                    en ? TextDirection.ltr : TextDirection.rtl,
                                child: _buildCenterArena(
                                  en: en,
                                  displayedTrick: displayedTrick,
                                ),
                              ),
                            ),
                          ),
                          HokmOpponentFanWidget(
                            key: const ValueKey('hokm_fan_seat_1'),
                            seatLabel: _seatName(1, en),
                            cardCount: _game.cardCountOf(1),
                            isActiveTurn: _game.phase == HokmPhase.playing &&
                                _game.currentSeat == 1,
                            isHakem: _game.hakemSeat == 1,
                            isPartner: false,
                            isVertical: true,
                            liftingCard: _liftingSeat == 1,
                            pullOffset: const Offset(-12, 0),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // South Seat Label (You — seat 0) + Turn prompt
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_game.hakemSeat == 0) ...[
                          const Icon(
                            Icons.workspace_premium_rounded,
                            size: 14,
                            color: Color(0xFFFBBF24),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          _game.phase == HokmPhase.playing &&
                                  _game.currentSeat == 0
                              ? (en
                                  ? 'Your turn — tap a card'
                                  : 'نوبت شما — یک کارت را لمس کنید')
                              : _seatName(0, en),
                          style: TextStyle(
                            color: _game.currentSeat == 0
                                ? const Color(0xFFFDE68A)
                                : Colors.white70,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Player Hand (horizontal scrollable crisp cards)
                  RepaintBoundary(
                    child: SizedBox(
                      height: 94,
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
                                    horizontal: 2.5,
                                  ),
                                  child: HokmCardWidget(
                                    key: ValueKey(
                                      'hokm_card_${card.suit.name}_${card.rank}',
                                    ),
                                    card: card,
                                    width: 55,
                                    height: 82,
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

  Widget _buildCenterArena({
    required bool en,
    required List<TrickCard> displayedTrick,
  }) {
    if (_game.phase == HokmPhase.choosingHokm && _game.hakemSeat == 0) {
      return LiquidGlassCard(
        tintColor: Colors.black.withValues(alpha: 0.35),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              en
                  ? 'You are Hakem! Choose Trump Suit:'
                  : 'شما حاکم هستید! حکم را انتخاب کنید:',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final s in HokmSuit.values)
                  ElevatedButton(
                    key: ValueKey('hokm_pick_${s.name}'),
                    onPressed: () => _chooseHokm(s),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor:
                          s.isRed ? Colors.red.shade700 : Colors.black87,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    ),
                    child: Text(
                      '${s.symbol} ${en ? s.labelEn : s.labelFa}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    if (_game.phase == HokmPhase.roundOver ||
        _game.phase == HokmPhase.matchOver) {
      return LiquidGlassCard(
        tintColor: Colors.black.withValues(alpha: 0.44),
        padding: const EdgeInsets.all(14),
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
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              key: const ValueKey('hokm_next_button'),
              onPressed: () {
                setState(() {
                  _lingeringTrick = const [];
                  _sweepToSeat = null;
                  _showTrumpCut = false;
                  _dealingWave++;
                  if (_game.phase == HokmPhase.matchOver) {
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
      );
    }

    return HokmTableCenter(
      displayedTrick: displayedTrick,
      hokmSuit: _game.hokmSuit,
      seatLabelBuilder: (seat) => _seatName(seat, en),
      isEn: en,
      sweepToSeat: _sweepToSeat,
      showTrumpCut: _showTrumpCut,
      dealingWave: _dealingWave,
    );
  }
}
