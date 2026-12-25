import 'update_models.dart';

/// On Web/PWA, APK updates are disabled so the browser Service Worker handles
/// seamless web updates automatically.
bool get isInAppUpdateSupported => false;

Future<Map<String, dynamic>?> fetchDeviceUpdateInfo() async => null;

Future<Map<String, dynamic>?> fetchLatestReleaseJson({
  Duration timeout = const Duration(seconds: 5),
}) async =>
    null;

Future<InstallAttemptResult> downloadAndInstallApk(
  ReleaseUpdateInfo info, {
  required void Function(DownloadProgress progress) onProgress,
  void Function(String phaseMessage)? onPhaseChanged,
}) async {
  throw UnsupportedError('In-app APK updates are only supported on Android.');
}

Future<InstallAttemptResult> installCachedApk(String filePath) async {
  throw UnsupportedError('In-app APK updates are only supported on Android.');
}
