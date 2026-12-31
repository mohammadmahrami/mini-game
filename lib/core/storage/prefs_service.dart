import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../games/takht_e_jamshid/engine/engine.dart';
import '../l10n/app_l10n.dart';
import '../theme/app_theme.dart';
import '../theme/board_theme.dart';
import 'prefs_backend_io.dart'
    if (dart.library.js_interop) 'prefs_backend_web.dart' as backend;

/// Saved match setup preferences (player names, target score, board theme,
/// mute state, tabletop mode, AI mode, dice color, and global app appearance).
class MatchPreferences {
  const MatchPreferences({
    required this.whiteName,
    required this.blackName,
    required this.targetScore,
    required this.themeId,
    required this.isMuted,
    this.tabletopMode = false,
    this.vsAi = false,
    this.aiDifficulty = AiDifficulty.medium,
    this.diceColorId = DiceColorId.classic,
    this.appThemeMode = ThemeMode.system,
    this.appAccentId = AppAccentId.royalGold,
    this.amoledDark = false,
    this.appLocale = AppLocale.fa,
    this.hapticsEnabled = true,
    this.autoMoveSingle = false,
  });

  final String whiteName;
  final String blackName;
  final int targetScore;
  final BoardThemeId themeId;
  final bool isMuted;
  final bool tabletopMode;
  final bool vsAi;
  final AiDifficulty aiDifficulty;
  final DiceColorId diceColorId;
  final ThemeMode appThemeMode;
  final AppAccentId appAccentId;
  final bool amoledDark;
  final AppLocale appLocale;
  final bool hapticsEnabled;
  final bool autoMoveSingle;
}

/// Snapshot of an unfinished match persisted so players can resume seamlessly.
class SavedGameSession {
  const SavedGameSession({
    required this.game,
    required this.match,
    this.vsAi = false,
    this.aiDifficulty = AiDifficulty.medium,
  });

  final BackgammonGameController game;
  final MatchController match;
  final bool vsAi;
  final AiDifficulty aiDifficulty;
}

/// Zero-dependency persistence service backed by SharedPreferences on Android
/// and localStorage on Web.
class PrefsService {
  PrefsService._();

  static final PrefsService instance = PrefsService._();

  static const _keyWhiteName = 'white_name';
  static const _keyBlackName = 'black_name';
  static const _keyTargetScore = 'target_score';
  static const _keyThemeId = 'theme_id';
  static const _keyIsMuted = 'is_muted';
  static const _keyTabletopMode = 'tabletop_mode';
  static const _keyVsAi = 'vs_ai';
  static const _keyAiDifficulty = 'ai_difficulty';
  static const _keyDiceColor = 'dice_color';
  static const _keyAppThemeMode = 'app_theme_mode';
  static const _keyAppAccentId = 'app_accent_id';
  static const _keyAmoledDark = 'app_amoled_dark';
  static const _keyAppLocale = 'app_locale';
  static const _keyHapticsEnabled = 'haptics_enabled';
  static const _keyAutoMoveSingle = 'backgammon_auto_move_single';
  static const _keyLocalStats = 'local_stats_v1';
  static const _keyLastUpdateCheckMs = 'last_update_check_ms';
  static const _keySavedGame = 'saved_game_v1';
  static const _keySavedSnakesGame = 'saved_snakes_game_v1';
  static const _keySavedMenschGame = 'saved_mensch_game_v1';
  static const _keySavedConnectFourGame = 'saved_connect_four_game_v1';
  static const _keySavedOthelloGame = 'saved_othello_game_v1';
  static const _keySavedChessGame = 'saved_chess_game_v1';
  static const _keySavedHokmGame = 'saved_hokm_game_v1';
  static const _keySaved2048Game = 'saved_2048_game_v1';
  static const _keyBest2048Score = 'best_2048_score_v1';
  static const _keyFavoriteGameIds = 'favorite_game_ids_v1';
  static const _keyChessPieceStyle = 'chess_piece_style_v1';
  static const _keyChessPieceColor = 'chess_piece_color_v1';
  static const _keyChessBoardTheme = 'chess_board_theme_v1';
  static const _keyAnnouncementsCache = 'announcements_cache_v1';
  static const _keyReadAnnouncementIds = 'read_announcement_ids_v1';
  static const _keyLastSeenVersion = 'last_seen_version_v1';

  Future<MatchPreferences> loadMatchPreferences() async {
    final values = await Future.wait<String?>([
      backend.readPrefString(_keyWhiteName),
      backend.readPrefString(_keyBlackName),
      backend.readPrefString(_keyTargetScore),
      backend.readPrefString(_keyThemeId),
      backend.readPrefString(_keyIsMuted),
      backend.readPrefString(_keyTabletopMode),
      backend.readPrefString(_keyVsAi),
      backend.readPrefString(_keyAiDifficulty),
      backend.readPrefString(_keyDiceColor),
      backend.readPrefString(_keyAppThemeMode),
      backend.readPrefString(_keyAppAccentId),
      backend.readPrefString(_keyAmoledDark),
      backend.readPrefString(_keyAppLocale),
      backend.readPrefString(_keyHapticsEnabled),
      backend.readPrefString(_keyAutoMoveSingle),
    ]);
    final whiteRaw = values[0];
    final blackRaw = values[1];
    final targetRaw = values[2];
    final themeRaw = values[3];
    final mutedRaw = values[4];
    final tabletopRaw = values[5];
    final vsAiRaw = values[6];
    final aiDifficultyRaw = values[7];
    final diceColorRaw = values[8];
    final appThemeModeRaw = values[9];
    final appAccentIdRaw = values[10];
    final amoledDarkRaw = values[11];
    final appLocaleRaw = values[12];
    final hapticsRaw = values[13];
    final autoMoveSingleRaw = values[14];

    final whiteName = (whiteRaw != null && whiteRaw.trim().isNotEmpty)
        ? (whiteRaw.trim().length <= 40
            ? whiteRaw.trim()
            : whiteRaw.trim().substring(0, 40))
        : MatchController.defaultWhiteName;
    final blackName = (blackRaw != null && blackRaw.trim().isNotEmpty)
        ? (blackRaw.trim().length <= 40
            ? blackRaw.trim()
            : blackRaw.trim().substring(0, 40))
        : MatchController.defaultBlackName;
    final parsedTarget = int.tryParse(targetRaw ?? '');
    final targetScore = (parsedTarget != null &&
            MatchController.availableTargets.contains(parsedTarget))
        ? parsedTarget
        : 5;
    final themeId = BoardThemeId.fromStorageKey(themeRaw);
    final isMuted = mutedRaw == 'true';
    final tabletopMode = tabletopRaw == 'true';
    final vsAi = vsAiRaw == 'true';
    final aiDifficulty = AiDifficulty.fromStorageKey(aiDifficultyRaw);
    final diceColorId = DiceColorId.fromStorageKey(diceColorRaw);
    final appThemeMode = themeModeFromStorageKey(appThemeModeRaw);
    final appAccentId = appAccentIdRaw == null
        ? AppAccentId.liquidBlue
        : AppAccentId.fromStorageKey(appAccentIdRaw);
    final amoledDark = amoledDarkRaw == 'true';
    final appLocale = AppLocale.fromStorageKey(appLocaleRaw);
    final hapticsEnabled = hapticsRaw != 'false';
    final autoMoveSingle = autoMoveSingleRaw == 'true';

    return MatchPreferences(
      whiteName: whiteName,
      blackName: blackName,
      targetScore: targetScore,
      themeId: themeId,
      isMuted: isMuted,
      tabletopMode: tabletopMode,
      vsAi: vsAi,
      aiDifficulty: aiDifficulty,
      diceColorId: diceColorId,
      appThemeMode: appThemeMode,
      appAccentId: appAccentId,
      amoledDark: amoledDark,
      appLocale: appLocale,
      hapticsEnabled: hapticsEnabled,
      autoMoveSingle: autoMoveSingle,
    );
  }

  Future<void> saveMatchPreferences({
    required String whiteName,
    required String blackName,
    required int targetScore,
    BoardThemeId? themeId,
    bool? tabletopMode,
    bool? vsAi,
    AiDifficulty? aiDifficulty,
  }) async {
    final cleanWhite = whiteName.trim().isEmpty
        ? MatchController.defaultWhiteName
        : whiteName.trim();
    final cleanBlack = blackName.trim().isEmpty
        ? MatchController.defaultBlackName
        : blackName.trim();
    final tasks = <Future<void>>[
      backend.writePrefString(_keyWhiteName, cleanWhite),
      backend.writePrefString(_keyBlackName, cleanBlack),
      backend.writePrefString(_keyTargetScore, targetScore.toString()),
    ];
    if (themeId != null) {
      tasks.add(backend.writePrefString(_keyThemeId, themeId.storageKey));
    }
    if (tabletopMode != null) {
      tasks.add(
        backend.writePrefString(
          _keyTabletopMode,
          tabletopMode ? 'true' : 'false',
        ),
      );
    }
    if (vsAi != null) {
      tasks.add(backend.writePrefString(_keyVsAi, vsAi ? 'true' : 'false'));
    }
    if (aiDifficulty != null) {
      tasks.add(
        backend.writePrefString(_keyAiDifficulty, aiDifficulty.storageKey),
      );
    }
    await Future.wait(tasks);
  }

  Future<void> saveTheme(BoardThemeId themeId) =>
      backend.writePrefString(_keyThemeId, themeId.storageKey);

  Future<bool> loadIsMuted() async {
    final raw = await backend.readPrefString(_keyIsMuted);
    return raw == 'true';
  }

  Future<void> saveIsMuted(bool muted) =>
      backend.writePrefString(_keyIsMuted, muted ? 'true' : 'false');

  Future<bool> loadTabletopMode() async {
    final raw = await backend.readPrefString(_keyTabletopMode);
    return raw == 'true';
  }

  Future<void> saveTabletopMode(bool enabled) =>
      backend.writePrefString(_keyTabletopMode, enabled ? 'true' : 'false');

  Future<DiceColorId> loadDiceColor() async {
    final raw = await backend.readPrefString(_keyDiceColor);
    return DiceColorId.fromStorageKey(raw);
  }

  Future<void> saveDiceColor(DiceColorId colorId) =>
      backend.writePrefString(_keyDiceColor, colorId.storageKey);

  Future<ThemeMode> loadAppThemeMode() async {
    final raw = await backend.readPrefString(_keyAppThemeMode);
    return themeModeFromStorageKey(raw);
  }

  Future<void> saveAppThemeMode(ThemeMode mode) =>
      backend.writePrefString(_keyAppThemeMode, themeModeToStorageKey(mode));

  Future<AppAccentId> loadAppAccentId() async {
    final raw = await backend.readPrefString(_keyAppAccentId);
    if (raw == null) return AppAccentId.liquidBlue;
    return AppAccentId.fromStorageKey(raw);
  }

  Future<void> saveAppAccentId(AppAccentId accentId) =>
      backend.writePrefString(_keyAppAccentId, accentId.storageKey);

  Future<bool> loadAmoledDark() async {
    final raw = await backend.readPrefString(_keyAmoledDark);
    return raw == 'true';
  }

  Future<void> saveAmoledDark(bool enabled) =>
      backend.writePrefString(_keyAmoledDark, enabled ? 'true' : 'false');

  Future<AppLocale> loadAppLocale() async {
    final raw = await backend.readPrefString(_keyAppLocale);
    return AppLocale.fromStorageKey(raw);
  }

  Future<void> saveAppLocale(AppLocale locale) =>
      backend.writePrefString(_keyAppLocale, locale.storageKey);

  Future<bool> loadHapticsEnabled() async {
    final raw = await backend.readPrefString(_keyHapticsEnabled);
    return raw != 'false';
  }

  Future<void> saveHapticsEnabled(bool enabled) =>
      backend.writePrefString(_keyHapticsEnabled, enabled ? 'true' : 'false');

  Future<bool> loadAutoMoveSingle() async {
    final raw = await backend.readPrefString(_keyAutoMoveSingle);
    return raw == 'true';
  }

  Future<void> saveAutoMoveSingle(bool enabled) =>
      backend.writePrefString(_keyAutoMoveSingle, enabled ? 'true' : 'false');

  Future<String?> loadLocalStatsJson() async {
    final raw = await backend.readPrefString(_keyLocalStats);
    return (raw != null && raw.trim().isNotEmpty) ? raw : null;
  }

  Future<void> saveLocalStatsJson(String json) =>
      backend.writePrefString(_keyLocalStats, json);

  Future<void> clearLocalStats() =>
      backend.writePrefString(_keyLocalStats, '');

  Future<int> loadLastUpdateCheckMs() async {
    final raw = await backend.readPrefString(_keyLastUpdateCheckMs);
    return int.tryParse(raw ?? '') ?? 0;
  }

  Future<void> saveLastUpdateCheckMs(int epochMs) =>
      backend.writePrefString(_keyLastUpdateCheckMs, epochMs.toString());

  /// Persists the current in-progress game & match state as compact JSON.
  Future<void> saveGameSession(
    BackgammonGameController game,
    MatchController match, {
    bool vsAi = false,
    AiDifficulty aiDifficulty = AiDifficulty.medium,
  }) async {
    if (match.isMatchOver) {
      await clearSavedGameSession();
      return;
    }
    final payload = jsonEncode({
      'game': game.toJson(),
      'match': match.toJson(),
      'vsAi': vsAi,
      'aiDifficulty': aiDifficulty.storageKey,
    });
    await backend.writePrefString(_keySavedGame, payload);
  }

  /// Restores the last saved unfinished game session, or `null` if none exists.
  Future<SavedGameSession?> loadGameSession() async {
    final raw = await backend.readPrefString(_keySavedGame);
    if (raw == null || raw.trim().isEmpty || raw.length > 65536) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final gameJson = decoded['game'];
      final matchJson = decoded['match'];
      if (gameJson is! Map<String, dynamic> ||
          matchJson is! Map<String, dynamic>) {
        return null;
      }
      final game = BackgammonGameController.fromJson(gameJson);
      final match = MatchController.fromJson(matchJson);
      if (match.isMatchOver) return null;
      final vsAi = (decoded['vsAi'] as bool?) ?? false;
      final aiDifficulty =
          AiDifficulty.fromStorageKey(decoded['aiDifficulty'] as String?);
      return SavedGameSession(
        game: game,
        match: match,
        vsAi: vsAi,
        aiDifficulty: aiDifficulty,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSavedGameSession() =>
      backend.writePrefString(_keySavedGame, '');

  Future<void> saveSnakesSessionJson(String json) =>
      backend.writePrefString(_keySavedSnakesGame, json);

  Future<String?> loadSnakesSessionJson() async {
    final raw = await backend.readPrefString(_keySavedSnakesGame);
    return (raw != null && raw.trim().isNotEmpty) ? raw : null;
  }

  Future<void> clearSnakesSession() =>
      backend.writePrefString(_keySavedSnakesGame, '');

  Future<void> saveMenschSessionJson(String json) =>
      backend.writePrefString(_keySavedMenschGame, json);

  Future<String?> loadMenschSessionJson() async {
    final raw = await backend.readPrefString(_keySavedMenschGame);
    return (raw != null && raw.trim().isNotEmpty) ? raw : null;
  }

  Future<void> clearMenschSession() =>
      backend.writePrefString(_keySavedMenschGame, '');

  Future<void> saveConnectFourSessionJson(String json) =>
      backend.writePrefString(_keySavedConnectFourGame, json);

  Future<String?> loadConnectFourSessionJson() async {
    final raw = await backend.readPrefString(_keySavedConnectFourGame);
    return (raw != null && raw.trim().isNotEmpty) ? raw : null;
  }

  Future<void> clearConnectFourSession() =>
      backend.writePrefString(_keySavedConnectFourGame, '');

  Future<void> saveOthelloSessionJson(String json) =>
      backend.writePrefString(_keySavedOthelloGame, json);

  Future<String?> loadOthelloSessionJson() async {
    final raw = await backend.readPrefString(_keySavedOthelloGame);
    return (raw != null && raw.trim().isNotEmpty) ? raw : null;
  }

  Future<void> clearOthelloSession() =>
      backend.writePrefString(_keySavedOthelloGame, '');

  Future<void> saveChessSessionJson(String json) =>
      backend.writePrefString(_keySavedChessGame, json);

  Future<String?> loadChessSessionJson() async {
    final raw = await backend.readPrefString(_keySavedChessGame);
    return (raw != null && raw.trim().isNotEmpty) ? raw : null;
  }

  Future<void> clearChessSession() =>
      backend.writePrefString(_keySavedChessGame, '');

  Future<void> saveHokmSessionJson(String json) =>
      backend.writePrefString(_keySavedHokmGame, json);

  Future<String?> loadHokmSessionJson() async {
    final raw = await backend.readPrefString(_keySavedHokmGame);
    return (raw != null && raw.trim().isNotEmpty) ? raw : null;
  }

  Future<void> clearHokmSession() =>
      backend.writePrefString(_keySavedHokmGame, '');

  Future<void> save2048SessionJson(String json) =>
      backend.writePrefString(_keySaved2048Game, json);

  Future<String?> load2048SessionJson() async {
    final raw = await backend.readPrefString(_keySaved2048Game);
    return (raw != null && raw.trim().isNotEmpty) ? raw : null;
  }

  Future<void> clear2048Session() =>
      backend.writePrefString(_keySaved2048Game, '');

  Future<int> load2048BestScore() async {
    final raw = await backend.readPrefString(_keyBest2048Score);
    return (int.tryParse(raw ?? '') ?? 0).clamp(0, 100000000);
  }

  Future<void> save2048BestScore(int score) =>
      backend.writePrefString(_keyBest2048Score, score.clamp(0, 100000000).toString());

  static final RegExp _safeIdPattern = RegExp(r'^[a-z0-9_]{1,40}$');

  Future<Set<String>> loadFavoriteGameIds() async {
    final raw = await backend.readPrefString(_keyFavoriteGameIds);
    if (raw == null || raw.trim().isEmpty || raw.length > 2048) {
      return <String>{};
    }
    return raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => _safeIdPattern.hasMatch(e))
        .take(32)
        .toSet();
  }

  Future<void> saveFavoriteGameIds(Set<String> ids) => backend.writePrefString(
        _keyFavoriteGameIds,
        ids.where((e) => _safeIdPattern.hasMatch(e)).take(32).join(','),
      );

  /// Exports stats, favorites, and key preferences as a portable JSON string.
  Future<String> exportBackupJson() async {
    final statsRaw = await loadLocalStatsJson() ?? '{}';
    Map<String, dynamic> safeStats;
    try {
      final decoded = jsonDecode(statsRaw);
      safeStats = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      safeStats = <String, dynamic>{};
    }
    final favs = (await loadFavoriteGameIds()).toList();
    final best2048 = await load2048BestScore();
    final locale = await loadAppLocale();
    return jsonEncode({
      'schema': 'mini-game-backup-v1',
      'stats': safeStats,
      'favorites': favs,
      'best2048': best2048,
      'locale': locale.storageKey,
    });
  }

  /// Restores stats, favorites, and 2048 best score from a backup JSON string.
  Future<bool> importBackupJson(String raw) async {
    if (raw.trim().isEmpty || raw.length > 65536) return false;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return false;
      if (decoded['stats'] is Map<String, dynamic>) {
        final rawStats = decoded['stats'] as Map<String, dynamic>;
        final sanitized = <String, Map<String, int>>{};
        for (final entry in rawStats.entries.take(32)) {
          if (_safeIdPattern.hasMatch(entry.key) &&
              entry.value is Map<String, dynamic>) {
            final m = entry.value as Map<String, dynamic>;
            final p = ((m['played'] as num?)?.toInt() ?? 0).clamp(0, 1000000);
            final w = ((m['wins'] as num?)?.toInt() ?? 0).clamp(0, p);
            sanitized[entry.key] = {'played': p, 'wins': w};
          }
        }
        await saveLocalStatsJson(jsonEncode(sanitized));
      }
      if (decoded['favorites'] is List) {
        final favs = (decoded['favorites'] as List)
            .map((e) => e.toString().trim())
            .where((e) => _safeIdPattern.hasMatch(e))
            .take(32)
            .toSet();
        await saveFavoriteGameIds(favs);
      }
      if (decoded['best2048'] is num) {
        final best = (decoded['best2048'] as num).toInt().clamp(0, 100000000);
        await save2048BestScore(best);
      }
      if (decoded['locale'] is String) {
        await saveAppLocale(
          AppLocale.fromStorageKey(decoded['locale'] as String),
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String?> loadChessPieceStyleKey() =>
      backend.readPrefString(_keyChessPieceStyle);

  Future<void> saveChessPieceStyleKey(String key) =>
      backend.writePrefString(_keyChessPieceStyle, key);

  Future<String?> loadChessPieceColorKey() =>
      backend.readPrefString(_keyChessPieceColor);

  Future<void> saveChessPieceColorKey(String key) =>
      backend.writePrefString(_keyChessPieceColor, key);

  Future<String?> loadChessBoardThemeKey() =>
      backend.readPrefString(_keyChessBoardTheme);

  Future<void> saveChessBoardThemeKey(String key) =>
      backend.writePrefString(_keyChessBoardTheme, key);

  Future<String?> loadAnnouncementsCacheJson() =>
      backend.readPrefString(_keyAnnouncementsCache);

  Future<void> saveAnnouncementsCacheJson(String json) =>
      backend.writePrefString(_keyAnnouncementsCache, json);

  Future<Set<String>> loadReadAnnouncementIds() async {
    final raw = await backend.readPrefString(_keyReadAnnouncementIds);
    if (raw == null || raw.trim().isEmpty || raw.length > 8192) {
      return <String>{};
    }
    return raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && e.length <= 80)
        .take(200)
        .toSet();
  }

  Future<void> saveReadAnnouncementIds(Set<String> ids) =>
      backend.writePrefString(_keyReadAnnouncementIds, ids.join(','));

  Future<String?> loadLastSeenVersion() =>
      backend.readPrefString(_keyLastSeenVersion);

  Future<void> saveLastSeenVersion(String version) =>
      backend.writePrefString(_keyLastSeenVersion, version);
}
