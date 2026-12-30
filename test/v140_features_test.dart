import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persian_backgammon/core/config/app_config.dart';
import 'package:persian_backgammon/core/sound/sound_service.dart';
import 'package:persian_backgammon/core/update/update_models.dart';
import 'package:persian_backgammon/hub/game_registry.dart';
import 'package:persian_backgammon/main.dart';

void main() {
  group('v1.4.0 SHA-256 Checksum Parsing & Verification', () {
    test('parseChecksumsTxt parses standard sha256sum lines cleanly', () {
      const hashArm64 =
          'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855';
      const hashV7a =
          'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad';
      const raw = '''
# SHA-256 checksums for v1.4.0
$hashArm64  takht-e-jamshid-v1.4.0-arm64-v8a.apk
$hashV7a *release-assets/takht-e-jamshid-v1.4.0-armeabi-v7a.apk
not-a-valid-hash  broken.apk
''';

      final parsed = ChecksumVerifier.parseChecksumsTxt(raw);
      expect(parsed.length, 2);
      expect(parsed['takht-e-jamshid-v1.4.0-arm64-v8a.apk'], hashArm64);
      expect(parsed['takht-e-jamshid-v1.4.0-armeabi-v7a.apk'], hashV7a);
    });

    test('sha256Hex & matches verify valid bytes and reject tampered bytes',
        () {
      // Standard FIPS 180-4 test vector for "abc".
      const expectedAbc =
          'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad';
      final actualAbc = ChecksumVerifier.sha256Hex(utf8.encode('abc'));
      final tampered = ChecksumVerifier.sha256Hex(utf8.encode('abd'));

      expect(actualAbc, expectedAbc);
      expect(ChecksumVerifier.matches(actualAbc, expectedAbc), isTrue);
      expect(
        ChecksumVerifier.matches(actualAbc, expectedAbc.toUpperCase()),
        isTrue,
      );
      expect(ChecksumVerifier.matches(tampered, expectedAbc), isFalse);
      expect(ChecksumVerifier.matches(actualAbc, null), isFalse);
      expect(ChecksumVerifier.matches(actualAbc, 'short-invalid'), isFalse);
    });

    test('ReleaseUpdateInfo extracts checksums.txt download URL when present',
        () {
      final json = <String, dynamic>{
        'tag_name': 'v1.5.0',
        'draft': false,
        'prerelease': false,
        'body': 'نسخه جدید',
        'assets': [
          {
            'name': 'takht-e-jamshid-v1.5.0-arm64-v8a.apk',
            'size': 18000000,
            'browser_download_url':
                'https://github.com/mohammadmahrami/mini-game/releases/download/v1.5.0/takht-e-jamshid-v1.5.0-arm64-v8a.apk',
          },
          {
            'name': 'checksums.txt',
            'size': 210,
            'browser_download_url':
                'https://github.com/mohammadmahrami/mini-game/releases/download/v1.5.0/checksums.txt',
          },
        ],
      };

      final info = ReleaseUpdateInfo.fromGitHubJson(json);
      expect(info, isNotNull);
      expect(
        info!.checksumsUrl,
        'https://github.com/mohammadmahrami/mini-game/releases/download/v1.5.0/checksums.txt',
      );
      expect(info.apkFileName, 'takht-e-jamshid-v1.5.0-arm64-v8a.apk');
    });
  });

  group('v1.4.0 GameRegistry', () {
    test('Registers all 8 offline games as active in v2.2.0', () {
      expect(GameRegistry.games.length, 8);
      expect(GameRegistry.availableGames.length, 8);
      expect(GameRegistry.upcomingGames, isEmpty);

      final takht = GameRegistry.findById('takht_e_jamshid');
      expect(takht, isNotNull);
      expect(takht!.titleFa, 'تخت جمشید');
      expect(takht.isAvailable, isTrue);
      expect(takht.orientation, GameOrientation.portrait);
      expect(takht.builder, isNotNull);

      for (final id in [
        'hokm',
        'chess',
        'game_2048',
        'snakes_and_ladders',
        'mensch',
        'connect_four',
        'othello',
      ]) {
        final g = GameRegistry.findById(id);
        expect(g, isNotNull);
        expect(g!.isAvailable, isTrue);
        expect(g.orientation, GameOrientation.portrait);
        expect(g.builder, isNotNull);
      }

      expect(GameRegistry.findById('ludo_mench')?.id, 'mensch');
      expect(GameRegistry.findById('nonexistent_game'), isNull);
    });
  });

  group('v1.4.0 Portrait Mini Game Hub Widget Tests', () {
    testWidgets(
        'Portrait Hub displays Mini Game branding, Takht-e Jamshid, upcoming cards & opens game',
        (WidgetTester tester) async {
      // Simulate portrait phone screen (390x844).
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        SoundService.instance.setMuted(false, persist: false);
      });

      await tester.pumpWidget(const MiniGameApp());
      await tester.pumpAndSettle();

      expect(find.text(AppConfig.appName), findsOneWidget);
      expect(find.text('تخت جمشید'), findsOneWidget);
      expect(find.text('مار و پله'), findsOneWidget);
      expect(find.text('منچ'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('game_card_takht_e_jamshid')),
        findsOneWidget,
      );

      // Open Hub general settings sheet and verify global controls exist.
      await tester.tap(find.byKey(const ValueKey('hub_settings_button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('hub_settings_haptics_toggle')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('hub_settings_close_button')));
      await tester.pumpAndSettle();

      // Switch to landscape before opening Takht-e Jamshid (matching real OS switch).
      tester.view.physicalSize = const Size(844, 390);
      await tester.tap(find.byKey(const ValueKey('game_card_takht_e_jamshid')));
      await tester.pumpAndSettle();

      // Verify Takht-e Jamshid lobby opened with Back-to-Hub button.
      expect(find.byKey(const ValueKey('start_game_button')), findsOneWidget);
      expect(find.byKey(const ValueKey('back_to_hub_button')), findsOneWidget);

      // Return to Portrait Hub.
      tester.view.physicalSize = const Size(390, 844);
      await tester.tap(find.byKey(const ValueKey('back_to_hub_button')));
      await tester.pumpAndSettle();
      expect(find.text(AppConfig.appName), findsOneWidget);
    });
  });
}
