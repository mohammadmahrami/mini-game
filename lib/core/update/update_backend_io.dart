import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

import '../config/app_config.dart';
import 'update_models.dart';

const _updaterChannel = MethodChannel('com.takhteh.persian_backgammon/updater');

bool get isInAppUpdateSupported => Platform.isAndroid;

Future<Map<String, dynamic>?> fetchDeviceUpdateInfo() async {
  if (!Platform.isAndroid) return null;
  try {
    final res =
        await _updaterChannel.invokeMapMethod<String, dynamic>('getDeviceInfo');
    return res;
  } catch (_) {
    return null;
  }
}

Future<Map<String, dynamic>?> fetchLatestReleaseJson({
  Duration timeout = const Duration(seconds: 5),
}) async {
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final request = await client
        .getUrl(Uri.parse(AppConfig.latestReleaseApiUrl))
        .timeout(timeout);
    request.headers.set(HttpHeaders.userAgentHeader, 'MiniGame-App');
    request.headers
        .set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
    final response = await request.close().timeout(timeout);
    if (response.statusCode != 200) return null;
    final body = await response.transform(utf8.decoder).join().timeout(timeout);
    final decoded = jsonDecode(body);
    return decoded is Map<String, dynamic> ? decoded : null;
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}

Future<String?> _fetchTextFile(
  String url, {
  Duration timeout = const Duration(seconds: 8),
}) async {
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final request = await client.getUrl(Uri.parse(url)).timeout(timeout);
    request.headers.set(HttpHeaders.userAgentHeader, 'MiniGame-App');
    final response = await request.close().timeout(timeout);
    if (response.statusCode != 200) return null;
    return await response.transform(utf8.decoder).join().timeout(timeout);
  } finally {
    client.close(force: true);
  }
}

class _SingleDigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}

/// Downloads [info.apkUrl] into `<cacheDir>/updates/<apkFileName>`, verifies
/// its SHA-256 digest against `checksums.txt` (when attached to the release),
/// and invokes Android's FileProvider package installer.
Future<InstallAttemptResult> downloadAndInstallApk(
  ReleaseUpdateInfo info, {
  required void Function(double progress) onProgress,
  void Function(String phaseMessage)? onPhaseChanged,
}) async {
  final devInfo = await fetchDeviceUpdateInfo();
  final cachePath = devInfo?['cacheDir'] as String?;
  if (cachePath == null || cachePath.isEmpty) {
    throw StateError('مسیر حافظه کش دستگاه در دسترس نیست.');
  }

  // 1. Fetch expected SHA-256 from checksums.txt if published with this release.
  String? expectedSha256;
  if (info.checksumsUrl != null && info.checksumsUrl!.isNotEmpty) {
    onPhaseChanged?.call('در حال دریافت فایل بررسی اصالت (SHA-256)...');
    final checksumsText = await _fetchTextFile(info.checksumsUrl!);
    if (checksumsText == null) {
      throw const ChecksumMismatchException(
        'دریافت فایل checksums.txt برای بررسی اصالت فایل ممکن نشد.',
      );
    }
    final map = ChecksumVerifier.parseChecksumsTxt(checksumsText);
    expectedSha256 = map[info.apkFileName];
    if (expectedSha256 == null) {
      throw const ChecksumMismatchException(
        'هش SHA-256 فایل نصب در checksums.txt یافت نشد. نصب برای امنیت شما متوقف شد.',
      );
    }
  }

  final updatesDir = Directory('$cachePath${Platform.pathSeparator}updates');
  if (!updatesDir.existsSync()) {
    await updatesDir.create(recursive: true);
  }

  // Clean up any older cached APKs before downloading the new one.
  for (final entity in updatesDir.listSync()) {
    if (entity is File && entity.path.toLowerCase().endsWith('.apk')) {
      try {
        entity.deleteSync();
      } catch (_) {}
    }
  }

  final safeName = info.apkFileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
  final targetFile =
      File('${updatesDir.path}${Platform.pathSeparator}$safeName');

  onPhaseChanged?.call('در حال دانلود نسخه جدید...');
  final digestOutput = _SingleDigestSink();
  final hashSink = sha256.startChunkedConversion(digestOutput);

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.getUrl(Uri.parse(info.apkUrl));
    request.headers.set(HttpHeaders.userAgentHeader, 'MiniGame-App');
    final response = await request.close();
    if (response.statusCode != 200) {
      throw HttpException('خطا در دانلود فایل (کد ${response.statusCode})');
    }

    final totalBytes =
        response.contentLength > 0 ? response.contentLength : info.apkSizeBytes;
    var received = 0;
    final sink = targetFile.openWrite();
    try {
      await for (final chunk in response) {
        sink.add(chunk);
        hashSink.add(chunk);
        received += chunk.length;
        if (totalBytes > 0) {
          onProgress((received / totalBytes).clamp(0.0, 1.0));
        }
      }
      await sink.flush();
    } finally {
      await sink.close();
    }
    hashSink.close();
    onProgress(1.0);
  } finally {
    client.close(force: true);
  }

  // 2. Verify SHA-256 before launching Android package installer.
  if (expectedSha256 != null) {
    onPhaseChanged?.call('در حال بررسی اصالت فایل دانلودشده (SHA-256)...');
    final actualSha256 = digestOutput.value?.toString() ?? '';
    if (!ChecksumVerifier.matches(actualSha256, expectedSha256)) {
      try {
        if (targetFile.existsSync()) targetFile.deleteSync();
      } catch (_) {}
      throw const ChecksumMismatchException(
        'خطای امنیتی: هش SHA-256 فایل دانلودشده با نسخه رسمی مطابقت ندارد. نصب لغو شد.',
      );
    }
  }

  return installCachedApk(targetFile.path);
}

/// Invokes Android's package installer on an already downloaded & verified APK.
Future<InstallAttemptResult> installCachedApk(String filePath) async {
  final status = await _updaterChannel.invokeMethod<String>(
    'installApk',
    {'filePath': filePath},
  );
  return InstallAttemptResult(
    status: status ?? 'STARTED',
    filePath: filePath,
  );
}
