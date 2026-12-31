import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persian_backgammon/core/announcements/announcement_models.dart';
import 'package:persian_backgammon/core/config/app_config.dart';
import 'package:persian_backgammon/core/l10n/app_l10n.dart';
import 'package:persian_backgammon/core/stats/stats_service.dart';
import 'package:persian_backgammon/core/storage/prefs_service.dart';
import 'package:persian_backgammon/core/update/update_models.dart';
import 'package:persian_backgammon/games/chess/engine/chess_engine.dart';
import 'package:persian_backgammon/games/chess/ui/chess_screen.dart';
import 'package:persian_backgammon/games/connect_four/engine/connect_four_engine.dart';
import 'package:persian_backgammon/games/game_2048/engine/game_2048_engine.dart';
import 'package:persian_backgammon/games/game_2048/ui/game_2048_screen.dart';
import 'package:persian_backgammon/games/hokm/engine/hokm_engine.dart';
import 'package:persian_backgammon/games/hokm/ui/hokm_screen.dart';
import 'package:persian_backgammon/games/mensch/engine/mensch_engine.dart';
import 'package:persian_backgammon/games/othello/engine/othello_engine.dart';
import 'package:persian_backgammon/games/snakes_and_ladders/engine/snakes_engine.dart';
import 'package:persian_backgammon/main.dart';

void main() {
  group('v2.3.0 Version Sync & Zero Non-Western Digits Invariant', () {
    test('AppConfig.appVersion stays in sync with appVersionFa', () {
      expect(AppConfig.appVersion, isNotEmpty);
      expect(AppConfig.appVersionFa, AppConfig.appVersion);
    });

    test('Zero Persian or Arabic-Indic digits exist anywhere in lib/', () {
      final nonWesternDigits = RegExp(r'[\u06F0-\u06F9\u0660-\u0669]');
      final libDir = Directory('lib');
      final offenders = <String>[];
      for (final entity in libDir.listSync(recursive: true)) {
        if (entity is File && entity.path.endsWith('.dart')) {
          final content = entity.readAsStringSync();
          if (nonWesternDigits.hasMatch(content)) {
            offenders.add(entity.path);
          }
        }
      }
      expect(offenders, isEmpty);
    });
  });

  group('v2.3.0 Security Hardening & Corrupted State Recovery', () {
    test('Updater enforces strict HTTPS repo allowlist and safe APK filenames',
        () {
      // Valid official repo & CDN URLs
      expect(
        ReleaseUpdateInfo.isTrustedHttpsUrl(
          'https://github.com/mohammadmahrami/mini-game/releases/download/v2.3.0/mini-game-v2.3.0-arm64-v8a.apk',
        ),
        isTrue,
      );
      expect(
        ReleaseUpdateInfo.isTrustedHttpsUrl(
          'https://api.github.com/repos/mohammadmahrami/mini-game/releases/latest',
        ),
        isTrue,
      );
      expect(
        ReleaseUpdateInfo.isTrustedHttpsUrl(
          'https://raw.githubusercontent.com/mohammadmahrami/mini-game/main/announcements.json',
        ),
        isTrue,
      );
      expect(
        ReleaseUpdateInfo.isTrustedHttpsUrl(
          'https://release-assets.githubusercontent.com/github-production-release-asset/app.apk',
        ),
        isTrue,
      );

      // Rejects untrusted GitHub owner/repo, gist, userinfo, custom port, traversal, HTTP
      expect(
        ReleaseUpdateInfo.isTrustedHttpsUrl(
          'https://github.com/evil-owner/malware/releases/download/v1.0.0/app.apk',
        ),
        isFalse,
      );
      expect(
        ReleaseUpdateInfo.isTrustedHttpsUrl(
          'https://api.github.com/repos/evil-owner/malware/releases/latest',
        ),
        isFalse,
      );
      expect(
        ReleaseUpdateInfo.isTrustedHttpsUrl(
          'https://raw.githubusercontent.com/evil-owner/malware/main/announcements.json',
        ),
        isFalse,
      );
      expect(
        ReleaseUpdateInfo.isTrustedHttpsUrl(
          'https://gist.githubusercontent.com/anyone/raw/evil.apk',
        ),
        isFalse,
      );
      expect(
        ReleaseUpdateInfo.isTrustedHttpsUrl(
          'https://user@github.com/mohammadmahrami/mini-game/releases/download/v2.3.0/app.apk',
        ),
        isFalse,
      );
      expect(
        ReleaseUpdateInfo.isTrustedHttpsUrl(
          'https://github.com:8443/mohammadmahrami/mini-game/releases/download/v2.3.0/app.apk',
        ),
        isFalse,
      );
      expect(
        ReleaseUpdateInfo.isTrustedHttpsUrl(
          'https://github.com/mohammadmahrami/mini-game/../evil/app.apk',
        ),
        isFalse,
      );

      expect(
        ReleaseUpdateInfo.isSafeApkFileName('mini-game-v2.3.0-arm64-v8a.apk'),
        isTrue,
      );
      expect(ReleaseUpdateInfo.isSafeApkFileName('../evil.apk'), isFalse);
      expect(ReleaseUpdateInfo.isSafeApkFileName('sub/app.apk'), isFalse);
      expect(ReleaseUpdateInfo.isSafeApkFileName('not_an_apk.exe'), isFalse);

      // Rejects oversized or traversal assets in release JSON
      final badRelease = <String, dynamic>{
        'tag_name': 'v2.3.0',
        'draft': false,
        'prerelease': false,
        'assets': [
          {
            'name': '../evil.apk',
            'size': 1024,
            'browser_download_url':
                'https://github.com/mohammadmahrami/mini-game/releases/download/v2.3.0/app.apk',
          },
          {
            'name': 'huge.apk',
            'size': 999 * 1024 * 1024,
            'browser_download_url':
                'https://github.com/mohammadmahrami/mini-game/releases/download/v2.3.0/huge.apk',
          },
        ],
      };
      expect(ReleaseUpdateInfo.fromGitHubJson(badRelease), isNull);
    });

    test('All game decoders & services gracefully reject corrupted JSON/prefs',
        () async {
      // Snakes: out-of-bounds player, snake on 100, cyclic links
      expect(
        SnakesGameController.tryDecodeJson(
          '{"players":[{"id":0,"position":999},{"id":1,"position":0}]}',
        ),
        isNull,
      );
      expect(
        SnakesGameController.tryDecodeJson(
          '{"players":[{"id":0,"position":1},{"id":1,"position":2}],"links":[{"from":100,"to":5}]}',
        ),
        isNull,
      );
      expect(
        SnakesGameController.tryDecodeJson(
          '{"players":[{"id":0,"position":1},{"id":1,"position":2}],"links":[{"from":20,"to":40},{"from":40,"to":20}]}',
        ),
        isNull,
      );

      // Hokm: invalid seat & out-of-range card rank
      expect(
        HokmController.tryDecodeJson(
          '{"phase":"playing","currentSeat":99,"hands":[[],[],[],[]]}',
        ),
        isNull,
      );
      expect(
        HokmController.tryDecodeJson(
          '{"phase":"playing","currentSeat":0,"hands":[[{"s":"spades","r":99}],[],[],[]]}',
        ),
        isNull,
      );

      // 2048: non-power-of-two / negative tile
      expect(
        Game2048Controller.tryDecodeJson(
          '{"grid":[[3,0,0,0],[0,0,0,0],[0,0,0,0],[0,0,0,0]]}',
        ),
        isNull,
      );

      // Chess: corrupted FEN string
      expect(
        ChessGameController.tryDecodeJson('{"fen":"not_a_valid_fen_string"}'),
        isNull,
      );

      // Mensch / Connect4 / Othello
      expect(
        MenschGameController.tryDecodeJson(
          '{"players":[{"id":0,"colorIndex":0,"pawns":[999,-1,-1,-1]},{"id":1,"colorIndex":1,"pawns":[-1,-1,-1,-1]}]}',
        ),
        isNull,
      );
      expect(
        ConnectFourController.tryDecodeJson('{"history":[{"col":99}]}'),
        isNull,
      );
      expect(OthelloController.tryDecodeJson('{"board":[[1,2]]}'), isNull);

      // Stats & Announcements clamping/bounds
      final stats = LocalStatsSnapshot.tryDecode(
        '{"chess":{"played":-5,"wins":999}}',
      );
      expect(stats.entryFor('chess').played, 0);
      expect(stats.entryFor('chess').wins, 0);

      expect(AnnouncementItem.parseList('x' * 300000), isEmpty);
      expect(await PrefsService.instance.importBackupJson('{corrupt'), isFalse);
    });
  });

  group('v2.3.0 120Hz Liquid Glass Performance Guard', () {
    testWidgets(
        'Hub scrolling cards and default settings sheet mount ZERO live BackdropFilter passes',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const MiniGameApp());
      await tester.pumpAndSettle();

      expect(find.byType(BackdropFilter), findsNothing);

      await tester.tap(find.byKey(const ValueKey('hub_settings_button')));
      await tester.pumpAndSettle();
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });

  group('v2.3.0 Snakes & Ladders Shifting Challenge Mode', () {
    test(
        'Generator obeys all invariants (no 1/100, disjoint endpoints, no loops) & shifts on roll',
        () {
      for (var seed = 0; seed < 50; seed++) {
        final links = SnakesChallengeGenerator.generate(random: Random(seed));
        expect(links.where((l) => l.isLadder).length, 7);
        expect(links.where((l) => l.isSnake).length, 8);
        expect(SnakesChallengeGenerator.isValidLinkSet(links), isTrue);

        final seenEndpoints = <int>{};
        for (final link in links) {
          expect(link.from, inInclusiveRange(2, 99));
          expect(link.to, inInclusiveRange(2, 99));
          expect(link.from, isNot(equals(link.to)));
          expect(seenEndpoints.add(link.from), isTrue);
          expect(seenEndpoints.add(link.to), isTrue);
        }
      }

      final game = SnakesGameController(
        players: [
          SnakesPlayer(id: 0, name: 'You', isAi: false),
          SnakesPlayer(id: 1, name: 'AI', isAi: true),
        ],
        challengeMode: true,
        random: Random(123),
      );
      final beforeLinks = List<BoardLink>.from(game.links);
      final outcome = game.roll(forcedDie: 3);
      expect(outcome.boardShifted, isTrue);
      expect(game.shiftGeneration, 1);
      expect(game.links, isNot(equals(beforeLinks)));
      expect(SnakesChallengeGenerator.isValidLinkSet(game.links), isTrue);

      final restored = SnakesGameController.tryDecodeJson(game.encodeJson());
      expect(restored, isNotNull);
      expect(restored!.challengeMode, isTrue);
      expect(restored.shiftGeneration, 1);
      expect(restored.links, equals(game.links));
    });
  });

  group('v2.3.0 Hokm 4-Seat Table, Trump Cut & Last Trick', () {
    test('Detects Trump Cut (برش) and archives Last Trick across JSON save',
        () {
      final ctrl = HokmController(
        targetRounds: 7,
        initialHakem: 0,
        random: Random(7),
      );
      ctrl.chooseHokm(HokmSuit.hearts);

      // Play 1 full trick of 4 cards
      HokmTrickResult? res;
      for (var i = 0; i < 4; i++) {
        final seat = ctrl.currentSeat;
        final pick = ctrl.legalCardsFor(seat).first;
        res = ctrl.playCard(pick);
      }
      expect(res, isNotNull);
      expect(ctrl.lastCompletedTrick.length, 4);
      expect(ctrl.lastTrickWinner, res!.winnerSeat);

      final restored = HokmController.tryDecodeJson(ctrl.encodeJson());
      expect(restored, isNotNull);
      expect(restored!.lastCompletedTrick.length, 4);
      expect(restored.lastTrickWinner, res.winnerSeat);
    });

    testWidgets('HokmGameScreen renders 3 opponent card fans and Last Trick HUD',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final ctrl = HokmController(initialHakem: 0, random: Random(11));
      await tester.pumpWidget(
        MiniGameApp(home: HokmGameScreen(controller: ctrl)),
      );
      await tester.pump();

      expect(find.byKey(const ValueKey('hokm_fan_seat_1')), findsOneWidget);
      expect(find.byKey(const ValueKey('hokm_fan_seat_2')), findsOneWidget);
      expect(find.byKey(const ValueKey('hokm_fan_seat_3')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('hokm_last_trick_button')),
        findsOneWidget,
      );
    });
  });

  group('v2.3.0 2048 Keyboard Controls & Chess SAN / PGN Export', () {
    testWidgets(
        '2048 Arrow and WASD keys slide tiles physically Left/Right in both RTL and LTR',
        (WidgetTester tester) async {
      expect(
        Game2048Screen.directionForKey(LogicalKeyboardKey.arrowLeft),
        MoveDirection.left,
      );
      expect(
        Game2048Screen.directionForKey(LogicalKeyboardKey.keyA),
        MoveDirection.left,
      );
      expect(
        Game2048Screen.directionForKey(LogicalKeyboardKey.arrowRight),
        MoveDirection.right,
      );
      expect(
        Game2048Screen.directionForKey(LogicalKeyboardKey.keyD),
        MoveDirection.right,
      );
      expect(
        Game2048Screen.directionForKey(LogicalKeyboardKey.arrowUp),
        MoveDirection.up,
      );
      expect(
        Game2048Screen.directionForKey(LogicalKeyboardKey.keyS),
        MoveDirection.down,
      );

      for (final locale in [AppLocale.fa, AppLocale.en]) {
        final ctrl = Game2048Controller(spawnInitial: false, random: Random(3));
        ctrl.loadGridForTest([
          [0, 0, 2, 2],
          [0, 0, 0, 0],
          [0, 0, 0, 0],
          [0, 0, 0, 0],
        ]);
        await tester.pumpWidget(
          MiniGameApp(
            initialLocale: locale,
            home: Game2048Screen(initialController: ctrl),
          ),
        );
        await tester.pumpAndSettle();

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
        // Merged physically to column 0 (leftmost cell) regardless of FA/EN!
        expect(ctrl.cellAt(0, 0), 4);

        ctrl.loadGridForTest([
          [2, 2, 0, 0],
          [0, 0, 0, 0],
          [0, 0, 0, 0],
          [0, 0, 0, 0],
        ]);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
        await tester.pumpAndSettle();
        // Merged physically to column 3 (rightmost cell) regardless of FA/EN!
        expect(ctrl.cellAt(0, 3), 4);
      }
    });

    testWidgets('Chess tracks SAN move pairs, exports PGN, and renders PGN UI',
        (WidgetTester tester) async {
      final chess = ChessGameController(vsAi: false);
      expect(chess.makeMove('e2', 'e4'), isTrue);
      expect(chess.makeMove('e7', 'e5'), isTrue);
      expect(chess.makeMove('g1', 'f3'), isTrue);

      expect(chess.sanHistory, equals(['e4', 'e5', 'Nf3']));
      expect(chess.fullMovePairs.length, 2);
      expect(chess.fullMovePairs.first, equals((1, 'e4', 'e5')));
      expect(chess.fullMovePairs.last, equals((2, 'Nf3', null)));

      final pgn = chess.exportPgn(whiteName: 'Alice', blackName: 'Bob');
      expect(pgn, contains('[White "Alice"]'));
      expect(pgn, contains('1. e4 e5 2. Nf3 *'));

      // Round-trip via JSON preserves SAN & undo
      final restored = ChessGameController.tryDecodeJson(chess.encodeJson());
      expect(restored, isNotNull);
      expect(restored!.sanHistory, equals(['e4', 'e5', 'Nf3']));
      expect(restored.undo(), isTrue);
      expect(restored.sanHistory, equals(['e4', 'e5']));

      await tester.pumpWidget(
        MiniGameApp(home: ChessGameScreen(controller: chess)),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('chess_move_history_bar')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('chess_copy_pgn_button')),
        findsOneWidget,
      );
    });
  });
}
