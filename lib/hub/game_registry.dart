import 'package:material_ui/material_ui.dart';

import '../games/chess/ui/chess_screen.dart';
import '../games/connect_four/ui/connect_four_screen.dart';
import '../games/mensch/ui/mensch_screen.dart';
import '../games/othello/ui/othello_screen.dart';
import '../games/snakes_and_ladders/ui/snakes_screen.dart';
import '../games/takht_e_jamshid/ui/screens/home_screen.dart';

/// Preferred screen orientation for a registered mini-game's entry lobby.
enum GameOrientation {
  portrait,
  landscape,
}

/// Metadata and launch entry for a game registered inside the Mini Game Hub.
class GameEntry {
  const GameEntry({
    required this.id,
    required this.titleFa,
    required this.subtitleFa,
    required this.icon,
    required this.orientation,
    required this.isAvailable,
    required this.accentColor,
    this.badgeLabel,
    this.builder,
  });

  final String id;
  final String titleFa;
  final String subtitleFa;
  final IconData icon;
  final GameOrientation orientation;
  final bool isAvailable;
  final Color accentColor;
  final String? badgeLabel;
  final WidgetBuilder? builder;
}

/// Central registry of all 6 offline games in Mini Game v2.0.0.
class GameRegistry {
  const GameRegistry._();

  static final List<GameEntry> games = List.unmodifiable([
    GameEntry(
      id: 'takht_e_jamshid',
      titleFa: 'تخت جمشید',
      subtitleFa: 'تخته‌نرد ایرانی • دونفره و هوش مصنوعی',
      icon: Icons.casino_rounded,
      orientation: GameOrientation.portrait,
      isAvailable: true,
      accentColor: const Color(0xFFD9A648),
      badgeLabel: 'آماده بازی',
      builder: (_) => const HomeScreen(),
    ),
    GameEntry(
      id: 'chess',
      titleFa: 'شطرنج',
      subtitleFa: 'قوانین کامل • دونفره و هوش مصنوعی (Isolate)',
      icon: Icons.castle_rounded,
      orientation: GameOrientation.portrait,
      isAvailable: true,
      accentColor: const Color(0xFF9C6ADE),
      badgeLabel: 'جدید',
      builder: (_) => const ChessEntryScreen(),
    ),
    GameEntry(
      id: 'snakes_and_ladders',
      titleFa: 'مار و پله',
      subtitleFa: 'کلاسیک 10x10 • 2 تا 4 نفره و هوش مصنوعی',
      icon: Icons.stairs_rounded,
      orientation: GameOrientation.portrait,
      isAvailable: true,
      accentColor: const Color(0xFF289691),
      badgeLabel: 'آماده بازی',
      builder: (_) => const SnakesEntryScreen(),
    ),
    GameEntry(
      id: 'mensch',
      titleFa: 'منچ',
      subtitleFa: 'چهارنفره آفلاین با هوش مصنوعی و خانه‌های امن',
      icon: Icons.grid_view_rounded,
      orientation: GameOrientation.portrait,
      isAvailable: true,
      accentColor: const Color(0xFF428AE0),
      badgeLabel: 'آماده بازی',
      builder: (_) => const MenschEntryScreen(),
    ),
    GameEntry(
      id: 'connect_four',
      titleFa: 'چهار در یک',
      subtitleFa: 'دونفره و هوش مصنوعی (Minimax)',
      icon: Icons.view_column_rounded,
      orientation: GameOrientation.portrait,
      isAvailable: true,
      accentColor: const Color(0xFFE53935),
      badgeLabel: 'آماده بازی',
      builder: (_) => const ConnectFourEntryScreen(),
    ),
    GameEntry(
      id: 'othello',
      titleFa: 'اتللو',
      subtitleFa: 'صفحه 8x8 • دونفره و هوش مصنوعی',
      icon: Icons.contrast_rounded,
      orientation: GameOrientation.portrait,
      isAvailable: true,
      accentColor: const Color(0xFF10B981),
      badgeLabel: 'آماده بازی',
      builder: (_) => const OthelloEntryScreen(),
    ),
  ]);

  static List<GameEntry> get availableGames =>
      games.where((g) => g.isAvailable).toList(growable: false);

  static List<GameEntry> get upcomingGames =>
      games.where((g) => !g.isAvailable).toList(growable: false);

  /// Finds a registered game by ID, normalizing legacy `'ludo_mench'` to `'mensch'`.
  static GameEntry? findById(String id) {
    final normalized = id == 'ludo_mench' ? 'mensch' : id;
    for (final g in games) {
      if (g.id == normalized) return g;
    }
    return null;
  }
}
