import '../../engine/engine.dart';
import '../board_theme.dart';
import 'prefs_backend_io.dart'
    if (dart.library.js_interop) 'prefs_backend_web.dart' as backend;

/// Saved match setup preferences (player names, target score, and board theme).
class MatchPreferences {
  const MatchPreferences({
    required this.whiteName,
    required this.blackName,
    required this.targetScore,
    required this.themeId,
  });

  final String whiteName;
  final String blackName;
  final int targetScore;
  final BoardThemeId themeId;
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

  Future<MatchPreferences> loadMatchPreferences() async {
    final whiteRaw = await backend.readPrefString(_keyWhiteName);
    final blackRaw = await backend.readPrefString(_keyBlackName);
    final targetRaw = await backend.readPrefString(_keyTargetScore);
    final themeRaw = await backend.readPrefString(_keyThemeId);

    final whiteName = (whiteRaw != null && whiteRaw.trim().isNotEmpty)
        ? whiteRaw.trim()
        : MatchController.defaultWhiteName;
    final blackName = (blackRaw != null && blackRaw.trim().isNotEmpty)
        ? blackRaw.trim()
        : MatchController.defaultBlackName;
    final parsedTarget = int.tryParse(targetRaw ?? '');
    final targetScore = (parsedTarget != null &&
            MatchController.availableTargets.contains(parsedTarget))
        ? parsedTarget
        : 5;
    final themeId = BoardThemeId.fromStorageKey(themeRaw);

    return MatchPreferences(
      whiteName: whiteName,
      blackName: blackName,
      targetScore: targetScore,
      themeId: themeId,
    );
  }

  Future<void> saveMatchPreferences({
    required String whiteName,
    required String blackName,
    required int targetScore,
    BoardThemeId? themeId,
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
    await Future.wait(tasks);
  }

  Future<void> saveTheme(BoardThemeId themeId) =>
      backend.writePrefString(_keyThemeId, themeId.storageKey);
}
