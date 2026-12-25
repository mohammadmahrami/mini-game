import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persian_backgammon/core/sound/sound_service.dart';
import 'package:persian_backgammon/core/storage/prefs_service.dart';
import 'package:persian_backgammon/core/theme/board_theme.dart';
import 'package:persian_backgammon/core/theme/theme.dart';
import 'package:persian_backgammon/core/update/update_backend_io.dart';
import 'package:persian_backgammon/core/update/update_models.dart';
import 'package:persian_backgammon/games/mensch/engine/mensch_engine.dart';
import 'package:persian_backgammon/games/snakes_and_ladders/engine/snakes_engine.dart';
import 'package:persian_backgammon/games/takht_e_jamshid/engine/engine.dart';
import 'package:persian_backgammon/games/takht_e_jamshid/ui/screens/game_screen.dart';
import 'package:persian_backgammon/main.dart';

void main() {
  group('v1.7.0 Fast Parallel Updater (Range, Throttle, Isolate SHA-256)', () {
    test('splitIntoByteRanges covers entire file with zero gaps or overlaps',
        () {
      final ranges = splitIntoByteRanges(1000, 4);
      expect(ranges.length, 4);
      expect(ranges[0], const ByteRange(0, 249));
      expect(ranges[1], const ByteRange(250, 499));
      expect(ranges[2], const ByteRange(500, 749));
      expect(ranges[3], const ByteRange(750, 999));
      expect(ranges.fold<int>(0, (sum, r) => sum + r.length), 1000);

      // Odd byte size distributes remainder evenly
      final odd = splitIntoByteRanges(10, 4);
      expect(odd.length, 4);
      expect(odd.first.start, 0);
      expect(odd.last.end, 9);
      expect(odd.fold<int>(0, (sum, r) => sum + r.length), 10);

      expect(splitIntoByteRanges(0, 4), isEmpty);
    });

    test('ProgressThrottler coalesces rapid chunks and computes live MB/s', () {
      final throttler = ProgressThrottler(
        minIntervalMs: 150,
        minDeltaFraction: 0.02,
      );
      const total = 10 * 1024 * 1024; // 10 MB

      // First chunk always emits
      final first =
          throttler.record(receivedBytes: 10000, totalBytes: total, nowMs: 0);
      expect(first, isNotNull);

      // Rapid small chunk 20ms later should be coalesced (throttled)
      final throttled =
          throttler.record(receivedBytes: 20000, totalBytes: total, nowMs: 20);
      expect(throttled, isNull);

      // Chunk after 200ms with +1 MB should emit with ~5 MB/s speed
      final next = throttler.record(
        receivedBytes: 10000 + 1024 * 1024,
        totalBytes: total,
        nowMs: 200,
      );
      expect(next, isNotNull);
      expect(next!.bytesPerSecond, greaterThan(4 * 1024 * 1024));
      expect(next.speedLabel, contains('MB/s'));
      expect(next.sizeLabel, contains('/ 10.0 MB'));

      // Final completion always emits
      final done = throttler.record(
        receivedBytes: total,
        totalBytes: total,
        nowMs: 210,
      );
      expect(done, isNotNull);
      expect(done!.fraction, 1.0);
    });

    test('computeFileSha256InIsolate verifies file digest accurately',
        () async {
      final tmpDir = await Directory.systemTemp.createTemp('mini_game_sha_');
      try {
        final file = File('${tmpDir.path}${Platform.pathSeparator}sample.apk');
        await file.writeAsBytes(utf8.encode('abc'));
        final digest = await computeFileSha256InIsolate(file.path);
        expect(
          digest,
          'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
        );
      } finally {
        await tmpDir.delete(recursive: true);
      }
    });
  });

  group('v1.7.0 Takht-e Jamshid Fair Opening Roll & End Game', () {
    test('Two-step opening roll lets human roll first and handles ties fairly',
        () {
      final ctrl = BackgammonGameController(requireOpeningRoll: true);
      expect(ctrl.phase, GamePhase.openingRoll);
      expect(ctrl.pendingHumanOpeningDie, isNull);

      // Step 1: Human rolls 4
      final humanDie = ctrl.rollHumanOpeningDie(whiteDie: 4);
      expect(humanDie, 4);
      expect(ctrl.pendingHumanOpeningDie, 4);
      expect(ctrl.phase, GamePhase.openingRoll);

      // Step 2: AI rolls 4 -> tie! Resets pendingHumanOpeningDie so human rolls first again.
      final tie = ctrl.resolveAiOpeningDie(blackDie: 4);
      expect(tie.isTie, isTrue);
      expect(ctrl.phase, GamePhase.openingRoll);
      expect(ctrl.pendingHumanOpeningDie, isNull);

      // Human rolls 5, AI rolls 2 -> White starts!
      ctrl.rollHumanOpeningDie(whiteDie: 5);
      final win = ctrl.resolveAiOpeningDie(blackDie: 2);
      expect(win.starter, Player.white);
      expect(ctrl.phase, GamePhase.moving);
      expect(ctrl.currentPlayer, Player.white);
    });

    testWidgets(
        'End Game & Start New button clears saved session and exits GameScreen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final game = BackgammonGameController();
      final match = MatchController();
      await tester.runAsync(() async {
        await PrefsService.instance.saveGameSession(game, match);
        expect(await PrefsService.instance.loadGameSession(), isNotNull);
      });

      await tester.pumpWidget(
        BoardThemeScope(
          palette: BoardThemes.classicWood,
          onSelectTheme: (_) {},
          child: MaterialApp(
            locale: const Locale('fa', 'IR'),
            supportedLocales: const [Locale('fa', 'IR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: buildTakhtehTheme(BoardThemes.classicWood),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    key: const ValueKey('open_game_btn'),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => GameScreen(
                            controller: game,
                            matchController: match,
                            requireOpeningRoll: false,
                          ),
                        ),
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('open_game_btn')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('game_menu_button')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('game_menu_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('menu_end_item')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('confirm_end_game_button')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('confirm_end_game_button')));
      await tester.pumpAndSettle();

      // Returned to previous route and cleared saved session!
      expect(find.byKey(const ValueKey('open_game_btn')), findsOneWidget);
      await tester.runAsync(() async {
        expect(await PrefsService.instance.loadGameSession(), isNull);
      });
    });
  });

  group('v1.7.0 Snakes & Ladders Engine', () {
    test('Climbs ladders, slides down snakes, and grants bonus turn on 6', () {
      final ctrl = SnakesGameController(
        players: [
          SnakesPlayer(id: 0, name: 'P1', isAi: false),
          SnakesPlayer(id: 1, name: 'P2', isAi: false),
        ],
      );

      // Roll 4 -> lands on ladder 4 -> 25
      final r1 = ctrl.roll(forcedDie: 4);
      expect(r1.climbedLadder, isTrue);
      expect(r1.finalSquare, 25);
      expect(ctrl.players[0].position, 25);
      expect(ctrl.currentPlayerIndex, 1);

      // Player 2 rolls 6 -> moves to 6 and gets bonus turn!
      final r2 = ctrl.roll(forcedDie: 6);
      expect(r2.bonusTurn, isTrue);
      expect(ctrl.players[1].position, 6);
      expect(ctrl.currentPlayerIndex, 1);

      // Put Player 1 on 25, roll 2 -> lands on snake 27 -> 5
      ctrl.roll(forcedDie: 1); // P2 -> 7, turn back to P1
      final r3 = ctrl.roll(forcedDie: 2);
      expect(r3.bittenBySnake, isTrue);
      expect(r3.finalSquare, 5);
    });

    test('Enforces optional requireSixToStart, exact-100 finish & JSON restore',
        () {
      final ctrl = SnakesGameController(
        players: [
          SnakesPlayer(id: 0, name: 'P1', isAi: false),
          SnakesPlayer(id: 1, name: 'P2', isAi: true),
        ],
        requireSixToStart: true,
      );

      // Non-6 stays at 0
      final r0 = ctrl.roll(forcedDie: 3);
      expect(r0.neededSixToStart, isTrue);
      expect(ctrl.players[0].position, 0);

      // 6 enters square 1 with bonus turn
      final r1 = ctrl.roll(forcedDie: 6);
      expect(r1.neededSixToStart, isFalse);
      expect(ctrl.players[1].position, 1);
      expect(r1.bonusTurn, isTrue);

      // Exact 100 check: at 98, rolling 4 overshoots; rolling 2 wins!
      ctrl.players[1].position = 98;
      final over = ctrl.roll(forcedDie: 4);
      expect(over.overshot100, isTrue);
      expect(ctrl.players[1].position, 98);
      expect(ctrl.isGameOver, isFalse);

      // JSON save & restore before winning
      final restored = SnakesGameController.tryDecodeJson(ctrl.encodeJson());
      expect(restored, isNotNull);
      expect(restored!.players[1].position, 98);
      expect(restored.requireSixToStart, isTrue);

      // Now win with exact 2
      ctrl.players[0].position = 98;
      final win = ctrl.roll(forcedDie: 2);
      expect(win.isWin, isTrue);
      expect(ctrl.winnerIndex, 0);
      expect(ctrl.isGameOver, isTrue);
    });
  });

  group('v1.7.0 Mensch / Ludo Engine & AI', () {
    test('Requires 6 to enter yard, grants bonus turn, and auto-skips blocked turns',
        () {
      final ctrl = MenschGameController(
        players: [
          MenschPlayer(id: 0, colorIndex: 0, name: 'Red', isAi: false),
          MenschPlayer(id: 1, colorIndex: 2, name: 'Yellow', isAi: true),
        ],
      );

      // All pawns in yard -> rolling 3 auto-skips to player 1
      ctrl.rollDice(forcedDie: 3);
      expect(ctrl.lastTurnAutoSkipped, isTrue);
      expect(ctrl.currentPlayerIndex, 1);
      expect(ctrl.phase, MenschPhase.waitingForRoll);

      // Player 1 rolls 6 -> can enter any of the 4 yard pawns
      ctrl.rollDice(forcedDie: 6);
      expect(ctrl.phase, MenschPhase.selectingPawn);
      expect(ctrl.legalPawnIndices, [0, 1, 2, 3]);

      final move = ctrl.movePawn(0);
      expect(move, isNotNull);
      expect(move!.enteredFromYard, isTrue);
      expect(move.bonusTurn, isTrue);
      expect(ctrl.players[1].pawns[0], 0);
      expect(ctrl.currentPlayerIndex, 1); // Bonus roll!
    });

    test('Captures opponent on non-safe square, protects safe squares, exact finish & AI',
        () {
      // Red (offset 0) at progress 12 (global 12), Yellow (offset 20) at progress 30 (global 10 = safe)
      final ctrl = MenschGameController(
        players: [
          MenschPlayer(
            id: 0,
            colorIndex: 0,
            name: 'Red',
            isAi: false,
            pawns: [8, 10, -1, -1],
          ),
          MenschPlayer(
            id: 1,
            colorIndex: 2,
            name: 'Yellow',
            isAi: true,
            pawns: [30, 32, -1, -1], // global 10 (safe) & global 12 (unsafe)
          ),
        ],
        safeSquaresEnabled: true,
      );

      // Red rolls 2: pawn 0 -> progress 10 (global 10 = safe, no capture),
      // pawn 1 -> progress 12 (global 12 = captures Yellow pawn 1!)
      ctrl.rollDice(forcedDie: 2);
      final aiChoice = MenschAi.choosePawn(ctrl);
      expect(ctrl.legalPawnIndices, contains(aiChoice));
      expect(aiChoice, 1); // AI prioritizes capturing Yellow's pawn!

      final cap = ctrl.movePawn(1);
      expect(cap!.capturedOpponent, isTrue);
      expect(ctrl.players[1].pawns[1], -1); // Sent back to yard!

      // Safe square test: Yellow moves? Let's test Red landing on global 10 (safe)
      final safeCtrl = MenschGameController(
        players: [
          MenschPlayer(
            id: 0,
            colorIndex: 0,
            name: 'Red',
            isAi: false,
            pawns: [8, -1, -1, -1],
          ),
          MenschPlayer(
            id: 1,
            colorIndex: 2,
            name: 'Yellow',
            isAi: false,
            pawns: [30, -1, -1, -1], // global 10 (safe)
          ),
        ],
        safeSquaresEnabled: true,
      );
      safeCtrl.rollDice(forcedDie: 2);
      final safeMove = safeCtrl.movePawn(0);
      expect(safeMove!.capturedOpponent, isFalse);
      expect(safeCtrl.players[1].pawns[0], 30); // Protected!

      // Exact home finish test + JSON restore
      final endCtrl = MenschGameController(
        players: [
          MenschPlayer(
            id: 0,
            colorIndex: 0,
            name: 'Red',
            isAi: false,
            pawns: [40, 41, 42, 39],
          ),
          MenschPlayer(id: 1, colorIndex: 2, name: 'Yellow', isAi: false),
        ],
      );
      final restored = MenschGameController.tryDecodeJson(endCtrl.encodeJson());
      expect(restored, isNotNull);
      expect(restored!.players[0].finishedCount, 3);

      // Rolling 5 overshoots 43 -> auto-skip
      endCtrl.rollDice(forcedDie: 5);
      expect(endCtrl.lastTurnAutoSkipped, isTrue);

      // Back to Red (skip Yellow with 2)
      endCtrl.rollDice(forcedDie: 2);
      // Red rolls exact 4 -> pawn 3 moves 39 -> 43 and wins!
      endCtrl.rollDice(forcedDie: 4);
      final win = endCtrl.movePawn(3);
      expect(win!.isWin, isTrue);
      expect(endCtrl.winnerIndex, 0);
      expect(endCtrl.isGameOver, isTrue);
    });
  });

  group('v1.7.0 Mini Game Hub with All 3 Active Games', () {
    testWidgets(
        'Hub shows all 3 active games without Coming Soon and opens Snakes & Mensch',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        SoundService.instance.setMuted(false, persist: false);
      });

      await tester.pumpWidget(const MiniGameApp());
      await tester.pumpAndSettle();

      expect(find.text('تخت جمشید'), findsOneWidget);
      expect(find.text('مار و پله'), findsOneWidget);
      expect(find.text('منچ'), findsOneWidget);
      expect(find.text('به‌زودی'), findsNothing);

      // Launch Snakes & Ladders
      await tester
          .ensureVisible(find.byKey(const ValueKey('game_card_snakes_and_ladders')));
      await tester.tap(find.byKey(const ValueKey('game_card_snakes_and_ladders')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('snakes_start_button')), findsOneWidget);

      // Return to Hub
      await tester.tap(find.byKey(const ValueKey('snakes_back_button')));
      await tester.pumpAndSettle();

      // Launch Mensch
      await tester.ensureVisible(find.byKey(const ValueKey('game_card_mensch')));
      await tester.tap(find.byKey(const ValueKey('game_card_mensch')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mensch_start_button')), findsOneWidget);
    });
  });
}
