import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persian_backgammon/core/haptics/haptics_service.dart';
import 'package:persian_backgammon/core/l10n/app_l10n.dart';
import 'package:persian_backgammon/core/sound/sound_service.dart';
import 'package:persian_backgammon/core/stats/stats_service.dart';
import 'package:persian_backgammon/core/storage/prefs_service.dart';
import 'package:persian_backgammon/core/theme/board_theme.dart';
import 'package:persian_backgammon/core/theme/theme.dart';
import 'package:persian_backgammon/core/utils/persian_text.dart';
import 'package:persian_backgammon/games/takht_e_jamshid/engine/engine.dart';
import 'package:persian_backgammon/games/takht_e_jamshid/ui/screens/game_screen.dart';
import 'package:persian_backgammon/hub/game_registry.dart';
import 'package:persian_backgammon/main.dart';

void main() {
  group('v1.8.0 Localization (FA/EN) & Always-English Digits (0-9)', () {
    test('formatDigits always outputs Western English digits (0-9)', () {
      expect(formatDigits(0), '0');
      expect(formatDigits(15), '15');
      expect(formatDigits(100), '100');
      expect(formatDigits(2026), '2026');
    });

    test('AppLocale & PrefsService persist FA/EN selection cleanly', () async {
      await PrefsService.instance.saveAppLocale(AppLocale.en);
      expect(await PrefsService.instance.loadAppLocale(), AppLocale.en);
      expect(AppLocale.en.direction, TextDirection.ltr);

      await PrefsService.instance.saveAppLocale(AppLocale.fa);
      expect(await PrefsService.instance.loadAppLocale(), AppLocale.fa);
      expect(AppLocale.fa.direction, TextDirection.rtl);
    });

    test('GameRegistry normalizes unified mensch ID and legacy ludo_mench alias',
        () {
      final mensch = GameRegistry.findById('mensch');
      final legacy = GameRegistry.findById('ludo_mench');
      expect(mensch, isNotNull);
      expect(legacy, isNotNull);
      expect(mensch!.id, 'mensch');
      expect(legacy!.id, 'mensch');
    });
  });

  group('v1.8.0 Haptics & Offline Local Stats Persistence', () {
    test('HapticsService persists on/off toggle via PrefsService', () async {
      HapticsService.instance.setEnabled(false);
      expect(HapticsService.instance.isEnabled, isFalse);
      expect(await PrefsService.instance.loadHapticsEnabled(), isFalse);

      HapticsService.instance.setEnabled(true);
      expect(HapticsService.instance.isEnabled, isTrue);
      expect(await PrefsService.instance.loadHapticsEnabled(), isTrue);
    });

    test('StatsService records wins, normalizes legacy key & resets cleanly',
        () async {
      await StatsService.instance.resetAll();
      await StatsService.instance.recordGame('takht_e_jamshid', won: true);
      await StatsService.instance.recordGame('snakes_and_ladders', won: false);
      await StatsService.instance.recordGame('ludo_mench', won: true);

      final loaded = await StatsService.instance.load();
      expect(loaded.totalPlayed, 3);
      expect(loaded.totalWins, 2);
      expect(loaded.entryFor('takht_e_jamshid').wins, 1);
      expect(loaded.entryFor('snakes_and_ladders').played, 1);
      expect(loaded.entryFor('snakes_and_ladders').wins, 0);
      expect(loaded.entryFor('mensch').wins, 1);

      await StatsService.instance.resetAll();
      final cleared = await StatsService.instance.load();
      expect(cleared.totalPlayed, 0);
      expect(cleared.totalWins, 0);
    });
  });

  group('v1.8.0 Takht-e Jamshid Single-Tap Quick Move', () {
    testWidgets(
        'Tapping a checker with exactly 1 legal move executes it immediately',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      // Custom position: White has 1 checker at point 10 (index 9) with die [1],
      // so point 9 has EXACTLY ONE legal move (9 -> 8).
      final pts = List<int>.filled(24, 0);
      pts[9] = 1;
      pts[20] = -1;
      final board = BoardState(points: pts);
      final game = BackgammonGameController(
        initialBoard: board,
        startingPlayer: Player.white,
      );
      game.rollDice(die1: 1, die2: 1);
      // Block destination for die 1? No, we want exactly 1 legal move from point 9.
      // With remainingDice [1,1,1,1], distinct legal moves from 9 are only (9 -> 8)!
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
              autoMoveSingle: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Single tap on point_9 moves checker immediately to point 8!
      await tester.tap(find.byKey(const ValueKey('point_9')));
      await tester.pumpAndSettle();

      expect(game.board.points[9], 0);
      expect(game.board.points[8], 1);
    });
  });

  group('v1.8.0 Hub Widget Tests (FA RTL & EN LTR + Stats Sheet)', () {
    testWidgets('Hub switches live between Persian RTL and English LTR',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        SoundService.instance.setMuted(false, persist: false);
        PrefsService.instance.saveAppLocale(AppLocale.fa);
      });

      await tester.pumpWidget(const MiniGameApp(initialLocale: AppLocale.fa));
      await tester.pumpAndSettle();

      // Verify Persian RTL initially
      expect(find.text('بازی‌های آماده'), findsOneWidget);
      expect(find.text('تخت جمشید'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.text('بازی‌های آماده'))),
        TextDirection.rtl,
      );

      // Open settings and switch to English (LTR)
      await tester.tap(find.byKey(const ValueKey('hub_settings_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('hub_settings_close_button')));
      await tester.pumpAndSettle();

      expect(find.text('Available Games'), findsOneWidget);
      expect(find.text('Takht-e Jamshid'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.text('Available Games'))),
        TextDirection.ltr,
      );

      // Open Offline Stats sheet and verify English digits & labels
      await tester.tap(find.byKey(const ValueKey('hub_stats_button')));
      await tester.pumpAndSettle();
      expect(find.text('Offline Stats'), findsOneWidget);
      expect(find.text('Total Games'), findsOneWidget);
    });
  });
}
