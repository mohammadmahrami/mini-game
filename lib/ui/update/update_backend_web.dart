import 'update_models.dart';

/// On Web/PWA, APK updates are disabled so the browser Service Worker handles
/// seamless web updates automatically.
bool get isInAppUpdateSupported => false;

Future<Map<String, dynamic>?> fetchDeviceUpdateInfo() async => null;

Future<Map<String, dynamic>?> fetchLatestReleaseJson({
  Duration timeout = const Duration(seconds: 5),
}) async =>
    null;

Future<String> downloadAndInstallApk(
  ReleaseUpdateInfo info, {
  required void Function(double progress) onProgress,
}) async {
  throw UnsupportedError('In-app APK updates are only supported on Android.');
}
