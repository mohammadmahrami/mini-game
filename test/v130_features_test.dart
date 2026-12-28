import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persian_backgammon/core/storage/prefs_service.dart';
import 'package:persian_backgammon/core/theme/board_theme.dart';
import 'package:persian_backgammon/core/theme/theme.dart';
import 'package:persian_backgammon/core/update/update_models.dart';
import 'package:persian_backgammon/games/takht_e_jamshid/engine/engine.dart';
import 'package:persian_backgammon/games/takht_e_jamshid/ui/screens/game_screen.dart';

void main() {
  group('v1.3.0 SemVer & GitHub Release Update Parsing', () {
    test('SemVer parses standard, v-prefixed, and build-suffixed versions', () {
      expect(SemVer.tryParse('v1.3.0'), const SemVer(1, 3, 0));
      expect(SemVer.tryParse('1.2.0+3'), const SemVer(1, 2, 0));
      expect(SemVer.tryParse('V2.10.4-rc.1'), const SemVer(2, 10, 4));
      expect(SemVer.tryParse('invalid'), isNull);
      expect(SemVer.tryParse(''), isNull);
    });

    test('SemVer numeric comparison handles multi-digit segments properly', () {
      const v130 = SemVer(1, 3, 0);
      const v1100 = SemVer(1, 10, 0);
      const v131 = SemVer(1, 3, 1);
      const v200 = SemVer(2, 0, 0);

      expect(v1100.isNewerThan(v130), isTrue);
      expect(v131.isNewerThan(v130), isTrue);
      expect(v200.isNewerThan(v1100), isTrue);
      expect(v130.isNewerThan(v130), isFalse);
      expect(v130.isNewerThan(v131), isFalse);
    });

    test('ReleaseUpdateInfo selects matching ABI APK and ignores drafts', () {
      final sampleJson = <String, dynamic>{
        'tag_name': 'v1.4.0',
        'draft': false,
        'prerelease': false,
        'body': 'تغییرات نسخه جدید',
        'html_url': 'https://github.com/mohammadmahrami/takht-e-jamshid/releases/tag/v1.4.0',
        'assets': [
          {
            'name': 'takht-e-jamshid-v1.4.0-armeabi-v7a.apk',
            'size': 15000000,
            'browser_download_url':
                'https://github.com/mohammadmahrami/mini-game/releases/download/v1.4.0/takht-e-jamshid-v1.4.0-armeabi-v7a.apk',
          },
          {
            'name': 'takht-e-jamshid-v1.4.0-arm64-v8a.apk',
            'size': 17200000,
            'browser_download_url':
                'https://github.com/mohammadmahrami/mini-game/releases/download/v1.4.0/takht-e-jamshid-v1.4.0-arm64-v8a.apk',
          },
        ],
      };

      final arm64Info = ReleaseUpdateInfo.fromGitHubJson(
        sampleJson,
        preferredAbis: const ['arm64-v8a', 'armeabi-v7a'],
      );
      expect(arm64Info, isNotNull);
      expect(arm64Info!.version, const SemVer(1, 4, 0));
      expect(arm64Info.apkFileName, 'takht-e-jamshid-v1.4.0-arm64-v8a.apk');
      expect(
        arm64Info.apkUrl,
        'https://github.com/mohammadmahrami/mini-game/releases/download/v1.4.0/takht-e-jamshid-v1.4.0-arm64-v8a.apk',
      );

      final v7aInfo = ReleaseUpdateInfo.fromGitHubJson(
        sampleJson,
        preferredAbis: const ['armeabi-v7a'],
      );
      expect(v7aInfo, isNotNull);
      expect(v7aInfo!.apkFileName, 'takht-e-jamshid-v1.4.0-armeabi-v7a.apk');

      final draftJson = Map<String, dynamic>.from(sampleJson)..['draft'] = true;
      expect(ReleaseUpdateInfo.fromGitHubJson(draftJson), isNull);
    });
  });

  group('v1.3.0 Hard AI (2-ply Expectiminimax & Isolate Helper)', () {
    test('Hard AI chooses legal moves and completes turn via Isolate helper',
        () {
      final game = BackgammonGameController(startingPlayer: Player.black);
      game.rollDice(die1: 5, die2: 3);

      final rawMoves = computeAiTurnInIsolate({
        'board': game.board.toJson(),
        'player': Player.black.name,
        'remainingDice': game.remainingDice,
        'difficulty': AiDifficulty.hard.storageKey,
        'seed': 123,
      });

      final moves = rawMoves.map(BackgammonMove.fromJson).toList();
      expect(moves, isNotEmpty);
      for (final move in moves) {
        expect(game.playMove(move), isTrue);
      }
      expect(game.remainingDice, isEmpty);
    });

    test('Hard AI takes immediate winning bear-off move', () {
      final pts = List<int>.filled(24, 0);
      pts[23] = -1; // 1 black checker left on last point
      pts[0] = 15;
      final board = BoardState(points: pts, blackBorneOff: 14);

      final moves = BackgammonAi.chooseTurn(
        board,
        Player.black,
        const [1, 4],
        difficulty: AiDifficulty.hard,
        random: Random(9),
      );

      expect(moves.length, 1);
      expect(moves.first.isBearOff, isTrue);
    });
  });

  group('v1.3.0 Dice Color Persistence', () {
    tearDown(() async {
      await PrefsService.instance.saveDiceColor(DiceColorId.classic);
    });

    test('Saves and restores DiceColorId via PrefsService', () async {
      await PrefsService.instance.saveDiceColor(DiceColorId.rubyRed);
      expect(await PrefsService.instance.loadDiceColor(), DiceColorId.rubyRed);

      final prefs = await PrefsService.instance.loadMatchPreferences();
      expect(prefs.diceColorId, DiceColorId.rubyRed);

      await PrefsService.instance.saveDiceColor(DiceColorId.obsidianGold);
      expect(
        await PrefsService.instance.loadDiceColor(),
        DiceColorId.obsidianGold,
      );
    });
  });

  group('v1.3.0 Widget Tests (Tabletop Mode & AI Auto-Roll)', () {
    testWidgets(
        'Tabletop Mode rotates Black score card, bear-off pocket & on-board roll pill 180°',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final game = BackgammonGameController(startingPlayer: Player.black);

      await tester.pumpWidget(
        BoardThemeScope(
          palette: BoardThemes.classicWood,
          diceColorId: DiceColorId.royalBlue,
          onSelectTheme: (_) {},
          child: MaterialApp(
            locale: const Locale('fa', 'IR'),
            supportedLocales: const [Locale('fa', 'IR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: buildTakhtehTheme(BoardThemes.classicWood),
            home: GameScreen(
              controller: game,
              matchController: MatchController(
                whiteName: 'سفید',
                blackName: 'مشکی',
              ),
              tabletopMode: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Black's side card, bear-off pocket, and on-board tap-to-roll pill
      // should all be rotated 180° (quarterTurns == 2).
      final rotatedBoxes = tester
          .widgetList<RotatedBox>(find.byType(RotatedBox))
          .where((rb) => rb.quarterTurns == 2)
          .toList();
      expect(rotatedBoxes.length, greaterThanOrEqualTo(3));
      expect(
        find.byKey(const ValueKey('board_tap_to_roll_button')),
        findsOneWidget,
      );
    });

    testWidgets(
        'AI automatically rolls its own dice and plays its turn without human tapping',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final game = BackgammonGameController(
        startingPlayer: Player.black,
        random: Random(11),
      );

      await tester.pumpWidget(
        BoardThemeScope(
          palette: BoardThemes.classicWood,
          onSelectTheme: (_) {},
          child: MaterialApp(
            locale: const Locale('fa', 'IR'),
            supportedLocales: const [Locale('fa', 'IR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: buildTakhtehTheme(BoardThemes.classicWood),
            home: GameScreen(
              controller: game,
              matchController: MatchController(
                whiteName: 'بازیکن',
                blackName: 'هوش مصنوعی (متوسط)',
              ),
              vsAi: true,
              aiDifficulty: AiDifficulty.medium,
            ),
          ),
        ),
      );

      expect(game.currentPlayer, Player.black);
      expect(game.phase, GamePhase.waitingForRoll);

      // Advance past the human-like roll pause (1.3s - 1.8s) + move delays (0.9s - 1.4s).
      await tester.pump(const Duration(milliseconds: 1900));
      expect(game.rolledDice.length, 2);

      await tester.pump(const Duration(milliseconds: 6500));
      await tester.pumpAndSettle();

      // AI should have finished its turn automatically and handed turn back to White.
      expect(game.currentPlayer, Player.white);
      expect(game.phase, GamePhase.waitingForRoll);
    });

    testWidgets(
        'Fair opening roll waits for human tap first, then AI rolls and disposes cleanly',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final game = BackgammonGameController(
        requireOpeningRoll: true,
        random: Random(5),
      );

      await tester.pumpWidget(
        BoardThemeScope(
          palette: BoardThemes.ghahvekhanehGreen,
          onSelectTheme: (_) {},
          child: MaterialApp(
            locale: const Locale('fa', 'IR'),
            supportedLocales: const [Locale('fa', 'IR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: buildTakhtehTheme(BoardThemes.ghahvekhanehGreen),
            home: GameScreen(
              controller: game,
              matchController: MatchController(),
              vsAi: true,
              aiDifficulty: AiDifficulty.easy,
            ),
          ),
        ),
      );

      expect(game.phase, GamePhase.openingRoll);
      // AI must NOT roll before the human taps!
      await tester.pump(const Duration(milliseconds: 900));
      expect(game.pendingHumanOpeningDie, isNull);
      expect(game.lastOpeningRoll, isNull);

      // Human taps opening roll first; after ~1.25s - 1.65s AI resolves its die.
      await tester.tap(find.byKey(const ValueKey('opening_roll_button')));
      await tester.pump();
      expect(game.pendingHumanOpeningDie, isNotNull);

      await tester.pump(const Duration(milliseconds: 1800));
      expect(game.lastOpeningRoll, isNotNull);

      // Pump past any follow-up timers and dispose cleanly without error.
      await tester.pump(const Duration(milliseconds: 6500));
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
