import 'dart:math';

import 'package:chess/chess.dart' as ch;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persian_backgammon/core/ai/ai_pacing.dart';
import 'package:persian_backgammon/core/theme/app_theme.dart';
import 'package:persian_backgammon/core/update/update_models.dart';
import 'package:persian_backgammon/games/chess/engine/chess_engine.dart';
import 'package:persian_backgammon/games/chess/ui/chess_screen.dart';
import 'package:persian_backgammon/games/chess/ui/chess_style.dart';

void main() {
  group('v2.1.0 Security Hardening', () {
    test('Accepts only trusted HTTPS GitHub URLs in updater', () {
      expect(
        ReleaseUpdateInfo.isTrustedHttpsUrl(
          'https://github.com/mohammadmahrami/mini-game/releases/download/v2.1.0/app.apk',
        ),
        isTrue,
      );
      expect(
        ReleaseUpdateInfo.isTrustedHttpsUrl(
          'https://objects.githubusercontent.com/some/path/app.apk',
        ),
        isTrue,
      );
      // Rejects HTTP downgrade and untrusted hosts
      expect(
        ReleaseUpdateInfo.isTrustedHttpsUrl(
          'http://github.com/mohammadmahrami/mini-game/releases/download/v2.1.0/app.apk',
        ),
        isFalse,
      );
      expect(
        ReleaseUpdateInfo.isTrustedHttpsUrl('https://evil.example.com/app.apk'),
        isFalse,
      );
      expect(ReleaseUpdateInfo.isTrustedHttpsUrl(''), isFalse);
      expect(ReleaseUpdateInfo.isTrustedHttpsUrl(null), isFalse);
    });

    test('Rejects oversized or malformed saved Chess JSON cleanly', () {
      expect(ChessGameController.tryDecodeJson('not-json'), isNull);
      expect(ChessGameController.tryDecodeJson('{"fen": 123}'), isNotNull);
      expect(ChessGameController.tryDecodeJson('x' * 20000), isNull);
    });
  });

  group('v2.1.0 Human-like AI Pacing', () {
    test('Chess think delays scale naturally by difficulty and tension', () {
      final rng = Random(42);
      for (var i = 0; i < 30; i++) {
        final easy = AiPacing.chessThinkDelay(
          difficultyKey: 'easy',
          random: rng,
        );
        final med = AiPacing.chessThinkDelay(
          difficultyKey: 'medium',
          random: rng,
        );
        final hard = AiPacing.chessThinkDelay(
          difficultyKey: 'hard',
          random: rng,
        );
        final checkHard = AiPacing.chessThinkDelay(
          difficultyKey: 'hard',
          inCheck: true,
          random: rng,
        );

        expect(easy.inMilliseconds, inInclusiveRange(1250, 1950));
        expect(med.inMilliseconds, inInclusiveRange(1550, 2550));
        expect(hard.inMilliseconds, inInclusiveRange(1900, 3100));
        expect(checkHard.inMilliseconds, inInclusiveRange(2160, 3480));
      }

      final openingAvg = List.generate(
            50,
            (i) => AiPacing.chessThinkDelay(
              difficultyKey: 'medium',
              isOpening: true,
              random: Random(i),
            ).inMilliseconds,
          ).reduce((a, b) => a + b) /
          50;
      final midgameAvg = List.generate(
            50,
            (i) => AiPacing.chessThinkDelay(
              difficultyKey: 'medium',
              isOpening: false,
              random: Random(i),
            ).inMilliseconds,
          ).reduce((a, b) => a + b) /
          50;
      expect(openingAvg, lessThan(midgameAvg));
    });

    test('All mini-game AI pacing helpers stay within natural human bounds', () {
      final rng = Random(7);
      for (var i = 0; i < 20; i++) {
        expect(AiPacing.backgammonOpeningRoll(random: rng).inMilliseconds,
            inInclusiveRange(1250, 1650));
        expect(AiPacing.backgammonRoll(random: rng).inMilliseconds,
            inInclusiveRange(1300, 1800));
        expect(AiPacing.backgammonMove(random: rng).inMilliseconds,
            inInclusiveRange(900, 1400));
        expect(AiPacing.othelloMove(random: rng).inMilliseconds,
            inInclusiveRange(1250, 2150));
        expect(AiPacing.connectFourMove(random: rng).inMilliseconds,
            inInclusiveRange(1200, 2050));
        expect(AiPacing.menschRoll(random: rng).inMilliseconds,
            inInclusiveRange(1200, 1700));
        expect(AiPacing.menschMove(random: rng).inMilliseconds,
            inInclusiveRange(900, 1400));
        expect(AiPacing.snakesRoll(random: rng).inMilliseconds,
            inInclusiveRange(1200, 1700));
      }
    });
  });

  group('v2.1.0 Opening Book, Player Color & Material Balance', () {
    test('Opening book returns verified legal moves & respects humanColor JSON', () {
      final ctrl = ChessGameController(
        vsAi: true,
        difficulty: ChessDifficulty.medium,
        humanColor: ch.Color.BLACK,
      );
      expect(ctrl.humanColor, ch.Color.BLACK);
      expect(ctrl.aiColor, ch.Color.WHITE);
      expect(ctrl.isHumanTurn, isFalse);

      final aiMove = ChessAi.chooseMoveForFen(
        ctrl.fen,
        difficulty: ChessDifficulty.hard,
        uciHistory: ctrl.uciHistory,
        random: Random(1),
      );
      expect(aiMove, isNotNull);
      expect(ctrl.makeMove(aiMove!['from']!, aiMove['to']!), isTrue);
      expect(ctrl.uciHistory.length, 1);

      final restored = ChessGameController.tryDecodeJson(ctrl.encodeJson());
      expect(restored, isNotNull);
      expect(restored!.humanColor, ch.Color.BLACK);
      expect(restored.uciHistory, ctrl.uciHistory);

      // Undo reverts cleanly
      expect(ctrl.undo(), isTrue);
      expect(ctrl.uciHistory, isEmpty);
    });

    test('Storage keys round-trip cleanly for all styles, colors & boards', () {
      for (final s in ChessPieceStyle.values) {
        expect(ChessPieceStyle.fromStorageKey(s.storageKey), s);
      }
      expect(
        ChessPieceStyle.fromStorageKey('unknown'),
        ChessPieceStyle.military,
      );

      for (final p in ChessPieceColorSet.values) {
        expect(ChessPieceColorSet.fromStorageKey(p.storageKey), p);
      }
      expect(
        ChessPieceColorSet.fromStorageKey('unknown'),
        ChessPieceColorSet.ivoryEbony,
      );

      for (final t in ChessBoardTheme.values) {
        expect(ChessBoardTheme.fromStorageKey(t.storageKey), t);
      }
      expect(
        ChessBoardTheme.fromStorageKey('unknown'),
        ChessBoardTheme.modernEmerald,
      );
    });

    test('Computes exact material advantage and move counts', () {
      final start = ChessGameController(vsAi: false);
      expect(start.materialAdvantageFor(ch.Color.WHITE), 0);
      expect(start.materialAdvantageFor(ch.Color.BLACK), 0);
      expect(start.halfMoveCount, 0);
      expect(start.allLegalMoveCount, 20);

      final imbalanced = ChessGameController(
        vsAi: false,
        initialFen: '4k3/8/8/8/8/8/3Q4/4K3 w - - 0 1',
      );
      expect(imbalanced.materialAdvantageFor(ch.Color.WHITE), 9);
      expect(imbalanced.materialAdvantageFor(ch.Color.BLACK), -9);
    });
  });

  group('v2.1.0 Chess Widget Tests', () {
    testWidgets(
        'Lobby & active game style picker, side selector & hint button work cleanly',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        AppThemeScope(
          themeMode: ThemeMode.light,
          accentId: AppAccentId.royalGold,
          amoledDark: false,
          onSelectThemeMode: (_) {},
          onSelectAccent: (_) {},
          onToggleAmoledDark: (_) {},
          child: const MaterialApp(
            home: ChessEntryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Side selector exists in lobby
      expect(find.byKey(const ValueKey('chess_side_white')), findsOneWidget);
      expect(find.byKey(const ValueKey('chess_side_black')), findsOneWidget);
      expect(find.byKey(const ValueKey('chess_side_random')), findsOneWidget);

      // Open style picker from lobby
      await tester.tap(find.byKey(const ValueKey('chess_lobby_style_button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('chess_piece_style_military')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('chess_piece_style_royal')));
      await tester.pumpAndSettle();
      await tester
          .tap(find.byKey(const ValueKey('chess_piece_color_gold_navy')));
      await tester.pumpAndSettle();
      final turquoiseKey = const ValueKey('chess_board_theme_turquoise');
      await tester.ensureVisible(find.byKey(turquoiseKey));
      await tester.tap(find.byKey(turquoiseKey));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('chess_style_done_button')));
      await tester.pumpAndSettle();

      expect(find.text('سلطنتی'), findsOneWidget);
      expect(find.text('طلا و لاجورد'), findsOneWidget);
      expect(find.text('کاشی فیروزه'), findsOneWidget);

      // Start game and verify Hint button + legal dots render
      await tester.tap(find.byKey(const ValueKey('chess_start_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('chess_hint_button')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('chess_sq_d2')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('chess_target_d3')), findsOneWidget);
      expect(find.byKey(const ValueKey('chess_target_d4')), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
