import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persian_backgammon/core/config/app_config.dart';
import 'package:persian_backgammon/core/storage/prefs_service.dart';
import 'package:persian_backgammon/core/update/update_service.dart';
import 'package:persian_backgammon/core/widgets/liquid_glass.dart';
import 'package:persian_backgammon/core/widgets/saved_game_card.dart';
import 'package:persian_backgammon/core/widgets/update_dialog.dart';
import 'package:persian_backgammon/games/chess/engine/chess_engine.dart';
import 'package:persian_backgammon/games/chess/ui/chess_lobby_screen.dart';
import 'package:persian_backgammon/games/game_2048/engine/game_2048_engine.dart';
import 'package:persian_backgammon/games/game_2048/ui/game_2048_screen.dart';
import 'package:persian_backgammon/games/hokm/engine/hokm_engine.dart';
import 'package:persian_backgammon/games/hokm/ui/hokm_card_widget.dart';
import 'package:persian_backgammon/games/hokm/ui/hokm_court_painter.dart';
import 'package:persian_backgammon/games/hokm/ui/hokm_lobby_screen.dart';
import 'package:persian_backgammon/games/snakes_and_ladders/engine/snakes_engine.dart';
import 'package:persian_backgammon/games/snakes_and_ladders/ui/snakes_screen.dart';
import 'package:persian_backgammon/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const prefsChannel = MethodChannel('com.takhteh.persian_backgammon/prefs');
  final mockPrefs = <String, String>{};

  setUp(() {
    mockPrefs.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(prefsChannel, (call) async {
      final args = call.arguments as Map<dynamic, dynamic>?;
      final key = args?['key'] as String?;
      if (call.method == 'getString') return mockPrefs[key];
      if (call.method == 'setString' && key != null) {
        final value = args?['value'] as String?;
        if (value == null) {
          mockPrefs.remove(key);
        } else {
          mockPrefs[key] = value;
        }
      }
      return null;
    });
  });

  group('v2.3.1 Version Sync & Repository Hygiene', () {
    test('AppConfig.appVersion and appVersionFa both equal 2.3.1', () {
      expect(AppConfig.appVersion, '2.3.1');
      expect(AppConfig.appVersionFa, '2.3.1');
    });

    test('Zero Persian or Arabic-Indic digits exist anywhere in lib/', () {
      final nonWesternDigits = RegExp(r'[\u06F0-\u06F9\u0660-\u0669]');
      final libDir = Directory('lib');
      final offenders = <String>[];
      for (final entity in libDir.listSync(recursive: true)) {
        if (entity is File && entity.path.endsWith('.dart')) {
          if (nonWesternDigits.hasMatch(entity.readAsStringSync())) {
            offenders.add(entity.path);
          }
        }
      }
      expect(offenders, isEmpty);
    });

    test('No stray .b64, .bundle, or .tmp files exist at repo root', () {
      final stray = Directory.current
          .listSync()
          .whereType<File>()
          .where((f) =>
              f.path.endsWith('.b64') ||
              f.path.endsWith('.bundle') ||
              f.path.endsWith('.tmp'))
          .map((f) => f.path)
          .toList();
      expect(stray, isEmpty);
    });
  });

  group('v2.3.1 Discard / Delete Saved Game Across Modes', () {
    test('PrefsService.clear2048Session clears persisted 2048 game state',
        () async {
      final ctrl = Game2048Controller(spawnInitial: false, random: Random(5));
      ctrl.loadGridForTest([
        [2, 4, 8, 16],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ]);
      await PrefsService.instance.save2048SessionJson(ctrl.encodeJson());
      expect(await PrefsService.instance.load2048SessionJson(), isNotNull);

      await PrefsService.instance.clear2048Session();
      expect(await PrefsService.instance.load2048SessionJson(), isNull);
    });

    testWidgets(
        'SavedGameResumeCard confirms deletion before invoking callback',
        (WidgetTester tester) async {
      var deleted = false;
      var resumed = false;

      await tester.pumpWidget(
        MiniGameApp(
          home: Scaffold(
            body: Center(
              child: SavedGameResumeCard(
                title: 'Saved Match',
                resumeLabel: 'Resume',
                resumeKey: const ValueKey('test_resume'),
                deleteKey: const ValueKey('test_delete'),
                onResume: () => resumed = true,
                onDeleteConfirmed: () async => deleted = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Cancel preserves saved game
      await tester.tap(find.byKey(const ValueKey('test_delete')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('confirm_delete_saved_button')),
          findsOneWidget);
      await tester.tap(find.text('انصراف'));
      await tester.pumpAndSettle();
      expect(deleted, isFalse);

      // Confirm deletes saved game
      await tester.tap(find.byKey(const ValueKey('test_delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm_delete_saved_button')));
      await tester.pumpAndSettle();
      expect(deleted, isTrue);

      await tester.tap(find.byKey(const ValueKey('test_resume')));
      expect(resumed, isTrue);
    });

    testWidgets('Chess, Snakes, Hokm lobbies and 2048 expose delete buttons',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      // Chess lobby
      final chess = ChessGameController(vsAi: true);
      chess.makeMove('e2', 'e4');
      await PrefsService.instance.saveChessSessionJson(chess.encodeJson());
      await tester.pumpWidget(const MiniGameApp(home: ChessEntryScreen()));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('chess_delete_saved_button')),
          findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('chess_delete_saved_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm_delete_saved_button')));
      await tester.pumpAndSettle();
      expect(await PrefsService.instance.loadChessSessionJson(), isNull);
      expect(find.byKey(const ValueKey('chess_delete_saved_button')),
          findsNothing);

      // Snakes lobby (Challenge mode)
      final snakes = SnakesGameController(
        players: [
          SnakesPlayer(id: 0, name: 'You', isAi: false),
          SnakesPlayer(id: 1, name: 'AI', isAi: true),
        ],
        challengeMode: true,
        random: Random(9),
      );
      await PrefsService.instance.saveSnakesSessionJson(snakes.encodeJson());
      await tester.pumpWidget(const MiniGameApp(home: SnakesEntryScreen()));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('snakes_delete_saved_button')),
          findsOneWidget);

      // Hokm lobby
      final hokm = HokmController(initialHakem: 0, random: Random(3));
      await PrefsService.instance.saveHokmSessionJson(hokm.encodeJson());
      await tester.pumpWidget(const MiniGameApp(home: HokmEntryScreen()));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('hokm_delete_saved_button')),
          findsOneWidget);

      // 2048 header delete button
      final g2048 = Game2048Controller(random: Random(4));
      await tester.pumpWidget(
        MiniGameApp(home: Game2048Screen(initialController: g2048)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('g2048_delete_saved_button')),
          findsOneWidget);
    });
  });

  group('v2.3.1 Snakes & Ladders Natural Pacing & Disposal Safety', () {
    test('SnakesPacing constants match human-readable timing targets', () {
      expect(SnakesPacing.aiPreRollDelay.inMilliseconds,
          inInclusiveRange(800, 1000));
      expect(SnakesPacing.diceRollDuration.inMilliseconds,
          inInclusiveRange(600, 750));
      expect(SnakesPacing.postRollPause.inMilliseconds,
          inInclusiveRange(350, 450));
      expect(SnakesPacing.stepDuration.inMilliseconds,
          inInclusiveRange(220, 280));
      expect(SnakesPacing.linkPreSlidePause.inMilliseconds,
          inInclusiveRange(350, 450));
      expect(SnakesPacing.linkSlideDuration.inMilliseconds,
          inInclusiveRange(550, 700));
      expect(SnakesPacing.challengeShiftDuration.inMilliseconds,
          inInclusiveRange(450, 600));
    });

    testWidgets('SnakesGameScreen disposes cleanly mid-AI-turn without errors',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final game = SnakesGameController(
        players: [
          SnakesPlayer(id: 0, name: 'AI-1', isAi: true),
          SnakesPlayer(id: 1, name: 'AI-2', isAi: true),
        ],
        challengeMode: true,
        random: Random(42),
      );
      await tester.pumpWidget(
        MiniGameApp(home: SnakesGameScreen(controller: game)),
      );
      await tester.pump(const Duration(milliseconds: 250));
      // Navigate away mid-pause / animation
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  });

  group('v2.3.1 Hokm Illustrated Court Cards (J/Q/K) & Pip Layouts', () {
    testWidgets(
        'All 4 suits render K, Q, J court painters and A/2..10 pip painters cleanly',
        (WidgetTester tester) async {
      final cards = <HokmCard>[
        for (final suit in HokmSuit.values)
          for (final rank in [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14])
            HokmCard(suit: suit, rank: rank),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final card in cards)
                    HokmCardWidget(
                      card: card,
                      width: 55,
                      height: 82,
                      isTrump: card.suit == HokmSuit.hearts,
                      isLegal: card.rank.isEven,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HokmCardWidget), findsNWidgets(52));
      final courtPainters = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .where((cp) => cp.painter is HokmCourtPainter)
          .length;
      final pipPainters = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .where((cp) => cp.painter is HokmPipLayoutPainter)
          .length;
      expect(courtPainters, 12); // J, Q, K × 4 suits
      expect(pipPainters, 40); // A, 2..10 × 4 suits
      expect(tester.takeException(), isNull);
    });
  });

  group('v2.3.1 Zero Live BackdropFilter 120Hz Regression Guard', () {
    testWidgets(
        'LiquidGlassCard, LiquidGlassSheet, Hub sheets & UpdateDialog mount zero BackdropFilter',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      // Even with enableBlur: true passed by legacy callers, zero BackdropFilter mounts.
      await tester.pumpWidget(
        const MiniGameApp(
          home: Scaffold(
            body: Column(
              children: [
                LiquidGlassCard(enableBlur: true, child: Text('Card')),
                LiquidGlassSheet(enableBlur: true, child: Text('Sheet')),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BackdropFilter), findsNothing);

      // Hub + Announcements sheet + Stats sheet + Settings sheet
      await tester.pumpWidget(const MiniGameApp());
      await tester.pumpAndSettle();
      expect(find.byType(BackdropFilter), findsNothing);

      await tester.tap(find.byKey(const ValueKey('hub_announcements_button')));
      await tester.pumpAndSettle();
      expect(find.byType(BackdropFilter), findsNothing);
      await tester.tap(find.byKey(const ValueKey('announcements_close_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('hub_stats_button')));
      await tester.pumpAndSettle();
      expect(find.byType(BackdropFilter), findsNothing);
      await tester.tap(find.byKey(const ValueKey('stats_close_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('hub_settings_button')));
      await tester.pumpAndSettle();
      expect(find.byType(BackdropFilter), findsNothing);
      await tester.tap(find.byKey(const ValueKey('hub_settings_close_button')));
      await tester.pumpAndSettle();

      // UpdateAvailableDialog
      const info = ReleaseUpdateInfo(
        tagName: 'v2.3.1',
        version: SemVer(2, 3, 1),
        releaseNotes: 'Test release notes',
        apkFileName: 'mini-game-v2.3.1-arm64-v8a.apk',
        apkUrl:
            'https://github.com/mohammadmahrami/mini-game/releases/download/v2.3.1/mini-game-v2.3.1-arm64-v8a.apk',
        htmlUrl:
            'https://github.com/mohammadmahrami/mini-game/releases/tag/v2.3.1',
        apkSizeBytes: 12 * 1024 * 1024,
      );
      await tester.pumpWidget(
        const MiniGameApp(
          home: Scaffold(body: UpdateAvailableDialog(info: info)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });
}
