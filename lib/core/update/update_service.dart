import '../config/app_config.dart';
import '../storage/prefs_service.dart';
import 'update_backend_io.dart'
    if (dart.library.js_interop) 'update_backend_web.dart' as backend;
import 'update_models.dart';

export 'update_models.dart';

/// Outcome of a manual or automatic update check.
enum UpdateCheckStatus {
  unsupported,
  skippedCooldown,
  upToDate,
  updateAvailable,
  networkError,
}

class UpdateCheckResult {
  const UpdateCheckResult({
    required this.status,
    this.update,
  });

  final UpdateCheckStatus status;
  final ReleaseUpdateInfo? update;
}

/// Non-blocking GitHub Releases updater for Android with SHA-256 verification.
/// Disabled automatically on Web/PWA.
class UpdateService {
  UpdateService._();

  static final UpdateService instance = UpdateService._();

  static const String currentAppVersion = AppConfig.appVersion;
  static const Duration _autoCheckCooldown = Duration(minutes: 5);

  bool get isSupported => backend.isInAppUpdateSupported;

  /// Checks GitHub Releases for a newer version.
  /// When [manual] is false, enforces a 24-hour cooldown and silently ignores
  /// offline/timeout failures.
  Future<UpdateCheckResult> checkForUpdate({bool manual = false}) async {
    if (!backend.isInAppUpdateSupported) {
      return const UpdateCheckResult(status: UpdateCheckStatus.unsupported);
    }

    if (!manual) {
      final lastCheckMs = await PrefsService.instance.loadLastUpdateCheckMs();
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      if (lastCheckMs > 0 &&
          (nowMs - lastCheckMs) < _autoCheckCooldown.inMilliseconds) {
        return const UpdateCheckResult(
          status: UpdateCheckStatus.skippedCooldown,
        );
      }
    }

    final deviceInfo = await backend.fetchDeviceUpdateInfo();
    final installedStr =
        (deviceInfo?['versionName'] as String?) ?? currentAppVersion;
    final installedVersion =
        SemVer.tryParse(installedStr) ?? const SemVer(1, 4, 0);

    final abisRaw = deviceInfo?['supportedAbis'];
    final preferredAbis = (abisRaw is List && abisRaw.isNotEmpty)
        ? abisRaw.map((e) => e.toString()).toList()
        : const ['arm64-v8a', 'armeabi-v7a'];

    final releaseJson = await backend.fetchLatestReleaseJson(
      timeout: const Duration(seconds: 5),
    );
    if (releaseJson == null) {
      return const UpdateCheckResult(status: UpdateCheckStatus.networkError);
    }

    await PrefsService.instance.saveLastUpdateCheckMs(
      DateTime.now().millisecondsSinceEpoch,
    );

    final info = ReleaseUpdateInfo.fromGitHubJson(
      releaseJson,
      preferredAbis: preferredAbis,
    );
    if (info == null || !info.version.isNewerThan(installedVersion)) {
      return const UpdateCheckResult(status: UpdateCheckStatus.upToDate);
    }

    return UpdateCheckResult(
      status: UpdateCheckStatus.updateAvailable,
      update: info,
    );
  }

  Future<InstallAttemptResult> downloadAndInstall(
    ReleaseUpdateInfo info, {
    required void Function(DownloadProgress progress) onProgress,
    void Function(String phaseMessage)? onPhaseChanged,
  }) {
    return backend.downloadAndInstallApk(
      info,
      onProgress: onProgress,
      onPhaseChanged: onPhaseChanged,
    );
  }

  /// Resumes installing an already-verified cached APK (e.g. after returning
  /// from Android's unknown-sources permission screen).
  Future<InstallAttemptResult> resumeCachedInstall(String filePath) {
    return backend.installCachedApk(filePath);
  }
}
