import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persian_backgammon/core/sound/sound_service.dart';
import 'package:persian_backgammon/core/storage/prefs_service.dart';
import 'package:persian_backgammon/core/theme/board_theme.dart';
import 'package:persian_backgammon/core/theme/theme.dart';
import 'package:persian_backgammon/games/takht_e_jamshid/engine/engine.dart';
import 'package:persian_backgammon/games/takht_e_jamshid/ui/screens/game_screen.dart';
import 'package:persian_backgammon/games/takht_e_jamshid/ui/screens/home_screen.dart';
import 'package:persian_backgammon/main.dart';

void main() {
  testWidgets(
      'Minimal home screen supports Settings sheet, Rules, About, 4 themes & opening roll',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.runAsync(() => PrefsService.instance.clearSavedGameSession());
    await tester.pumpWidget(
      const MiniGameApp(home: HomeScreen(restorePortraitOnExit: false)),
    );
    await tester.pumpAndSettle();

    expect(find.text('تخت جمشید'), findsOneWidget);
    expect(find.text('ناشر و تولیدکننده: محمد محرمی'), findsOneWidget);

    // Open Rules dialog.
    await tester.tap(find.byKey(const ValueKey('rules_sheet_button')));
    await tester.pumpAndSettle();
    expect(find.text('قوانین تخته‌نرد ایرانی'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rules_close_button')));
    await tester.pumpAndSettle();

    // Open About dialog and verify publisher credit.
    await tester.tap(find.byKey(const ValueKey('about_game_button')));
    await tester.pumpAndSettle();
    expect(find.text('درباره تخت جمشید'), findsOneWidget);
    expect(find.text('ناشر و تولیدکننده: محمد محرمی'), findsAtLeastNWidgets(1));
    await tester.tap(find.byKey(const ValueKey('about_close_button')));
    await tester.pumpAndSettle();

    // Verify all 4 board theme preview cards exist and can be switched live.
    for (final theme in BoardThemes.all) {
      final key = ValueKey('theme_${theme.id.storageKey}');
      expect(find.byKey(key), findsOneWidget);
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
    }

    // Open Settings bottom sheet to edit player names.
    await tester.tap(find.byKey(const ValueKey('settings_sheet_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('white_name_field')),
      'آرش',
    );
    await tester.enterText(
      find.byKey(const ValueKey('black_name_field')),
      'سهراب',
    );
    await tester.tap(find.byKey(const ValueKey('settings_done_button')));
    await tester.pumpAndSettle();

    // Quick-select target 3 on Home screen and start game (rotates to landscape).
    await tester.tap(find.byKey(const ValueKey('target_3')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('start_game_button')));
    await tester.tap(find.byKey(const ValueKey('start_game_button')));
    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();

    expect(find.text('آرش'), findsOneWidget);
    expect(find.text('سهراب'), findsOneWidget);
    expect(find.text('هدف 3'), findsOneWidget);
    expect(find.byKey(const ValueKey('opening_roll_button')), findsOneWidget);

    // Open Scoreboard dialog and verify round table & actions.
    await tester.tap(find.byKey(const ValueKey('scoreboard_button')));
    await tester.pumpAndSettle();
    expect(find.text('جدول امتیاز مسابقه'), findsOneWidget);
    expect(find.byKey(const ValueKey('new_match_button')), findsOneWidget);
    expect(find.byKey(const ValueKey('clear_scores_button')), findsOneWidget);

    await tester.tap(find.text('بستن'));
    await tester.pumpAndSettle();
  });

  testWidgets('Home screen shows Resume button when an unfinished game is saved',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final savedGame = BackgammonGameController();
    savedGame.rollDice(die1: 4, die2: 1);
    final savedMatch = MatchController(
      whiteName: 'کاوه',
      blackName: 'رستم',
      targetScore: 5,
    );
    savedMatch.recordRound(
      const GameResult(winner: Player.white, winType: WinType.normal),
    );
    await tester.runAsync(
      () => PrefsService.instance.saveGameSession(savedGame, savedMatch),
    );

    await tester.pumpWidget(
      const MiniGameApp(home: HomeScreen(restorePortraitOnExit: false)),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('resume_game_button')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('resume_game_button')));
    await tester.pumpAndSettle();

    expect(find.text('کاوه'), findsOneWidget);
    expect(find.text('رستم'), findsOneWidget);
    expect(find.byKey(const ValueKey('roll_dice_button')), findsOneWidget);
  });

  testWidgets('Undo button reverses mid-turn move and Mute toggles cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      SoundService.instance.setMuted(false);
    });

    final controller = BackgammonGameController();
    controller.rollDice(die1: 3, die2: 2);

    await tester.pumpWidget(
      BoardThemeScope(
        palette: BoardThemes.persianTurquoise,
        onSelectTheme: (_) {},
        child: MaterialApp(
          locale: const Locale('fa', 'IR'),
          supportedLocales: const [Locale('fa', 'IR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: buildTakhtehTheme(BoardThemes.persianTurquoise),
          home: GameScreen(
            controller: controller,
            matchController: MatchController(
              whiteName: 'علی',
              blackName: 'رضا',
              targetScore: 5,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('point_5')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('point_2')));
    await tester.pumpAndSettle();

    // Play 2nd (final) move as well: Point 6 (idx 5) -> Point 4 (idx 3) using die 2.
    await tester.tap(find.byKey(const ValueKey('point_5')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('point_3')));
    await tester.pumpAndSettle();

    expect(controller.board.points[5], 3);
    expect(controller.board.points[2], 1);
    expect(controller.board.points[3], 1);
    expect(controller.canUndo, isTrue);
    expect(controller.canConfirmTurn, isTrue);
    expect(find.byKey(const ValueKey('confirm_turn_button')), findsOneWidget);

    // Undo 2nd move, then undo 1st move one-by-one!
    await tester.tap(find.byKey(const ValueKey('undo_move_button')));
    await tester.pumpAndSettle();
    expect(controller.board.points[3], 0);
    expect(controller.board.points[5], 4);
    expect(controller.currentPlayer, Player.white);

    await tester.tap(find.byKey(const ValueKey('undo_move_button')));
    await tester.pumpAndSettle();

    expect(controller.board.points[5], 5);
    expect(controller.board.points[2], 0);
    expect(controller.remainingDice, [3, 2]);
    expect(controller.canUndo, isFalse);

    // Re-play both moves and tap "پایان نوبت" to lock turn.
    await tester.tap(find.byKey(const ValueKey('point_5')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('point_2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('point_5')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('point_3')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('confirm_turn_button')));
    await tester.pumpAndSettle();
    expect(controller.canUndo, isFalse);
    expect(controller.canConfirmTurn, isFalse);

    expect(SoundService.instance.isMuted, isFalse);
    await tester.tap(find.byKey(const ValueKey('game_menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu_mute_item')));
    await tester.pumpAndSettle();
    expect(SoundService.instance.isMuted, isTrue);
  });

  testWidgets(
      'Reaching target score declares overall match winner and updates scoreboard',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final pts = List<int>.filled(24, 0);
    pts[0] = 1;
    pts[10] = -15;
    final board = BoardState(points: pts, whiteBorneOff: 14, blackBorneOff: 0);
    final game = BackgammonGameController(initialBoard: board);
    game.rollDice(die1: 1, die2: 2);

    final match = MatchController(
      whiteName: 'سارا',
      blackName: 'نگار',
      targetScore: 3,
    );
    match.recordRound(
      const GameResult(winner: Player.white, winType: WinType.normal),
    );

    await tester.pumpWidget(
      BoardThemeScope(
        palette: BoardThemes.persepolisNight,
        onSelectTheme: (_) {},
        child: MaterialApp(
          locale: const Locale('fa', 'IR'),
          supportedLocales: const [Locale('fa', 'IR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: buildTakhtehTheme(BoardThemes.persepolisNight),
          home: GameScreen(controller: game, matchController: match),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('point_0')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('bear_off_tray')));
    await tester.pumpAndSettle();

    expect(match.isMatchOver, isTrue);
    expect(match.matchWinner, Player.white);
    expect(match.whiteScore, 3);
    expect(find.text('سارا برنده کل مسابقه شد!'), findsAtLeastNWidgets(1));
    expect(
      find.byKey(const ValueKey('overlay_new_match_button')),
      findsOneWidget,
    );

    await tester.tap(find.text('جدول امتیاز'));
    await tester.pumpAndSettle();
    expect(find.text('مارس!'), findsOneWidget);
    expect(find.text('برد عادی'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('new_match_button')));
    await tester.pumpAndSettle();
    expect(match.whiteScore, 0);
    expect(match.rounds, isEmpty);
    expect(game.phase, GamePhase.waitingForRoll);
  });
}
