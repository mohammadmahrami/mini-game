import 'dart:io';

import 'package:chess/chess.dart' as ch;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persian_backgammon/core/announcements/announcement_models.dart';
import 'package:persian_backgammon/core/l10n/app_l10n.dart';
import 'package:persian_backgammon/core/sound/sound_service.dart';
import 'package:persian_backgammon/core/storage/prefs_service.dart';
import 'package:persian_backgammon/core/theme/app_theme.dart';
import 'package:persian_backgammon/games/chess/engine/chess_engine.dart';
import 'package:persian_backgammon/games/chess/ui/chess_screen.dart';
import 'package:persian_backgammon/main.dart';

void main() {
  group('v2.0.0 Chess Engine (Full Rules, Promotion, Checkmate, Save/Resume & AI)',
      () {
    test('Executes standard opening, Fool\'s Mate checkmate & undo cleanly', () {
      final ctrl = ChessGameController(vsAi: false);
      expect(ctrl.isWhiteTurn, isTrue);
      expect(ctrl.legalTargetsFrom('e2'), containsAll(['e3', 'e4']));

      // Fool's Mate: 1. f3 e5 2. g4 Qh4#
      expect(ctrl.makeMove('f2', 'f3'), isTrue);
      expect(ctrl.makeMove('e7', 'e5'), isTrue);
      expect(ctrl.makeMove('g2', 'g4'), isTrue);
      expect(ctrl.makeMove('d8', 'h4'), isTrue);

      expect(ctrl.inCheckmate, isTrue);
      expect(ctrl.isGameOver, isTrue);
      expect(ctrl.winner, ch.Color.BLACK);
      expect(ctrl.kingInCheckSquare, 'e1');

      // Undo reverses mate cleanly
      expect(ctrl.undo(), isTrue);
      expect(ctrl.isGameOver, isFalse);
    });

    test('Supports pawn promotion, castling, and JSON save/resume round-trip',
        () {
      // Promotion position: White pawn on a7 ready to promote on a8
      final promoCtrl = ChessGameController(
        vsAi: false,
        initialFen: '4k3/P7/8/8/8/8/8/4K3 w - - 0 1',
      );
      expect(promoCtrl.isPromotionMove('a7', 'a8'), isTrue);
      expect(promoCtrl.makeMove('a7', 'a8', promotion: 'q'), isTrue);
      expect(promoCtrl.pieceAt('a8')?.type, ch.PieceType.QUEEN);

      // Castling position: White king e1 + rook h1
      final castleCtrl = ChessGameController(
        vsAi: false,
        initialFen: 'r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1',
      );
      expect(castleCtrl.legalTargetsFrom('e1'), contains('g1'));
      expect(castleCtrl.makeMove('e1', 'g1'), isTrue);
      expect(castleCtrl.pieceAt('g1')?.type, ch.PieceType.KING);
      expect(castleCtrl.pieceAt('f1')?.type, ch.PieceType.ROOK);

      // Save & restore JSON
      final restored =
          ChessGameController.tryDecodeJson(castleCtrl.encodeJson());
      expect(restored, isNotNull);
      expect(restored!.pieceAt('g1')?.type, ch.PieceType.KING);
      expect(restored.pieceAt('f1')?.type, ch.PieceType.ROOK);
    });

    test('ChessAi returns valid legal moves across Easy, Medium & Hard', () {
      final ctrl = ChessGameController(vsAi: true);
      ctrl.makeMove('e2', 'e4');
      for (final diff in ChessDifficulty.values) {
        final move = ChessAi.chooseMoveForFen(ctrl.fen, difficulty: diff);
        expect(move, isNotNull);
        final sim = ChessGameController(initialFen: ctrl.fen);
        expect(
          sim.makeMove(move!['from']!, move['to']!, promotion: move['promotion']),
          isTrue,
        );
      }
    });
  });

  group('v2.0.0 Announcements, Unread Tracking & What\'s New Gate', () {
    test('Parses repo announcements.json cleanly and rejects invalid JSON', () {
      final raw = File('announcements.json').readAsStringSync();
      final items = AnnouncementItem.parseList(raw);
      expect(items.length, greaterThanOrEqualTo(2));
      expect(items.any((e) => e.id == 'v2.0.0-launch'), isTrue);
      expect(items.first.title(isEn: false), isNotEmpty);
      expect(items.first.title(isEn: true), isNotEmpty);

      expect(AnnouncementItem.parseList('not-json'), isEmpty);
      expect(AnnouncementItem.parseList(''), isEmpty);
    });

    test('WhatsNewGate triggers exactly once per version bump', () {
      expect(
        WhatsNewGate.shouldShow(currentVersion: '2.0.0', lastSeenVersion: null),
        isTrue,
      );
      expect(
        WhatsNewGate.shouldShow(
            currentVersion: '2.0.0', lastSeenVersion: '1.9.0'),
        isTrue,
      );
      expect(
        WhatsNewGate.shouldShow(
            currentVersion: '2.0.0', lastSeenVersion: '2.0.0'),
        isFalse,
      );
    });
  });

  group('v2.0.0 Widget Tests (Portrait Backgammon Lobby, Chess AI Cancel, Intro & Bell)',
      () {
    testWidgets(
        'Hub shows cold-start intro, Bell announcements, Chess & Portrait Takht-e Jamshid lobby',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        SoundService.instance.setMuted(false, persist: false);
        PrefsService.instance.saveAppLocale(AppLocale.fa);
      });

      await tester.pumpWidget(const MiniGameApp(showIntro: true));
      // Let 1.15s intro animation complete cleanly
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pumpAndSettle();

      // Dismiss one-time What's New dialog if shown
      final okBtn = find.byKey(const ValueKey('whats_new_ok_button'));
      if (okBtn.evaluate().isNotEmpty) {
        await tester.tap(okBtn);
        await tester.pumpAndSettle();
      }

      // Open Announcements sheet from Hub Bell icon
      expect(
        find.byKey(const ValueKey('hub_announcements_button')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('hub_announcements_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('announcements_close_button')));
      await tester.pumpAndSettle();

      // Open Takht-e Jamshid in PORTRAIT mode (390x844) without overflow!
      await tester.tap(find.byKey(const ValueKey('game_card_takht_e_jamshid')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('start_game_button')), findsOneWidget);
      expect(find.byKey(const ValueKey('mode_vs_ai')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('back_to_hub_button')));
      await tester.pumpAndSettle();

      // Open Chess lobby
      await tester.ensureVisible(find.byKey(const ValueKey('game_card_chess')));
      await tester.tap(find.byKey(const ValueKey('game_card_chess')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('chess_start_button')), findsOneWidget);
    });

    testWidgets(
        'Disposing ChessGameScreen during AI thinking pause cancels timer safely',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final ctrl = ChessGameController(vsAi: true, difficulty: ChessDifficulty.easy);
      ctrl.makeMove('e2', 'e4'); // Now Black (AI) to move!

      await tester.pumpWidget(
        AppThemeScope(
          themeMode: ThemeMode.dark,
          accentId: AppAccentId.royalGold,
          amoledDark: false,
          onSelectThemeMode: (_) {},
          onSelectAccent: (_) {},
          onToggleAmoledDark: (_) {},
          child: MaterialApp(
            home: ChessGameScreen(controller: ctrl),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      // Unmount mid-AI-thinking pause: must dispose cleanly with zero errors!
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1200));
    });
  });
}
