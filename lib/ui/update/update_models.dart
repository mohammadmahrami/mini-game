/// Semantic version representation (`major.minor.patch`) for reliable numeric
/// comparison of GitHub release tags against the installed app version.
class SemVer implements Comparable<SemVer> {
  const SemVer(this.major, this.minor, this.patch);

  final int major;
  final int minor;
  final int patch;

  /// Parses tags like `"v1.3.0"`, `"1.3.0+4"`, or `"v2.1"` into a [SemVer].
  /// Returns `null` if the string is not a valid numeric version.
  static SemVer? tryParse(String? raw) {
    if (raw == null) return null;
    var cleaned = raw.trim();
    if (cleaned.isEmpty) return null;
    if (cleaned.startsWith('v') || cleaned.startsWith('V')) {
      cleaned = cleaned.substring(1);
    }
    // Strip build metadata (+4) or prerelease (-beta.1) suffixes.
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
  });

  final String tagName;
  final SemVer version;
  final String releaseNotes;
  final String apkUrl;
  final String apkFileName;
  final int apkSizeBytes;
  final String htmlUrl;

  /// Parses GitHub's `/releases/latest` JSON payload and selects the best
  /// matching APK asset for [preferredAbis] (e.g. `['arm64-v8a', 'armeabi-v7a']`).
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
    for (final item in assetsRaw) {
      if (item is Map<String, dynamic>) {
        final name = (item['name'] as String?)?.toLowerCase() ?? '';
        final url = (item['browser_download_url'] as String?) ?? '';
        if (name.endsWith('.apk') && url.isNotEmpty) {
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
    final htmlUrl = (json['html_url'] as String?) ??
        'https://github.com/mohammadmahrami/takht-e-jamshid/releases/latest';

    return ReleaseUpdateInfo(
      tagName: tagName,
      version: version,
      releaseNotes: body.isEmpty ? 'بهبود عملکرد و رفع اشکال‌های جزئی.' : body,
      apkUrl: chosen['browser_download_url'] as String,
      apkFileName: chosen['name'] as String,
      apkSizeBytes: (chosen['size'] as num?)?.toInt() ?? 0,
      htmlUrl: htmlUrl,
    );
  }
}
