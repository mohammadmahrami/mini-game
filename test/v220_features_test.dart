import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persian_backgammon/core/l10n/app_l10n.dart';
import 'package:persian_backgammon/core/sound/sound_service.dart';
import 'package:persian_backgammon/core/stats/stats_service.dart';
import 'package:persian_backgammon/core/storage/prefs_service.dart';
import 'package:persian_backgammon/core/theme/app_theme.dart';
import 'package:persian_backgammon/core/widgets/liquid_glass.dart';
import 'package:persian_backgammon/games/game_2048/engine/game_2048_engine.dart';
import 'package:persian_backgammon/games/hokm/engine/hokm_engine.dart';
import 'package:persian_backgammon/hub/game_registry.dart';
import 'package:persian_backgammon/main.dart';

void main() {
  group('v2.2.0 Persian Hokm Engine & AI', () {
    test('Deals 5 cards, sets Hokm, deals remaining 8 (13 total) & follows suit',
        () {
      final ctrl = HokmController(targetRounds: 7, initialHakem: 0);
      expect(ctrl.phase, HokmPhase.choosingHokm);
      expect(ctrl.handOf(0).length, 5);
      expect(ctrl.handOf(1).length, 5);

      expect(ctrl.chooseHokm(HokmSuit.hearts), isTrue);
      expect(ctrl.phase, HokmPhase.playing);
      expect(ctrl.hokmSuit, HokmSuit.hearts);
      expect(ctrl.handOf(0).length, 13);
      expect(ctrl.handOf(2).length, 13);

      // Lead card must be legal
      final lead = ctrl.legalCardsFor(0).first;
      expect(ctrl.playCard(lead), isNull);
      expect(ctrl.currentSeat, 1);

      // Follow-suit rule check: all legal cards match lead suit if player holds it
      final p1Legal = ctrl.legalCardsFor(1);
      final p1Matching =
          ctrl.handOf(1).where((c) => c.suit == lead.suit).toList();
      if (p1Matching.isNotEmpty) {
        expect(p1Legal.every((c) => c.suit == lead.suit), isTrue);
      }

      // JSON save & restore
      final restored = HokmController.tryDecodeJson(ctrl.encodeJson());
      expect(restored, isNotNull);
      expect(restored!.hokmSuit, HokmSuit.hearts);
      expect(restored.currentTrick.length, 1);
    });

    test('resolveTrickWinner enforces trump (Hokm) over higher lead suit', () {
      const trick = [
        TrickCard(seat: 0, card: HokmCard(suit: HokmSuit.spades, rank: 14)),
        TrickCard(seat: 1, card: HokmCard(suit: HokmSuit.hearts, rank: 2)),
        TrickCard(seat: 2, card: HokmCard(suit: HokmSuit.spades, rank: 13)),
        TrickCard(seat: 3, card: HokmCard(suit: HokmSuit.diamonds, rank: 14)),
      ];
      expect(HokmController.resolveTrickWinner(trick, HokmSuit.hearts), 1);
      expect(HokmController.resolveTrickWinner(trick, HokmSuit.clubs), 0);
    });

    test('HokmAi chooses strongest suit & plays valid legal card', () {
      final ctrl = HokmController(initialHakem: 0);
      final suit = HokmAi.chooseHokmSuit(ctrl.handOf(0));
      expect(ctrl.chooseHokm(suit), isTrue);
      final picked = HokmAi.chooseCard(ctrl);
      expect(ctrl.legalCardsFor(0), contains(picked));
    });
  });

  group('v2.2.0 Offline 2048 Engine', () {
    test('Merges matching tiles, updates score & bestScore, and supports undo',
        () {
      final ctrl = Game2048Controller(spawnInitial: false);
      ctrl.loadGridForTest([
        [2, 2, 4, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ]);

      expect(ctrl.move(MoveDirection.left), isTrue);
      expect(ctrl.cellAt(0, 0), 4);
      expect(ctrl.cellAt(0, 1), 4);
      expect(ctrl.score, 4);
      expect(ctrl.bestScore, 4);
      expect(ctrl.canUndo, isTrue);

      expect(ctrl.undo(), isTrue);
      expect(ctrl.score, 0);
      expect(ctrl.cellAt(0, 0), 2);
      expect(ctrl.cellAt(0, 1), 2);

      // JSON round-trip
      final restored = Game2048Controller.tryDecodeJson(ctrl.encodeJson());
      expect(restored, isNotNull);
      expect(restored!.cellAt(0, 2), 4);
    });
  });

  group('v2.2.0 Favorites & Backup/Restore JSON', () {
    test('Favorites persist and export/import backup restores cleanly',
        () async {
      await PrefsService.instance.saveFavoriteGameIds({'hokm', 'chess'});
      await StatsService.instance.resetAll();
      await StatsService.instance.recordGame('hokm', won: true);
      await PrefsService.instance.save2048BestScore(512);

      final backup = await PrefsService.instance.exportBackupJson();

      await PrefsService.instance.saveFavoriteGameIds({});
      await StatsService.instance.resetAll();
      await PrefsService.instance.save2048BestScore(0);

      final ok = await PrefsService.instance.importBackupJson(backup);
      expect(ok, isTrue);
      expect(await PrefsService.instance.loadFavoriteGameIds(), {'hokm', 'chess'});
      expect(await PrefsService.instance.load2048BestScore(), 512);
      final stats = await StatsService.instance.load();
      expect(stats.entryFor('hokm').wins, 1);
    });
  });

  group('v2.2.0 Liquid Glass Hub Widget Tests (8 Active Games)', () {
    testWidgets('Hub shows all 8 games and opens Hokm & 2048 cleanly',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        SoundService.instance.setMuted(false, persist: false);
        PrefsService.instance.saveAppLocale(AppLocale.fa);
      });

      expect(GameRegistry.availableGames.length, 8);

      await tester.pumpWidget(const MiniGameApp(initialLocale: AppLocale.fa));
      await tester.pumpAndSettle();

      expect(find.text('حکم'), findsOneWidget);
      expect(find.text('2048'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('game_card_hokm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('hokm_start_button')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('hokm_back_button')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const ValueKey('game_card_game_2048')));
      await tester.tap(find.byKey(const ValueKey('game_card_game_2048')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('g2048_restart_button')), findsOneWidget);
    });

    testWidgets(
        'Liquid Blue theme renders LiquidGlassBackdrop & translucent sheet',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() async {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        await PrefsService.instance.saveAppAccentId(AppAccentId.liquidBlue);
        await PrefsService.instance.saveAppThemeMode(ThemeMode.system);
      });

      await tester.pumpWidget(
        const MiniGameApp(
          initialThemeMode: ThemeMode.light,
          initialAccent: AppAccentId.liquidBlue,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LiquidGlassBackdrop), findsOneWidget);
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.theme?.colorScheme.primary, AppAccents.liquidBlue.lightPrimary);

      await tester.tap(find.byKey(const ValueKey('hub_settings_button')));
      await tester.pumpAndSettle();
      expect(find.byType(LiquidGlassSheet), findsOneWidget);
      expect(find.byKey(const ValueKey('app_accent_liquid_blue')), findsOneWidget);
    });
  });
}
