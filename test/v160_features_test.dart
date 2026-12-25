import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persian_backgammon/core/config/app_config.dart';
import 'package:persian_backgammon/core/storage/prefs_service.dart';
import 'package:persian_backgammon/core/theme/app_theme.dart';
import 'package:persian_backgammon/core/update/update_models.dart';
import 'package:persian_backgammon/main.dart';

void main() {
  group('v1.6.0 Repo Branding & mini-game APK Parsing', () {
    test('AppConfig points to mini-game repository and URLs', () {
      expect(AppConfig.appName, 'Mini Game');
      final parsed = SemVer.tryParse(AppConfig.appVersion);
      expect(parsed, isNotNull);
      expect(parsed!.compareTo(const SemVer(1, 6, 0)), greaterThanOrEqualTo(0));
      expect(AppConfig.githubRepo, 'mini-game');
      expect(
        AppConfig.latestReleaseApiUrl,
        'https://api.github.com/repos/mohammadmahrami/mini-game/releases/latest',
      );
      expect(
        AppConfig.webAppUrl,
        'https://mohammadmahrami.github.io/mini-game/',
      );
    });

    test('ReleaseUpdateInfo & ChecksumVerifier handle mini-game-v*.apk assets',
        () {
      const hashArm64 =
          'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
      const hashV7a =
          'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb';

      final releaseJson = <String, dynamic>{
        'tag_name': 'v1.6.0',
        'draft': false,
        'prerelease': false,
        'body': 'Mini Game v1.6.0',
        'assets': [
          {
            'name': 'mini-game-v1.6.0-armeabi-v7a.apk',
            'size': 16100000,
            'browser_download_url':
                'https://github.com/mohammadmahrami/mini-game/releases/download/v1.6.0/mini-game-v1.6.0-armeabi-v7a.apk',
          },
          {
            'name': 'mini-game-v1.6.0-arm64-v8a.apk',
            'size': 18400000,
            'browser_download_url':
                'https://github.com/mohammadmahrami/mini-game/releases/download/v1.6.0/mini-game-v1.6.0-arm64-v8a.apk',
          },
          {
            'name': 'checksums.txt',
            'size': 180,
            'browser_download_url':
                'https://github.com/mohammadmahrami/mini-game/releases/download/v1.6.0/checksums.txt',
          },
        ],
      };

      final arm64Info = ReleaseUpdateInfo.fromGitHubJson(
        releaseJson,
        preferredAbis: const ['arm64-v8a', 'armeabi-v7a'],
      );
      expect(arm64Info, isNotNull);
      expect(arm64Info!.apkFileName, 'mini-game-v1.6.0-arm64-v8a.apk');
      expect(arm64Info.checksumsUrl, endsWith('/checksums.txt'));

      final v7aInfo = ReleaseUpdateInfo.fromGitHubJson(
        releaseJson,
        preferredAbis: const ['armeabi-v7a'],
      );
      expect(v7aInfo, isNotNull);
      expect(v7aInfo!.apkFileName, 'mini-game-v1.6.0-armeabi-v7a.apk');

      const checksumsRaw = '''
$hashArm64  mini-game-v1.6.0-arm64-v8a.apk
$hashV7a  mini-game-v1.6.0-armeabi-v7a.apk
''';
      final parsed = ChecksumVerifier.parseChecksumsTxt(checksumsRaw);
      expect(parsed[arm64Info.apkFileName], hashArm64);
      expect(parsed[v7aInfo.apkFileName], hashV7a);
    });
  });

  group('v1.6.0 Pure Black AMOLED Dark Mode', () {
    tearDown(() async {
      await PrefsService.instance.saveAmoledDark(false);
    });

    test('Persists and restores amoledDark via PrefsService', () async {
      expect(await PrefsService.instance.loadAmoledDark(), isFalse);

      await PrefsService.instance.saveAmoledDark(true);
      expect(await PrefsService.instance.loadAmoledDark(), isTrue);
      expect(
        (await PrefsService.instance.loadMatchPreferences()).amoledDark,
        isTrue,
      );

      await PrefsService.instance.saveAmoledDark(false);
      expect(await PrefsService.instance.loadAmoledDark(), isFalse);
    });

    test(
        'AMOLED dark produces pure black neutral surfaces while preserving every accent',
        () {
      for (final accent in AppAccentId.values) {
        final amoledTheme = buildAppTheme(
          Brightness.dark,
          accent,
          amoledDark: true,
        );
        final standardDark = buildAppTheme(
          Brightness.dark,
          accent,
          amoledDark: false,
        );
        final spec = AppAccents.of(accent);

        expect(amoledTheme.scaffoldBackgroundColor, const Color(0xFF000000));
        expect(amoledTheme.colorScheme.primary, spec.darkPrimary);
        expect(
          standardDark.scaffoldBackgroundColor,
          isNot(const Color(0xFF000000)),
        );
      }
    });

    testWidgets(
        'Hub Settings sheet toggles AMOLED pure black mode live without affecting accent',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() async {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        await PrefsService.instance.saveAmoledDark(false);
        await PrefsService.instance.saveAppThemeMode(ThemeMode.system);
        await PrefsService.instance.saveAppAccentId(AppAccentId.royalGold);
      });

      await tester.pumpWidget(
        const MiniGameApp(
          initialThemeMode: ThemeMode.dark,
          initialAccent: AppAccentId.lilacPurple,
          initialAmoledDark: false,
        ),
      );
      await tester.pumpAndSettle();

      var app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(
        app.darkTheme?.scaffoldBackgroundColor,
        isNot(const Color(0xFF000000)),
      );

      await tester.tap(find.byKey(const ValueKey('hub_settings_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('hub_amoled_dark_toggle')));
      await tester.pumpAndSettle();

      app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.darkTheme?.scaffoldBackgroundColor, const Color(0xFF000000));
      expect(
        app.darkTheme?.colorScheme.primary,
        AppAccents.lilacPurple.darkPrimary,
      );
    });
  });
}
