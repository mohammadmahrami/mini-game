import 'dart:convert';

import '../storage/prefs_service.dart';

/// Single-game offline counters.
class GameStatsEntry {
  const GameStatsEntry({
    this.played = 0,
    this.wins = 0,
  });

  factory GameStatsEntry.fromJson(Map<String, dynamic> json) {
    final played = ((json['played'] as num?)?.toInt() ?? 0).clamp(0, 1000000);
    final wins = ((json['wins'] as num?)?.toInt() ?? 0).clamp(0, played);
    return GameStatsEntry(
      played: played,
      wins: wins,
    );
  }

  final int played;
  final int wins;

  GameStatsEntry increment({required bool won}) => GameStatsEntry(
        played: played + 1,
        wins: wins + (won ? 1 : 0),
      );

  Map<String, dynamic> toJson() => {
        'played': played,
        'wins': wins,
      };
}

/// Offline match & win counters across all 3 Mini Game modules.
class LocalStatsSnapshot {
  const LocalStatsSnapshot({
    this.entries = const {},
  });

  factory LocalStatsSnapshot.fromJson(Map<String, dynamic> json) {
    final map = <String, GameStatsEntry>{};
    for (final entry in json.entries.take(32)) {
      if (entry.key.length <= 40 && entry.value is Map<String, dynamic>) {
        // Normalize legacy `ludo_mench` ID into `mensch`.
        final key = entry.key == 'ludo_mench' ? 'mensch' : entry.key;
        final parsed =
            GameStatsEntry.fromJson(entry.value as Map<String, dynamic>);
        final existing = map[key];
        map[key] = existing == null
            ? parsed
            : GameStatsEntry(
                played: existing.played + parsed.played,
                wins: existing.wins + parsed.wins,
              );
      }
    }
    return LocalStatsSnapshot(entries: map);
  }

  static LocalStatsSnapshot tryDecode(String? raw) {
    if (raw == null || raw.trim().isEmpty || raw.length > 16384) {
      return const LocalStatsSnapshot();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return LocalStatsSnapshot.fromJson(decoded);
      }
    } catch (_) {}
    return const LocalStatsSnapshot();
  }

  final Map<String, GameStatsEntry> entries;

  GameStatsEntry entryFor(String gameId) {
    final normalized = gameId == 'ludo_mench' ? 'mensch' : gameId;
    return entries[normalized] ?? const GameStatsEntry();
  }

  int get totalPlayed =>
      entries.values.fold<int>(0, (sum, e) => sum + e.played);

  int get totalWins => entries.values.fold<int>(0, (sum, e) => sum + e.wins);

  LocalStatsSnapshot record(String gameId, {required bool won}) {
    final normalized = gameId == 'ludo_mench' ? 'mensch' : gameId;
    final next = Map<String, GameStatsEntry>.from(entries);
    next[normalized] = (next[normalized] ?? const GameStatsEntry()).increment(
      won: won,
    );
    return LocalStatsSnapshot(entries: next);
  }

  Map<String, dynamic> toJson() => {
        for (final e in entries.entries) e.key: e.value.toJson(),
      };

  String encodeJson() => jsonEncode(toJson());
}

/// Lightweight offline statistics service backed by [PrefsService].
class StatsService {
  StatsService._();

  static final StatsService instance = StatsService._();

  LocalStatsSnapshot _cached = const LocalStatsSnapshot();
  LocalStatsSnapshot get cached => _cached;

  Future<LocalStatsSnapshot> load() async {
    final raw = await PrefsService.instance.loadLocalStatsJson();
    _cached = LocalStatsSnapshot.tryDecode(raw);
    return _cached;
  }

  Future<LocalStatsSnapshot> recordGame(
    String gameId, {
    required bool won,
  }) async {
    final current = await load();
    final updated = current.record(gameId, won: won);
    _cached = updated;
    await PrefsService.instance.saveLocalStatsJson(updated.encodeJson());
    return updated;
  }

  Future<void> resetAll() async {
    _cached = const LocalStatsSnapshot();
    await PrefsService.instance.clearLocalStats();
  }
}
