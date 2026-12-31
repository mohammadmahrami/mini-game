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

/// Live progress snapshot emitted during APK download (throttled for 60/120Hz UI).
class DownloadProgress {
  const DownloadProgress({
    required this.receivedBytes,
    required this.totalBytes,
    this.bytesPerSecond = 0.0,
  });

  final int receivedBytes;
  final int totalBytes;
  final double bytesPerSecond;

  double get fraction =>
      totalBytes > 0 ? (receivedBytes / totalBytes).clamp(0.0, 1.0) : 0.0;

  /// Human-readable downloaded / total size, e.g. `"8.4 / 18.4 MB"`.
  String get sizeLabel {
    final receivedMb = (receivedBytes / (1024 * 1024)).toStringAsFixed(1);
    if (totalBytes > 0) {
      final totalMb = (totalBytes / (1024 * 1024)).toStringAsFixed(1);
      return '$receivedMb / $totalMb MB';
    }
    return '$receivedMb MB';
  }

  /// Human-readable live throughput, e.g. `"4.2 MB/s"` or `"650 KB/s"`.
  String get speedLabel {
    if (bytesPerSecond <= 0) return '';
    if (bytesPerSecond >= 1024 * 1024) {
      return '${(bytesPerSecond / (1024 * 1024)).toStringAsFixed(1)} MB/s';
    }
    return '${(bytesPerSecond / 1024).round()} KB/s';
  }
}

/// Inclusive byte range (`start..end`) for parallel HTTP Range downloading.
class ByteRange {
  const ByteRange(this.start, this.end);

  final int start;
  final int end;

  int get length => end - start + 1;
  String get headerValue => 'bytes=$start-$end';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ByteRange && start == other.start && end == other.end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'ByteRange($start-$end)';
}

/// Splits [totalBytes] into up to [partCount] contiguous inclusive [ByteRange]s
/// covering `[0, totalBytes - 1]` with zero gaps and zero overlaps.
List<ByteRange> splitIntoByteRanges(int totalBytes, int partCount) {
  if (totalBytes <= 0 || partCount <= 0) return const [];
  final effectiveParts = partCount > totalBytes ? totalBytes : partCount;
  final baseSize = totalBytes ~/ effectiveParts;
  final remainder = totalBytes % effectiveParts;

  final ranges = <ByteRange>[];
  var offset = 0;
  for (var i = 0; i < effectiveParts; i++) {
    final size = baseSize + (i < remainder ? 1 : 0);
    final end = offset + size - 1;
    ranges.add(ByteRange(offset, end));
    offset = end + 1;
  }
  return ranges;
}

/// Throttles download progress callbacks and computes smoothed throughput so
/// high-speed chunk streams never flood Flutter's widget tree with `setState`.
class ProgressThrottler {
  ProgressThrottler({
    this.minIntervalMs = 150,
    this.minDeltaFraction = 0.015,
  });

  final int minIntervalMs;
  final double minDeltaFraction;

  int? _lastEmitMs;
  int _lastEmitBytes = 0;
  double _lastEmitFraction = -1.0;
  double _smoothedBps = 0.0;

  /// Returns a [DownloadProgress] if the update should be forwarded to UI,
  /// or `null` if it should be coalesced.
  DownloadProgress? record({
    required int receivedBytes,
    required int totalBytes,
    required int nowMs,
    bool force = false,
  }) {
    final fraction =
        totalBytes > 0 ? (receivedBytes / totalBytes).clamp(0.0, 1.0) : 0.0;
    final isComplete = totalBytes > 0 && receivedBytes >= totalBytes;

    if (_lastEmitMs == null) {
      _lastEmitMs = nowMs;
      _lastEmitBytes = receivedBytes;
      _lastEmitFraction = fraction;
      return DownloadProgress(
        receivedBytes: receivedBytes,
        totalBytes: totalBytes,
        bytesPerSecond: 0.0,
      );
    }

    final elapsedMs = nowMs - _lastEmitMs!;
    final deltaFraction = (fraction - _lastEmitFraction).abs();

    final shouldEmit = force ||
        isComplete ||
        elapsedMs >= minIntervalMs ||
        (deltaFraction >= minDeltaFraction && elapsedMs >= 50);

    if (!shouldEmit) return null;

    if (elapsedMs > 0) {
      final deltaBytes = receivedBytes - _lastEmitBytes;
      if (deltaBytes >= 0) {
        final instantBps = (deltaBytes * 1000.0) / elapsedMs;
        _smoothedBps = _smoothedBps <= 0
            ? instantBps
            : (_smoothedBps * 0.65) + (instantBps * 0.35);
      }
    }

    _lastEmitMs = nowMs;
    _lastEmitBytes = receivedBytes;
    _lastEmitFraction = fraction;

    return DownloadProgress(
      receivedBytes: receivedBytes,
      totalBytes: totalBytes,
      bytesPerSecond: _smoothedBps,
    );
  }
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

  /// Maximum accepted APK asset size (150 MB) to prevent resource exhaustion.
  static const int maxAllowedApkBytes = 150 * 1024 * 1024;

  static final RegExp _safeApkNamePattern =
      RegExp(r'^[a-zA-Z0-9._-]{1,160}\.apk$', caseSensitive: false);

  /// Validates that [fileName] is a safe single-segment `.apk` filename
  /// containing no path separators or `..` traversal sequences.
  static bool isSafeApkFileName(String? fileName) {
    if (fileName == null) return false;
    final trimmed = fileName.trim();
    if (trimmed.contains('..') ||
        trimmed.contains('/') ||
        trimmed.contains(r'\')) {
      return false;
    }
    return _safeApkNamePattern.hasMatch(trimmed);
  }

  /// Validates that [rawUrl] is a strict HTTPS URL restricted to allowlisted
  /// GitHub hosts and this repository's owner/repo namespace (plus GitHub's
  /// signed release asset CDN hosts).
  static bool isTrustedHttpsUrl(String? rawUrl, {bool restrictToGitHub = true}) {
    if (rawUrl == null || rawUrl.trim().isEmpty || rawUrl.length > 2048) {
      return false;
    }
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null ||
        uri.scheme.toLowerCase() != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        (uri.hasPort && uri.port != 443)) {
      return false;
    }
    if (uri.pathSegments.any((seg) => seg == '..')) {
      return false;
    }
    if (!restrictToGitHub) return true;

    final host = uri.host.toLowerCase();
    final pathLower = uri.path.toLowerCase();
    final owner = AppConfig.githubOwner.toLowerCase();
    final repo = AppConfig.githubRepo.toLowerCase();
    const legacyRepo = 'takht-e-jamshid';

    if (host == 'github.com') {
      return pathLower.startsWith('/$owner/$repo/') ||
          pathLower.startsWith('/$owner/$legacyRepo/') ||
          pathLower == '/$owner/$repo' ||
          pathLower == '/$owner/$legacyRepo';
    }
    if (host == 'api.github.com') {
      return pathLower.startsWith('/repos/$owner/$repo/') ||
          pathLower.startsWith('/repos/$owner/$legacyRepo/');
    }
    if (host == 'raw.githubusercontent.com') {
      return pathLower.startsWith('/$owner/$repo/') ||
          pathLower.startsWith('/$owner/$legacyRepo/');
    }
    if (host == 'objects.githubusercontent.com' ||
        host == 'release-assets.githubusercontent.com') {
      return uri.path.length > 1;
    }
    return false;
  }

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
        final rawName = (item['name'] as String?)?.trim() ?? '';
        final name = rawName.toLowerCase();
        final url = (item['browser_download_url'] as String?) ?? '';
        final size = (item['size'] as num?)?.toInt() ?? 0;
        if (!isTrustedHttpsUrl(url)) continue;
        if (size < 0 || size > maxAllowedApkBytes) continue;
        if (name == 'checksums.txt') {
          checksumsUrl = url;
        } else if (isSafeApkFileName(rawName)) {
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
    final rawHtmlUrl = json['html_url'] as String?;
    final htmlUrl = isTrustedHttpsUrl(rawHtmlUrl)
        ? rawHtmlUrl!
        : AppConfig.latestReleaseWebUrl;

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
