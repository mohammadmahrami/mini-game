import 'package:material_ui/material_ui.dart';

import '../games/chess/ui/chess_screen.dart';
import '../games/connect_four/ui/connect_four_screen.dart';
import '../games/game_2048/ui/game_2048_screen.dart';
import '../games/hokm/ui/hokm_screen.dart';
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

/// Central registry of all 8 offline games in Mini Game v2.2.0.
class GameRegistry {
  const GameRegistry._();

  static final List<GameEntry> games = List.unmodifiable([
    GameEntry(
      id: 'hokm',
      titleFa: 'حکم',
      subtitleFa: 'بازی کارتی اصیل ایرانی',
      icon: Icons.style_rounded,
      orientation: GameOrientation.portrait,
      isAvailable: true,
      accentColor: const Color(0xFF10B981),
      badgeLabel: 'جدید',
      builder: (_) => const HokmEntryScreen(),
    ),
    GameEntry(
      id: 'takht_e_jamshid',
      titleFa: 'تخت جمشید',
      subtitleFa: 'تخته‌نرد ایرانی',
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
      subtitleFa: 'قوانین کامل و هوش مصنوعی',
      icon: Icons.castle_rounded,
      orientation: GameOrientation.portrait,
      isAvailable: true,
      accentColor: const Color(0xFF9C6ADE),
      badgeLabel: 'آماده بازی',
      builder: (_) => const ChessEntryScreen(),
    ),
    GameEntry(
      id: 'game_2048',
      titleFa: '2048',
      subtitleFa: 'پازل رکوردی تک‌نفره',
      icon: Icons.grid_4x4_rounded,
      orientation: GameOrientation.portrait,
      isAvailable: true,
      accentColor: const Color(0xFFF59E0B),
      badgeLabel: 'جدید',
      builder: (_) => const Game2048Screen(),
    ),
    GameEntry(
      id: 'snakes_and_ladders',
      titleFa: 'مار و پله',
      subtitleFa: 'کلاسیک 10x10',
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
      subtitleFa: 'چهارنفره آفلاین',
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
      subtitleFa: 'شبکه 7x6',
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
      subtitleFa: 'صفحه 8x8',
      icon: Icons.contrast_rounded,
      orientation: GameOrientation.portrait,
      isAvailable: true,
      accentColor: const Color(0xFF14B8A6),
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
