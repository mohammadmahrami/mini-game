import 'dart:convert';
import 'dart:math';

enum HokmSuit {
  spades('♠', 'پیک', 'Spades', false),
  hearts('♥', 'دل', 'Hearts', true),
  diamonds('♦', 'خشت', 'Diamonds', true),
  clubs('♣', 'گشنیز', 'Clubs', false);

  const HokmSuit(this.symbol, this.labelFa, this.labelEn, this.isRed);
  final String symbol;
  final String labelFa;
  final String labelEn;
  final bool isRed;

  static HokmSuit fromName(String name) => values.byName(name);
}

class HokmCard {
  const HokmCard({required this.suit, required this.rank});

  factory HokmCard.fromJson(Map<String, dynamic> json) {
    if (json['s'] is! String || json['r'] is! num) {
      throw const FormatException('Invalid HokmCard JSON');
    }
    final rank = (json['r'] as num).toInt();
    if (rank < 2 || rank > 14) {
      throw const FormatException('HokmCard rank out of 2..14');
    }
    return HokmCard(
      suit: HokmSuit.fromName(json['s'] as String),
      rank: rank,
    );
  }

  final HokmSuit suit;

  /// Rank `2..14` (`11=J`, `12=Q`, `13=K`, `14=A`).
  final int rank;

  String get rankLabel {
    switch (rank) {
      case 11:
        return 'J';
      case 12:
        return 'Q';
      case 13:
        return 'K';
      case 14:
        return 'A';
      default:
        return '$rank';
    }
  }

  Map<String, dynamic> toJson() => {'s': suit.name, 'r': rank};

  @override
  bool operator ==(Object other) =>
      other is HokmCard && other.suit == suit && other.rank == rank;

  @override
  int get hashCode => Object.hash(suit, rank);

  @override
  String toString() => '$rankLabel${suit.symbol}';
}

class TrickCard {
  const TrickCard({required this.seat, required this.card});

  factory TrickCard.fromJson(Map<String, dynamic> json) {
    if (json['seat'] is! num || json['card'] is! Map<String, dynamic>) {
      throw const FormatException('Invalid TrickCard JSON');
    }
    final seat = (json['seat'] as num).toInt();
    if (seat < 0 || seat > 3) {
      throw const FormatException('TrickCard seat out of 0..3');
    }
    return TrickCard(
      seat: seat,
      card: HokmCard.fromJson(json['card'] as Map<String, dynamic>),
    );
  }

  final int seat;
  final HokmCard card;

  Map<String, dynamic> toJson() => {'seat': seat, 'card': card.toJson()};
}

enum HokmPhase {
  choosingHokm,
  playing,
  roundOver,
  matchOver,
}

class HokmTrickResult {
  const HokmTrickResult({
    required this.winnerSeat,
    required this.cards,
    required this.roundFinished,
    this.winningTeam,
    this.pointsAwarded = 0,
    this.isKot = false,
  });

  final int winnerSeat;
  final List<TrickCard> cards;
  final bool roundFinished;
  final int? winningTeam;
  final int pointsAwarded;
  final bool isKot;
}

/// Pure Dart engine implementing authentic Iranian 4-player Hokm rules:
/// - Seats: 0 (You) & 2 (Partner) = Team 0; 1 (East) & 3 (West) = Team 1.
/// - First deal 5 cards -> Hakem picks trump suit (Hokm) -> deal remaining 8.
/// - Must follow lead suit when possible.
/// - First team to 7 tricks wins round (Kot 7-0 = +2 pts, Hakem-Kot = +3 pts).
/// - Hakem stays on winning team or passes clockwise.
class HokmController {
  HokmController({
    this.targetRounds = 7,
    int? initialHakem,
    Random? random,
  }) : _random = random ?? Random() {
    _hakemSeat = (initialHakem ?? _random.nextInt(4)).clamp(0, 3);
    startNewRound(keepHakem: true);
  }

  factory HokmController.fromJson(Map<String, dynamic> json) {
    if (json['phase'] is! String || json['currentSeat'] is! num) {
      throw const FormatException('Missing Hokm phase or currentSeat');
    }
    final target = ((json['targetRounds'] as num?)?.toInt() ?? 7).clamp(1, 21);
    final hakem = ((json['hakemSeat'] as num?)?.toInt() ?? 0);
    final current = (json['currentSeat'] as num).toInt();
    if (hakem < 0 || hakem > 3 || current < 0 || current > 3) {
      throw const FormatException('Hokm seat index out of 0..3');
    }
    final ctrl = HokmController(
      targetRounds: target,
      initialHakem: hakem,
    );
    ctrl._phase = HokmPhase.values.byName(json['phase'] as String);
    ctrl._currentSeat = current;
    ctrl._hokmSuit = json['hokmSuit'] is String
        ? HokmSuit.fromName(json['hokmSuit'] as String)
        : null;
    ctrl._team0Rounds =
        ((json['team0Rounds'] as num?)?.toInt() ?? 0).clamp(0, 99);
    ctrl._team1Rounds =
        ((json['team1Rounds'] as num?)?.toInt() ?? 0).clamp(0, 99);
    ctrl._team0Tricks =
        ((json['team0Tricks'] as num?)?.toInt() ?? 0).clamp(0, 7);
    ctrl._team1Tricks =
        ((json['team1Tricks'] as num?)?.toInt() ?? 0).clamp(0, 7);

    final handsRaw = json['hands'];
    if (handsRaw is! List || handsRaw.length != 4) {
      throw const FormatException('Hokm hands must have 4 seats');
    }
    for (var i = 0; i < 4; i++) {
      final seatRaw = handsRaw[i];
      if (seatRaw is! List || seatRaw.length > 13) {
        throw const FormatException('Invalid Hokm seat hand');
      }
      ctrl._hands[i] = seatRaw
          .whereType<Map<String, dynamic>>()
          .map(HokmCard.fromJson)
          .toList();
    }

    final remRaw = (json['remainingDeck'] as List<dynamic>?) ?? const [];
    if (remRaw.length > 32) {
      throw const FormatException('Invalid Hokm remainingDeck size');
    }
    ctrl._remainingDeck
      ..clear()
      ..addAll(remRaw.whereType<Map<String, dynamic>>().map(HokmCard.fromJson));

    final trickRaw = (json['currentTrick'] as List<dynamic>?) ?? const [];
    if (trickRaw.length > 4) {
      throw const FormatException('Hokm currentTrick exceeds 4 cards');
    }
    ctrl._currentTrick
      ..clear()
      ..addAll(
        trickRaw.whereType<Map<String, dynamic>>().map(TrickCard.fromJson),
      );

    final lastTrickRaw =
        (json['lastCompletedTrick'] as List<dynamic>?) ?? const [];
    if (lastTrickRaw.length <= 4) {
      ctrl._lastCompletedTrick
        ..clear()
        ..addAll(
          lastTrickRaw
              .whereType<Map<String, dynamic>>()
              .map(TrickCard.fromJson),
        );
    }
    final rawLastWin = (json['lastTrickWinner'] as num?)?.toInt();
    ctrl._lastTrickWinner =
        (rawLastWin != null && rawLastWin >= 0 && rawLastWin <= 3)
            ? rawLastWin
            : null;
    return ctrl;
  }

  static HokmController? tryDecodeJson(String? raw) {
    if (raw == null || raw.trim().isEmpty || raw.length > 32768) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final ctrl = HokmController.fromJson(decoded);
      if (ctrl.phase == HokmPhase.matchOver) return null;
      return ctrl;
    } catch (_) {
      return null;
    }
  }

  final int targetRounds;
  final Random _random;

  final List<List<HokmCard>> _hands = [[], [], [], []];
  final List<HokmCard> _remainingDeck = [];
  final List<TrickCard> _currentTrick = [];
  final List<TrickCard> _lastCompletedTrick = [];

  int _hakemSeat = 0;
  int _currentSeat = 0;
  HokmSuit? _hokmSuit;
  HokmPhase _phase = HokmPhase.choosingHokm;
  int _team0Rounds = 0;
  int _team1Rounds = 0;
  int _team0Tricks = 0;
  int _team1Tricks = 0;
  int? _lastTrickWinner;
  int? _lastRoundWinnerTeam;
  bool _lastRoundWasKot = false;
  int _lastRoundPoints = 0;
  bool _lastPlayWasTrumpCut = false;
  int? _lastTrumpCutSeat;

  int get hakemSeat => _hakemSeat;
  int get currentSeat => _currentSeat;
  HokmSuit? get hokmSuit => _hokmSuit;
  HokmPhase get phase => _phase;
  int get team0Rounds => _team0Rounds;
  int get team1Rounds => _team1Rounds;
  int get team0Tricks => _team0Tricks;
  int get team1Tricks => _team1Tricks;
  int? get lastTrickWinner => _lastTrickWinner;
  int? get lastRoundWinnerTeam => _lastRoundWinnerTeam;
  bool get lastRoundWasKot => _lastRoundWasKot;
  int get lastRoundPoints => _lastRoundPoints;
  bool get lastPlayWasTrumpCut => _lastPlayWasTrumpCut;
  int? get lastTrumpCutSeat => _lastTrumpCutSeat;
  List<TrickCard> get currentTrick => List.unmodifiable(_currentTrick);
  List<TrickCard> get lastCompletedTrick =>
      List.unmodifiable(_lastCompletedTrick);

  static int teamOf(int seat) => seat.isEven ? 0 : 1;

  List<HokmCard> handOf(int seat) => List.unmodifiable(_hands[seat]);
  int cardCountOf(int seat) => _hands[seat].length;

  bool get isMatchOver => _phase == HokmPhase.matchOver;

  int? get matchWinnerTeam {
    if (_team0Rounds >= targetRounds) return 0;
    if (_team1Rounds >= targetRounds) return 1;
    return null;
  }

  List<HokmCard> _buildShuffledDeck() {
    final deck = <HokmCard>[
      for (final suit in HokmSuit.values)
        for (var r = 2; r <= 14; r++) HokmCard(suit: suit, rank: r),
    ];
    deck.shuffle(_random);
    return deck;
  }

  void startNewRound({bool keepHakem = false}) {
    if (!keepHakem && _lastRoundWinnerTeam != null) {
      if (teamOf(_hakemSeat) != _lastRoundWinnerTeam) {
        _hakemSeat = (_hakemSeat + 1) % 4;
      }
    }
    final deck = _buildShuffledDeck();
    for (var s = 0; s < 4; s++) {
      _hands[s] = [];
    }
    _currentTrick.clear();
    _lastCompletedTrick.clear();
    _remainingDeck.clear();
    _hokmSuit = null;
    _team0Tricks = 0;
    _team1Tricks = 0;
    _lastTrickWinner = null;
    _lastPlayWasTrumpCut = false;
    _lastTrumpCutSeat = null;

    var cursor = 0;
    for (var s = 0; s < 4; s++) {
      _hands[s].addAll(deck.sublist(cursor, cursor + 5));
      _sortHand(_hands[s]);
      cursor += 5;
    }
    _remainingDeck.addAll(deck.sublist(cursor));
    _currentSeat = _hakemSeat;
    _phase = HokmPhase.choosingHokm;
  }

  /// Sets the trump suit (Hokm) and deals the remaining 8 cards to each player.
  bool chooseHokm(HokmSuit suit) {
    if (_phase != HokmPhase.choosingHokm) return false;
    _hokmSuit = suit;

    var cursor = 0;
    for (var s = 0; s < 4; s++) {
      final take = min(8, _remainingDeck.length - cursor);
      if (take > 0) {
        _hands[s].addAll(_remainingDeck.sublist(cursor, cursor + take));
        cursor += take;
      }
      _sortHand(_hands[s]);
    }
    _remainingDeck.clear();
    _currentSeat = _hakemSeat;
    _phase = HokmPhase.playing;
    return true;
  }

  void _sortHand(List<HokmCard> hand) {
    hand.sort((a, b) {
      final suitCmp = a.suit.index.compareTo(b.suit.index);
      if (suitCmp != 0) return suitCmp;
      return b.rank.compareTo(a.rank);
    });
  }

  /// Legal cards [seat] is allowed to play right now (must follow lead suit).
  List<HokmCard> legalCardsFor(int seat) {
    if (_phase != HokmPhase.playing || seat != _currentSeat) return const [];
    final hand = _hands[seat];
    if (_currentTrick.isEmpty) return List.unmodifiable(hand);
    final leadSuit = _currentTrick.first.card.suit;
    final matching = hand.where((c) => c.suit == leadSuit).toList();
    return matching.isNotEmpty
        ? List.unmodifiable(matching)
        : List.unmodifiable(hand);
  }

  /// Plays [card] for the current seat. Returns [HokmTrickResult] when the
  /// 4th card completes a trick, otherwise `null`.
  HokmTrickResult? playCard(HokmCard card) {
    if (_phase != HokmPhase.playing) return null;
    final legal = legalCardsFor(_currentSeat);
    if (!legal.contains(card)) return null;

    final actingSeat = _currentSeat;
    final isCut = _currentTrick.isNotEmpty &&
        _hokmSuit != null &&
        _currentTrick.first.card.suit != _hokmSuit &&
        card.suit == _hokmSuit;
    _lastPlayWasTrumpCut = isCut;
    _lastTrumpCutSeat = isCut ? actingSeat : null;

    _hands[actingSeat].remove(card);
    _currentTrick.add(TrickCard(seat: actingSeat, card: card));

    if (_currentTrick.length < 4) {
      _currentSeat = (actingSeat + 1) % 4;
      return null;
    }

    // Complete trick: determine winning seat and archive for "Last Trick" review.
    final trickCards = List<TrickCard>.from(_currentTrick);
    final winnerSeat = resolveTrickWinner(trickCards, _hokmSuit!);
    _lastTrickWinner = winnerSeat;
    _lastCompletedTrick
      ..clear()
      ..addAll(trickCards);
    _currentTrick.clear();

    if (teamOf(winnerSeat) == 0) {
      _team0Tricks++;
    } else {
      _team1Tricks++;
    }

    final winTeam = _team0Tricks >= 7 ? 0 : (_team1Tricks >= 7 ? 1 : null);
    if (winTeam != null) {
      final loserTricks = winTeam == 0 ? _team1Tricks : _team0Tricks;
      final isKot = loserTricks == 0;
      final hakemTeam = teamOf(_hakemSeat);
      final points = isKot ? (hakemTeam != winTeam ? 3 : 2) : 1;

      if (winTeam == 0) {
        _team0Rounds += points;
      } else {
        _team1Rounds += points;
      }
      _lastRoundWinnerTeam = winTeam;
      _lastRoundWasKot = isKot;
      _lastRoundPoints = points;

      _phase = matchWinnerTeam != null
          ? HokmPhase.matchOver
          : HokmPhase.roundOver;
      return HokmTrickResult(
        winnerSeat: winnerSeat,
        cards: trickCards,
        roundFinished: true,
        winningTeam: winTeam,
        pointsAwarded: points,
        isKot: isKot,
      );
    }

    _currentSeat = winnerSeat;
    return HokmTrickResult(
      winnerSeat: winnerSeat,
      cards: trickCards,
      roundFinished: false,
    );
  }

  /// Determines which seat won a 4-card trick given the trump suit [hokm].
  static int resolveTrickWinner(List<TrickCard> trick, HokmSuit hokm) {
    assert(trick.isNotEmpty);
    final leadSuit = trick.first.card.suit;
    var best = trick.first;
    for (var i = 1; i < trick.length; i++) {
      final contender = trick[i];
      if (_beats(contender.card, best.card, leadSuit, hokm)) {
        best = contender;
      }
    }
    return best.seat;
  }

  static bool _beats(
    HokmCard candidate,
    HokmCard currentBest,
    HokmSuit leadSuit,
    HokmSuit hokm,
  ) {
    final cTrump = candidate.suit == hokm;
    final bTrump = currentBest.suit == hokm;
    if (cTrump && !bTrump) return true;
    if (!cTrump && bTrump) return false;
    if (cTrump && bTrump) return candidate.rank > currentBest.rank;
    if (candidate.suit == leadSuit && currentBest.suit == leadSuit) {
      return candidate.rank > currentBest.rank;
    }
    if (candidate.suit == leadSuit && currentBest.suit != leadSuit) {
      return true;
    }
    return false;
  }

  void resetMatch() {
    _team0Rounds = 0;
    _team1Rounds = 0;
    _lastRoundWinnerTeam = null;
    _lastRoundWasKot = false;
    _lastRoundPoints = 0;
    _hakemSeat = _random.nextInt(4);
    startNewRound(keepHakem: true);
  }

  Map<String, dynamic> toJson() => {
        'targetRounds': targetRounds,
        'hakemSeat': _hakemSeat,
        'currentSeat': _currentSeat,
        if (_hokmSuit != null) 'hokmSuit': _hokmSuit!.name,
        'phase': _phase.name,
        'team0Rounds': _team0Rounds,
        'team1Rounds': _team1Rounds,
        'team0Tricks': _team0Tricks,
        'team1Tricks': _team1Tricks,
        'hands': [
          for (var i = 0; i < 4; i++)
            _hands[i].map((c) => c.toJson()).toList(),
        ],
        'remainingDeck': _remainingDeck.map((c) => c.toJson()).toList(),
        'currentTrick': _currentTrick.map((t) => t.toJson()).toList(),
        if (_lastCompletedTrick.isNotEmpty)
          'lastCompletedTrick':
              _lastCompletedTrick.map((t) => t.toJson()).toList(),
        if (_lastTrickWinner != null) 'lastTrickWinner': _lastTrickWinner,
      };

  String encodeJson() => jsonEncode(toJson());
}

/// Smart pure-Dart heuristic AI for Persian Hokm.
class HokmAi {
  const HokmAi._();

  /// Picks the strongest suit from Hakem's initial 5 cards.
  static HokmSuit chooseHokmSuit(List<HokmCard> fiveCards) {
    final scores = <HokmSuit, double>{
      for (final s in HokmSuit.values) s: 0.0,
    };
    for (final c in fiveCards) {
      scores[c.suit] = (scores[c.suit] ?? 0) + 1.4 + (c.rank / 10.0);
    }
    HokmSuit best = HokmSuit.spades;
    double bestScore = -1;
    for (final entry in scores.entries) {
      if (entry.value > bestScore) {
        bestScore = entry.value;
        best = entry.key;
      }
    }
    return best;
  }

  /// Picks the best legal card for the current AI seat.
  static HokmCard chooseCard(HokmController game) {
    final seat = game.currentSeat;
    final legal = game.legalCardsFor(seat);
    assert(legal.isNotEmpty);
    if (legal.length == 1) return legal.first;

    final hokm = game.hokmSuit!;
    final trick = game.currentTrick;

    if (trick.isEmpty) {
      final nonTrump = legal.where((c) => c.suit != hokm).toList();
      if (nonTrump.isNotEmpty) {
        nonTrump.sort((a, b) => b.rank.compareTo(a.rank));
        if (nonTrump.first.rank >= 13) return nonTrump.first;
        return nonTrump.last;
      }
      final sorted = List<HokmCard>.from(legal)
        ..sort((a, b) => b.rank.compareTo(a.rank));
      return sorted.first;
    }

    final currentWinner = HokmController.resolveTrickWinner(trick, hokm);
    final partnerWinning =
        HokmController.teamOf(currentWinner) == HokmController.teamOf(seat);
    final leadSuit = trick.first.card.suit;

    if (partnerWinning) {
      final sorted = List<HokmCard>.from(legal)
        ..sort((a, b) {
          final at = a.suit == hokm ? 1 : 0;
          final bt = b.suit == hokm ? 1 : 0;
          if (at != bt) return at.compareTo(bt);
          return a.rank.compareTo(b.rank);
        });
      return sorted.first;
    }

    final winners = legal.where((c) {
      final sim = [...trick, TrickCard(seat: seat, card: c)];
      return HokmController.resolveTrickWinner(sim, hokm) == seat;
    }).toList();

    if (winners.isNotEmpty) {
      winners.sort((a, b) {
        final at = a.suit == hokm && leadSuit != hokm ? 1 : 0;
        final bt = b.suit == hokm && leadSuit != hokm ? 1 : 0;
        if (at != bt) return at.compareTo(bt);
        return a.rank.compareTo(b.rank);
      });
      return winners.first;
    }

    final sorted = List<HokmCard>.from(legal)
      ..sort((a, b) {
        final at = a.suit == hokm ? 1 : 0;
        final bt = b.suit == hokm ? 1 : 0;
        if (at != bt) return at.compareTo(bt);
        return a.rank.compareTo(b.rank);
      });
    return sorted.first;
  }
}
