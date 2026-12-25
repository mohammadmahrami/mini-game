import 'package:crypto/crypto.dart';

import '../config/app_config.dart';

/// Semantic version representation (`major.minor.patch`) for reliable numeric
/// comparison of GitHub release tags against the installed app version.
class SemVer implements Comparable<SemVer> {
  const SemVer(this.major, this.minor, this.patch);

  final int major;
  final int minor;
  final int patch;

  /// Parses tags like `"v1.4.0"`, `"1.4.0+5"`, or `"v2.1"` into a [SemVer].
  static SemVer? tryParse(String? raw) {
    if (raw == null) return null;
    var cleaned = raw.trim();
    if (cleaned.isEmpty) return null;
    if (cleaned.startsWith('v') || cleaned.startsWith('V')) {
      cleaned = cleaned.substring(1);
    }
    final plusIdx = cleaned.indexOf('+');
    if (plusIdx != -1) cleaned = cleaned.substring(0, plusIdx);
    final dashIdx = cleaned.indexOf('-');
    if (dashIdx != -1) cleaned = cleaned.substring(0, dashIdx);

    final parts = cleaned.split('.');
    if (parts.isEmpty || parts.length > 3) return null;
    final major = int.tryParse(parts[0]);
    final minor = parts.length > 1 ? int.tryParse(parts[1]) : 0;
    final patch = parts.length > 2 ? int.tryParse(parts[2]) : 0;
    if (major == null || minor == null || patch == null) return null;
    if (major < 0 || minor < 0 || patch < 0) return null;
    return SemVer(major, minor, patch);
  }

  bool isNewerThan(SemVer other) => compareTo(other) > 0;

  @override
  int compareTo(SemVer other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SemVer &&
          major == other.major &&
          minor == other.minor &&
          patch == other.patch;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}

/// Parses standard `sha256sum` (`checksums.txt`) output and verifies digests.
class ChecksumVerifier {
  const ChecksumVerifier._();

  static final RegExp _sha256HexPattern = RegExp(r'^[a-fA-F0-9]{64}$');

  /// Parses lines like:
  /// `<64-hex-hash>  takht-e-jamshid-v1.4.0-arm64-v8a.apk`
  /// or `<64-hex-hash> *takht-e-jamshid-v1.4.0-arm64-v8a.apk`
  /// into a map of `{filename: lowercaseSha256}`.
  static Map<String, String> parseChecksumsTxt(String content) {
    final result = <String, String>{};
    for (final rawLine in content.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      final parts = line.split(RegExp(r'\s+'));
      if (parts.length < 2) continue;
      final hash = parts[0].trim();
      if (!_sha256HexPattern.hasMatch(hash)) continue;
      var fileName = parts.sublist(1).join(' ').trim();
      if (fileName.startsWith('*')) {
        fileName = fileName.substring(1);
      }
      // Keep only the basename if a relative path was included.
      final slashIdx = fileName.lastIndexOf('/');
      if (slashIdx != -1) {
        fileName = fileName.substring(slashIdx + 1);
      }
      if (fileName.isNotEmpty) {
        result[fileName] = hash.toLowerCase();
      }
    }
    return result;
  }

  /// Computes lowercase SHA-256 hex digest of [bytes].
  static String sha256Hex(List<int> bytes) => sha256.convert(bytes).toString();

  /// Returns true iff [actualSha256] matches [expectedSha256] (case-insensitive,
  /// valid 64-character hex string).
  static bool matches(String actualSha256, String? expectedSha256) {
    if (expectedSha256 == null) return false;
    final cleanExpected = expectedSha256.trim().toLowerCase();
    final cleanActual = actualSha256.trim().toLowerCase();
    if (!_sha256HexPattern.hasMatch(cleanExpected) ||
        !_sha256HexPattern.hasMatch(cleanActual)) {
      return false;
    }
    return cleanActual == cleanExpected;
  }
}

/// Exception thrown when the downloaded APK fails SHA-256 integrity verification.
class ChecksumMismatchException implements Exception {
  const ChecksumMismatchException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Result of attempting to download/install an APK update.
class InstallAttemptResult {
  const InstallAttemptResult({
    required this.status,
    this.filePath,
  });

  /// `"STARTED"` or `"PERMISSION_REQUIRED"`.
  final String status;

  /// Local cached path of the verified APK so installation can resume after
  /// returning from Android's unknown-sources permission screen.
  final String? filePath;

  bool get needsPermission => status == 'PERMISSION_REQUIRED';
}

/// Parsed metadata for an available GitHub Release update.
class ReleaseUpdateInfo {
  const ReleaseUpdateInfo({
    required this.tagName,
    required this.version,
    required this.releaseNotes,
    required this.apkUrl,
    required this.apkFileName,
    required this.apkSizeBytes,
    required this.htmlUrl,
    this.checksumsUrl,
  });

  final String tagName;
  final SemVer version;
  final String releaseNotes;
  final String apkUrl;
  final String apkFileName;
  final int apkSizeBytes;
  final String htmlUrl;

  /// Optional download URL of `checksums.txt` attached to the GitHub Release.
  final String? checksumsUrl;

  /// Parses GitHub's `/releases/latest` JSON payload and selects the best
  /// matching APK asset for [preferredAbis] plus `checksums.txt` if present.
  static ReleaseUpdateInfo? fromGitHubJson(
    Map<String, dynamic> json, {
    List<String> preferredAbis = const ['arm64-v8a', 'armeabi-v7a'],
  }) {
    if (json['draft'] == true || json['prerelease'] == true) return null;
    final tagName = (json['tag_name'] as String?)?.trim();
    final version = SemVer.tryParse(tagName);
    if (tagName == null || version == null) return null;

    final assetsRaw = json['assets'];
    if (assetsRaw is! List) return null;

    final apkAssets = <Map<String, dynamic>>[];
    String? checksumsUrl;
    for (final item in assetsRaw) {
      if (item is Map<String, dynamic>) {
        final name = (item['name'] as String?)?.toLowerCase() ?? '';
        final url = (item['browser_download_url'] as String?) ?? '';
        if (url.isEmpty) continue;
        if (name == 'checksums.txt') {
          checksumsUrl = url;
        } else if (name.endsWith('.apk')) {
          apkAssets.add(item);
        }
      }
    }
    if (apkAssets.isEmpty) return null;

    Map<String, dynamic>? chosen;
    for (final abi in preferredAbis) {
      final abiLower = abi.toLowerCase();
      for (final asset in apkAssets) {
        final name = (asset['name'] as String).toLowerCase();
        if (name.contains(abiLower)) {
          chosen = asset;
          break;
        }
      }
      if (chosen != null) break;
    }
    chosen ??= apkAssets.first;

    final body = (json['body'] as String?)?.trim() ?? '';
    final htmlUrl =
        (json['html_url'] as String?) ?? AppConfig.latestReleaseWebUrl;

    return ReleaseUpdateInfo(
      tagName: tagName,
      version: version,
      releaseNotes: body.isEmpty ? 'بهبود عملکرد و رفع اشکال‌های جزئی.' : body,
      apkUrl: chosen['browser_download_url'] as String,
      apkFileName: chosen['name'] as String,
      apkSizeBytes: (chosen['size'] as num?)?.toInt() ?? 0,
      htmlUrl: htmlUrl,
      checksumsUrl: checksumsUrl,
    );
  }
}
