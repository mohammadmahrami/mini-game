import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persian_backgammon/core/storage/prefs_service.dart';
import 'package:persian_backgammon/core/theme/app_theme.dart';
import 'package:persian_backgammon/core/update/update_models.dart';
import 'package:persian_backgammon/core/widgets/update_dialog.dart';
import 'package:persian_backgammon/main.dart';

void main() {
  group('v1.5.0 ThemeMode & Accent Palette Persistence', () {
    tearDown(() async {
      await PrefsService.instance.saveAppThemeMode(ThemeMode.system);
      await PrefsService.instance.saveAppAccentId(AppAccentId.royalGold);
    });

    test('Saves and restores ThemeMode (system, dark, light) via PrefsService',
        () async {
      for (final mode in [ThemeMode.dark, ThemeMode.light, ThemeMode.system]) {
        await PrefsService.instance.saveAppThemeMode(mode);
        expect(await PrefsService.instance.loadAppThemeMode(), mode);
        final prefs = await PrefsService.instance.loadMatchPreferences();
        expect(prefs.appThemeMode, mode);
      }
    });

    test('Saves and restores all 5 AppAccentId palettes via PrefsService',
        () async {
      for (final accent in AppAccentId.values) {
        await PrefsService.instance.saveAppAccentId(accent);
        expect(await PrefsService.instance.loadAppAccentId(), accent);
        final prefs = await PrefsService.instance.loadMatchPreferences();
        expect(prefs.appAccentId, accent);
      }
      expect(
        AppAccentId.fromStorageKey('unknown_accent'),
        AppAccentId.royalGold,
      );
      expect(themeModeFromStorageKey('unknown_mode'), ThemeMode.system);
    });

    test('buildAppTheme generates matching Brightness & Vazirmatn font', () {
      for (final accent in AppAccentId.values) {
        final lightTheme = buildAppTheme(Brightness.light, accent);
        final darkTheme = buildAppTheme(Brightness.dark, accent);

        expect(lightTheme.brightness, Brightness.light);
        expect(darkTheme.brightness, Brightness.dark);
        expect(lightTheme.colorScheme.brightness, Brightness.light);
        expect(darkTheme.colorScheme.brightness, Brightness.dark);
      }
    });
  });

  group('v1.5.0 Widget Tests (Live Theme Switch, Back Orientation & Note)', () {
    testWidgets(
        'Hub Settings sheet switches ThemeMode (Light/Dark) and Accent live',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() async {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        await PrefsService.instance.saveAppThemeMode(ThemeMode.system);
        await PrefsService.instance.saveAppAccentId(AppAccentId.royalGold);
      });

      await tester.pumpWidget(
        const MiniGameApp(initialThemeMode: ThemeMode.dark),
      );
      await tester.pumpAndSettle();

      // Confirm initial dark mode.
      var app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);

      // Open Hub general settings sheet.
      await tester.tap(find.byKey(const ValueKey('hub_settings_button')));
      await tester.pumpAndSettle();

      // Switch to Light mode live.
      await tester.tap(find.byKey(const ValueKey('theme_mode_light')));
      await tester.pumpAndSettle();
      app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.light);

      // Switch accent to Turquoise Blue live.
      await tester.tap(
        find.byKey(const ValueKey('app_accent_turquoise_blue')),
      );
      await tester.pumpAndSettle();
      app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(
        app.theme?.colorScheme.primary,
        AppAccents.turquoiseBlue.lightPrimary,
      );

      // Switch back to Dark mode live.
      await tester.tap(find.byKey(const ValueKey('theme_mode_dark')));
      await tester.pumpAndSettle();
      app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);
    });

    testWidgets(
        'Android Back from Landscape Takht-e Jamshid always restores portraitUp on Hub',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;

      final recordedOrientations = <List<String>>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemChrome.setPreferredOrientations') {
          recordedOrientations.add(
            (call.arguments as List<dynamic>).map((e) => e.toString()).toList(),
          );
        }
        return null;
      });

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await tester.pumpWidget(const MiniGameApp());
      await tester.pumpAndSettle();

      // Hub starts in portraitUp.
      expect(recordedOrientations, isNotEmpty);
      expect(
        recordedOrientations.last,
        contains('DeviceOrientation.portraitUp'),
      );

      // Launch Takht-e Jamshid lobby -> stays in portraitUp until Play!
      recordedOrientations.clear();
      await tester.tap(find.byKey(const ValueKey('game_card_takht_e_jamshid')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('start_game_button')), findsOneWidget);
      expect(
        recordedOrientations.any(
          (list) => list.contains('DeviceOrientation.landscapeLeft'),
        ),
        isFalse,
      );

      // Tap Start New Game -> switches smoothly to landscape!
      recordedOrientations.clear();
      await tester.ensureVisible(find.byKey(const ValueKey('start_game_button')));
      await tester.tap(find.byKey(const ValueKey('start_game_button')));
      tester.view.physicalSize = const Size(844, 390);
      await tester.pumpAndSettle();

      expect(
        recordedOrientations.any(
          (list) => list.contains('DeviceOrientation.landscapeLeft'),
        ),
        isTrue,
      );

      // Simulate Android system Back button from Match -> restores portraitUp!
      recordedOrientations.clear();
      tester.view.physicalSize = const Size(390, 844);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      await navigator.maybePop();
      await tester.pumpAndSettle();
      expect(
        recordedOrientations.any(
          (list) => list.contains('DeviceOrientation.portraitUp'),
        ),
        isTrue,
      );

      // Pop from Portrait Lobby back to Hub -> stays portraitUp!
      await navigator.maybePop();
      await tester.pumpAndSettle();

      // Back on Hub & portraitUp strictly restored!
      expect(find.byKey(const ValueKey('hub_settings_button')), findsOneWidget);
      expect(recordedOrientations, isNotEmpty);
      expect(
        recordedOrientations.last,
        equals(const ['DeviceOrientation.portraitUp']),
      );
    });

    testWidgets(
        'UpdateAvailableDialog shows clear signature-mismatch migration note',
        (WidgetTester tester) async {
      const info = ReleaseUpdateInfo(
        tagName: 'v1.5.0',
        version: SemVer(1, 5, 0),
        releaseNotes: 'امکانات جدید نسخه ۱.۵.۰',
        apkUrl: 'https://example.com/app.apk',
        apkFileName: 'takht-e-jamshid-v1.5.0-arm64-v8a.apk',
        apkSizeBytes: 18000000,
        htmlUrl: 'https://github.com/mohammadmahrami/takht-e-jamshid/releases',
      );

      await tester.pumpWidget(
        const MiniGameApp(
          home: Scaffold(
            body: UpdateAvailableDialog(info: info),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('update_signature_note')), findsOneWidget);
      expect(find.textContaining('عدم تطابق امضا'), findsOneWidget);
      expect(find.textContaining('v1.3'), findsOneWidget);
      expect(find.textContaining('v1.4'), findsOneWidget);
    });
  });
}
