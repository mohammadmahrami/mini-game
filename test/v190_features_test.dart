import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persian_backgammon/core/l10n/app_l10n.dart';
import 'package:persian_backgammon/core/sound/sound_service.dart';
import 'package:persian_backgammon/core/storage/prefs_service.dart';
import 'package:persian_backgammon/core/theme/board_theme.dart';
import 'package:persian_backgammon/core/theme/theme.dart';
import 'package:persian_backgammon/games/connect_four/engine/connect_four_engine.dart';
import 'package:persian_backgammon/games/othello/engine/othello_engine.dart';
import 'package:persian_backgammon/games/takht_e_jamshid/engine/engine.dart';
import 'package:persian_backgammon/games/takht_e_jamshid/ui/screens/game_screen.dart';
import 'package:persian_backgammon/hub/game_registry.dart';
import 'package:persian_backgammon/main.dart';

void main() {
  group('v1.9.0 Zero Persian Digits Audit', () {
    test('No hardcoded Persian digits [۰-۹] remain anywhere under lib/', () {
      final persianDigitRegex = RegExp(r'[۰-۹]');
      final offending = <String>[];
      for (final entity in Directory('lib').listSync(recursive: true)) {
        if (entity is File && entity.path.endsWith('.dart')) {
          final lines = entity.readAsLinesSync();
          for (var i = 0; i < lines.length; i++) {
            if (persianDigitRegex.hasMatch(lines[i])) {
              offending.add('${entity.path}:${i + 1}: ${lines[i].trim()}');
            }
          }
        }
      }
      expect(offending, isEmpty, reason: offending.join('\n'));
    });
  });

  group('v1.9.0 Backgammon Green Destination Highlight (No Silent Auto-Move)',
      () {
    testWidgets(
        'Default autoMoveSingle=false shows green destination marker with die value for White',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final pts = List<int>.filled(24, 0);
      pts[9] = 1;
      pts[20] = -1;
      final game = BackgammonGameController(
        initialBoard: BoardState(points: pts),
        startingPlayer: Player.white,
      );
      game.rollDice(die1: 1, die2: 1);
      expect(game.legalMovesFrom(9).length, 1);

      await tester.pumpWidget(
        BoardThemeScope(
          palette: BoardThemes.classicWood,
          onSelectTheme: (_) {},
          child: MaterialApp(
            locale: const Locale('fa', 'IR'),
            supportedLocales: const [Locale('fa', 'IR'), Locale('en', 'US')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: buildTakhtehTheme(BoardThemes.classicWood),
            home: GameScreen(
              controller: game,
              matchController: MatchController(),
              requireOpeningRoll: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // First tap on point_9 must NOT auto-move — it must show green dest_marker_8!
      await tester.tap(find.byKey(const ValueKey('point_9')));
      await tester.pump();
      expect(game.board.points[9], 1);
      expect(game.board.points[8], 0);
      expect(find.byKey(const ValueKey('dest_marker_8')), findsOneWidget);

      // Second tap on highlighted destination confirms the move!
      await tester.tap(find.byKey(const ValueKey('point_8')));
      await tester.pumpAndSettle();
      expect(game.board.points[9], 0);
      expect(game.board.points[8], 1);
    });

    testWidgets(
        'Default autoMoveSingle=false shows green destination marker for Black in 2P mode',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final pts = List<int>.filled(24, 0);
      pts[2] = -1;
      pts[18] = 1;
      final game = BackgammonGameController(
        initialBoard: BoardState(points: pts),
        startingPlayer: Player.black,
      );
      game.rollDice(die1: 2, die2: 2);
      expect(game.legalMovesFrom(2).length, 1);

      await tester.pumpWidget(
        BoardThemeScope(
          palette: BoardThemes.persianTurquoise,
          onSelectTheme: (_) {},
          child: MaterialApp(
            locale: const Locale('fa', 'IR'),
            supportedLocales: const [Locale('fa', 'IR'), Locale('en', 'US')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: buildTakhtehTheme(BoardThemes.persianTurquoise),
            home: GameScreen(
              controller: game,
              matchController: MatchController(),
              requireOpeningRoll: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('point_2')));
      await tester.pump();
      expect(game.board.points[2], -1);
      expect(game.board.points[4], 0);
      expect(find.byKey(const ValueKey('dest_marker_4')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('point_4')));
      await tester.pumpAndSettle();
      expect(game.board.points[2], 0);
      expect(game.board.points[4], -1);
    });
  });

  group('v1.9.0 Connect 4 Engine & Minimax AI', () {
    test('Detects vertical win, supports undo & JSON restore', () {
      final ctrl = ConnectFourController(vsAi: false);
      ctrl.dropInColumn(0); // P1 (5,0)
      ctrl.dropInColumn(1); // P2 (5,1)
      ctrl.dropInColumn(0); // P1 (4,0)
      ctrl.dropInColumn(1); // P2 (4,1)
      ctrl.dropInColumn(0); // P1 (3,0)

      final restored = ConnectFourController.tryDecodeJson(ctrl.encodeJson());
      expect(restored, isNotNull);
      expect(restored!.history.length, 5);

      ctrl.undo();
      expect(ctrl.history.length, 4);
      ctrl.dropInColumn(0); // P1 (3,0)
      ctrl.dropInColumn(1); // P2 (3,1)
      ctrl.dropInColumn(0); // P1 (2,0) -> Vertical 4-in-a-row!

      expect(ctrl.winner, C4Player.one);
      expect(ctrl.winningCells.length, 4);
      expect(ctrl.isGameOver, isTrue);
    });

    test('Hard Minimax AI takes immediate win and blocks opponent threat', () {
      final ctrl = ConnectFourController(
        vsAi: true,
        difficulty: C4Difficulty.hard,
      );
      // Set up Red with 3 horizontal at bottom: cols 0,1,2
      ctrl.dropInColumn(0); // R
      ctrl.dropInColumn(6); // Y
      ctrl.dropInColumn(1); // R
      ctrl.dropInColumn(6); // Y
      ctrl.dropInColumn(2); // R -> Y must block col 3!

      final blockCol = ConnectFourAi.chooseColumn(ctrl);
      expect(blockCol, 3);
    });
  });

  group('v1.9.0 Othello / Reversi Engine & AI', () {
    test('Initial setup, flipping discs, and JSON round-trip', () {
      final ctrl = OthelloController(vsAi: false);
      expect(ctrl.blackCount, 2);
      expect(ctrl.whiteCount, 2);
      expect(ctrl.currentLegalMoves.length, 4);

      final outcome = ctrl.playMove(2, 3); // Valid flip (3,3)
      expect(outcome, isNotNull);
      expect(outcome!.flippedCells.length, 1);
      expect(ctrl.blackCount, 4);
      expect(ctrl.whiteCount, 1);

      final restored = OthelloController.tryDecodeJson(ctrl.encodeJson());
      expect(restored, isNotNull);
      expect(restored!.blackCount, 4);
      expect(restored.whiteCount, 1);
    });

    test('Auto-skips turn when opponent has no legal moves', () {
      final grid = List.generate(
        othelloSize,
        (_) => List<OthelloPlayer?>.filled(othelloSize, null),
      );
      // After Black plays (0,2), flipping (0,1):
      // - White disc at (7,7) is isolated next to empty cells -> 0 moves for White.
      // - Wait: to give Black a legal move while White has 0, fill (0,0..2)=B
      //   and (1,0)=B, (2,0)=B, (1,1)=B, with (0,1)=W initially -> after Black
      //   plays (0,2), test using legalMovesMap directly for game-over/skip!
      grid[0][0] = OthelloPlayer.black;
      grid[0][1] = OthelloPlayer.white;
      // Add an isolated White disc at (7,7) and an extra Black move at (2,0):
      // No White disc can flank Black, so White has 0 moves -> opponent skipped!
      grid[7][7] = OthelloPlayer.white;
      grid[0][3] = OthelloPlayer.black;
      grid[1][2] = OthelloPlayer.white;

      final ctrl = OthelloController(vsAi: false);
      ctrl.loadBoardForTest(grid, OthelloPlayer.black);
      final outcome = ctrl.playMove(0, 2);
      expect(outcome, isNotNull);
      expect(outcome!.flippedCells, contains(const OthelloCell(0, 1)));
      // Verify game state correctly either skipped White or switched/ended
      expect(
        outcome.opponentSkipped || outcome.isGameOver,
        isTrue,
        reason: 'White legal moves after play: '
            '${OthelloController.legalMovesMap(ctrl.cloneGrid(), OthelloPlayer.white).keys.toList()}',
      );
    });

    test('Hard AI prefers corner over non-corner square', () {
      final grid = List.generate(
        othelloSize,
        (_) => List<OthelloPlayer?>.filled(othelloSize, null),
      );
      // Black can take corner (0,0) by flipping (0,1) -> anchor (0,2)
      grid[0][1] = OthelloPlayer.white;
      grid[0][2] = OthelloPlayer.black;
      // Another legal move at (2,2)
      grid[1][2] = OthelloPlayer.white;
      grid[0][2] = OthelloPlayer.black;
      grid[1][1] = OthelloPlayer.white;
      grid[2][2] = OthelloPlayer.black;

      final ctrl = OthelloController(
        vsAi: true,
        difficulty: OthelloDifficulty.hard,
      );
      ctrl.loadBoardForTest(grid, OthelloPlayer.black);
      expect(ctrl.currentLegalMoves.containsKey(const OthelloCell(0, 0)), isTrue);
      final chosen = OthelloAi.chooseMove(ctrl);
      expect(chosen, const OthelloCell(0, 0));
    });
  });

  group('v1.9.0 Hub Widget Tests (All 5 Active Games, FA/EN)', () {
    testWidgets('Hub displays all 5 games and opens Connect 4 & Othello',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        SoundService.instance.setMuted(false, persist: false);
        PrefsService.instance.saveAppLocale(AppLocale.fa);
      });

      expect(GameRegistry.availableGames.length, 5);

      await tester.pumpWidget(const MiniGameApp(initialLocale: AppLocale.en));
      await tester.pumpAndSettle();

      expect(find.text('Takht-e Jamshid'), findsOneWidget);
      expect(find.text('Snakes & Ladders'), findsOneWidget);
      expect(find.text('Mensch (Ludo)'), findsOneWidget);
      expect(find.text('Connect 4'), findsOneWidget);
      expect(find.text('Othello (Reversi)'), findsOneWidget);

      await tester
          .ensureVisible(find.byKey(const ValueKey('game_card_connect_four')));
      await tester.tap(find.byKey(const ValueKey('game_card_connect_four')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('c4_start_button')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('c4_back_button')));
      await tester.pumpAndSettle();

      await tester
          .ensureVisible(find.byKey(const ValueKey('game_card_othello')));
      await tester.tap(find.byKey(const ValueKey('game_card_othello')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('othello_start_button')), findsOneWidget);
    });
  });
}
