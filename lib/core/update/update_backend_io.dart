import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart';

import '../config/app_config.dart';
import 'update_models.dart';

const _updaterChannel = MethodChannel('com.takhteh.persian_backgammon/updater');

const int _parallelConnections = 4;
const int _minParallelSizeBytes = 512 * 1024; // 512 KB
const int _maxReleaseJsonBytes = 512 * 1024; // 512 KB
const int _maxChecksumsBytes = 128 * 1024; // 128 KB
const int _maxApkBytes = 150 * 1024 * 1024; // 150 MB

bool get isInAppUpdateSupported => Platform.isAndroid;

/// Top-level isolate entry point that computes the lowercase SHA-256 hex digest
/// of [filePath] without blocking the Flutter UI isolate.
Future<String> computeFileSha256InIsolate(String filePath) async {
  final file = File(filePath);
  final digest = await sha256.bind(file.openRead()).first;
  return digest.toString();
}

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

Future<String?> _readCappedUtf8(
  HttpClientResponse response, {
  required int maxBytes,
  required Duration timeout,
}) async {
  if (response.contentLength > maxBytes) return null;
  final bytes = <int>[];
  await for (final chunk in response.timeout(timeout)) {
    if (bytes.length + chunk.length > maxBytes) return null;
    bytes.addAll(chunk);
  }
  return utf8.decode(bytes);
}

Future<Map<String, dynamic>?> fetchLatestReleaseJson({
  Duration timeout = const Duration(seconds: 5),
}) async {
  final uri = Uri.tryParse(AppConfig.latestReleaseApiUrl);
  if (!ReleaseUpdateInfo.isTrustedHttpsUrl(uri?.toString())) return null;
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final request = await client.getUrl(uri!).timeout(timeout);
    request.headers.set(HttpHeaders.userAgentHeader, 'MiniGame-App');
    request.headers
        .set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
    final response = await request.close().timeout(timeout);
    if (response.statusCode != 200) return null;
    final body = await _readCappedUtf8(
      response,
      maxBytes: _maxReleaseJsonBytes,
      timeout: timeout,
    );
    if (body == null) return null;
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
  if (!ReleaseUpdateInfo.isTrustedHttpsUrl(url)) return null;
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final request = await client.getUrl(Uri.parse(url)).timeout(timeout);
    request.headers.set(HttpHeaders.userAgentHeader, 'MiniGame-App');
    final response = await request.close().timeout(timeout);
    if (response.statusCode != 200) return null;
    return await _readCappedUtf8(
      response,
      maxBytes: _maxChecksumsBytes,
      timeout: timeout,
    );
  } finally {
    client.close(force: true);
  }
}

class _ProbeResult {
  const _ProbeResult({
    required this.finalUri,
    required this.totalBytes,
    required this.supportsRanges,
  });

  final Uri finalUri;
  final int totalBytes;
  final bool supportsRanges;
}

/// Follows GitHub Release -> CDN redirects manually and probes whether the
/// final CDN URL supports `HTTP Range` requests plus its exact byte length.
Future<_ProbeResult> _probeDownloadTarget(
  HttpClient client,
  Uri initialUri,
  int fallbackTotalBytes,
) async {
  var currentUri = initialUri;
  const maxRedirects = 8;

  for (var hop = 0; hop < maxRedirects; hop++) {
    if (!ReleaseUpdateInfo.isTrustedHttpsUrl(currentUri.toString())) {
      throw const HttpException('Untrusted or non-HTTPS redirect blocked.');
    }
    final req = await client.openUrl('HEAD', currentUri);
    req.followRedirects = false;
    req.headers.set(HttpHeaders.userAgentHeader, 'MiniGame-App');
    req.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
    final res = await req.close();
    await res.drain<void>();

    if (res.isRedirect) {
      final location = res.headers.value(HttpHeaders.locationHeader);
      if (location != null && location.isNotEmpty) {
        final nextUri = currentUri.resolve(location);
        if (!ReleaseUpdateInfo.isTrustedHttpsUrl(nextUri.toString())) {
          throw const HttpException('Redirect to untrusted host blocked.');
        }
        currentUri = nextUri;
        continue;
      }
    }

    if (res.statusCode == 200) {
      final acceptRanges =
          res.headers.value(HttpHeaders.acceptRangesHeader)?.toLowerCase() ??
              '';
      final length =
          res.contentLength > 0 ? res.contentLength : fallbackTotalBytes;
      return _ProbeResult(
        finalUri: currentUri,
        totalBytes: length,
        supportsRanges: acceptRanges.contains('bytes') && length > 0,
      );
    }

    // Some CDNs disallow HEAD (403/405); probe with a 1-byte Range GET instead.
    break;
  }

  try {
    final rangeReq = await client.getUrl(currentUri);
    rangeReq.followRedirects = true;
    rangeReq.headers.set(HttpHeaders.userAgentHeader, 'MiniGame-App');
    rangeReq.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
    rangeReq.headers.set(HttpHeaders.rangeHeader, 'bytes=0-0');
    final rangeRes = await rangeReq.close();
    await rangeRes.drain<void>();
    if (rangeRes.statusCode == 206) {
      final contentRange =
          rangeRes.headers.value(HttpHeaders.contentRangeHeader) ?? '';
      final slashIdx = contentRange.lastIndexOf('/');
      final parsedTotal = slashIdx != -1
          ? int.tryParse(contentRange.substring(slashIdx + 1).trim())
          : null;
      final total = (parsedTotal != null && parsedTotal > 0)
          ? parsedTotal
          : fallbackTotalBytes;
      return _ProbeResult(
        finalUri: currentUri,
        totalBytes: total,
        supportsRanges: total > 0,
      );
    }
  } catch (_) {
    // Fall back to single-stream download.
  }

  return _ProbeResult(
    finalUri: currentUri,
    totalBytes: fallbackTotalBytes,
    supportsRanges: false,
  );
}

/// Downloads [targetUri] in parallel using HTTP Range requests into temp part
/// files and merges them into [targetFile]. Throws on any mismatch so the
/// caller can fall back cleanly to single-stream download.
Future<void> _downloadParallelRanges({
  required HttpClient client,
  required Uri targetUri,
  required int totalBytes,
  required Directory updatesDir,
  required File targetFile,
  required void Function(DownloadProgress progress) onProgress,
}) async {
  final ranges = splitIntoByteRanges(totalBytes, _parallelConnections);
  final partFiles = <File>[
    for (var i = 0; i < ranges.length; i++)
      File('${updatesDir.path}${Platform.pathSeparator}part_$i.tmp'),
  ];

  final throttler = ProgressThrottler();
  final stopwatch = Stopwatch()..start();
  var totalReceived = 0;

  try {
    await Future.wait<void>([
      for (var i = 0; i < ranges.length; i++)
        () async {
          final range = ranges[i];
          final partFile = partFiles[i];
          final req = await client.getUrl(targetUri);
          req.headers.set(HttpHeaders.userAgentHeader, 'MiniGame-App');
          req.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
          req.headers.set(HttpHeaders.rangeHeader, range.headerValue);
          final res = await req.close();
          if (res.statusCode != 206) {
            await res.drain<void>();
            throw HttpException(
              'Range request not honored (HTTP ${res.statusCode})',
            );
          }

          var partBytes = 0;
          final sink = partFile.openWrite();
          try {
            await for (final chunk in res) {
              if (partBytes + chunk.length > range.length) {
                throw HttpException(
                  'Part $i exceeded expected length (${range.length})',
                );
              }
              sink.add(chunk);
              partBytes += chunk.length;
              totalReceived += chunk.length;
              final update = throttler.record(
                receivedBytes: totalReceived,
                totalBytes: totalBytes,
                nowMs: stopwatch.elapsedMilliseconds,
              );
              if (update != null) {
                onProgress(update);
              }
            }
          } finally {
            await sink.close();
          }
          if (partBytes != range.length) {
            throw HttpException(
              'Incomplete part $i: got $partBytes / ${range.length}',
            );
          }
        }(),
    ]);

    // Merge parts sequentially into targetFile using buffered streaming.
    final outSink = targetFile.openWrite();
    try {
      for (final partFile in partFiles) {
        await outSink.addStream(partFile.openRead());
      }
    } finally {
      await outSink.close();
    }

    final finalProgress = throttler.record(
      receivedBytes: totalBytes,
      totalBytes: totalBytes,
      nowMs: stopwatch.elapsedMilliseconds,
      force: true,
    );
    if (finalProgress != null) {
      onProgress(finalProgress);
    }
  } finally {
    for (final partFile in partFiles) {
      try {
        if (partFile.existsSync()) partFile.deleteSync();
      } catch (_) {}
    }
  }
}

/// Buffered single-stream download with `Accept-Encoding: identity` and
/// throttled progress callbacks.
Future<void> _downloadSingleStream({
  required HttpClient client,
  required Uri targetUri,
  required int fallbackTotalBytes,
  required File targetFile,
  required void Function(DownloadProgress progress) onProgress,
}) async {
  if (targetUri.scheme.toLowerCase() != 'https') {
    throw const HttpException('Non-HTTPS download blocked.');
  }
  final request = await client.getUrl(targetUri);
  request.headers.set(HttpHeaders.userAgentHeader, 'MiniGame-App');
  request.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
  final response = await request.close();
  if (response.statusCode != 200) {
    throw HttpException('خطا در دانلود فایل (کد ${response.statusCode})');
  }
  if (response.contentLength > _maxApkBytes) {
    await response.drain<void>();
    throw const HttpException('حجم فایل دانلود بیش از حد مجاز است.');
  }

  final totalBytes =
      response.contentLength > 0 ? response.contentLength : fallbackTotalBytes;
  final throttler = ProgressThrottler();
  final stopwatch = Stopwatch()..start();
  var received = 0;

  final sink = targetFile.openWrite();
  try {
    await for (final chunk in response) {
      if (received + chunk.length > _maxApkBytes) {
        throw const HttpException('حجم فایل دانلود بیش از حد مجاز است.');
      }
      sink.add(chunk);
      received += chunk.length;
      final update = throttler.record(
        receivedBytes: received,
        totalBytes: totalBytes,
        nowMs: stopwatch.elapsedMilliseconds,
      );
      if (update != null) {
        onProgress(update);
      }
    }
  } finally {
    await sink.close();
  }

  final finalProgress = throttler.record(
    receivedBytes: totalBytes > 0 ? totalBytes : received,
    totalBytes: totalBytes > 0 ? totalBytes : received,
    nowMs: stopwatch.elapsedMilliseconds,
    force: true,
  );
  if (finalProgress != null) {
    onProgress(finalProgress);
  }
}

/// Downloads [info.apkUrl] into `<cacheDir>/updates/<apkFileName>` using
/// parallel HTTP Range connections (with automatic single-stream fallback),
/// verifies SHA-256 off the main isolate via [compute], and invokes Android's
/// FileProvider package installer.
Future<InstallAttemptResult> downloadAndInstallApk(
  ReleaseUpdateInfo info, {
  required void Function(DownloadProgress progress) onProgress,
  void Function(String phaseMessage)? onPhaseChanged,
}) async {
  if (!ReleaseUpdateInfo.isTrustedHttpsUrl(info.apkUrl) ||
      !ReleaseUpdateInfo.isSafeApkFileName(info.apkFileName) ||
      info.apkSizeBytes < 0 ||
      info.apkSizeBytes > _maxApkBytes) {
    throw const ChecksumMismatchException(
      'خطای امنیتی: آدرس یا مشخصات فایل آپدیت معتبر نیست.',
    );
  }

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

  // Clean up any older cached APKs or leftover temp parts before downloading.
  for (final entity in updatesDir.listSync()) {
    if (entity is File) {
      final lower = entity.path.toLowerCase();
      if (lower.endsWith('.apk') || lower.endsWith('.tmp')) {
        try {
          entity.deleteSync();
        } catch (_) {}
      }
    }
  }

  final safeName = info.apkFileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
  final targetFile =
      File('${updatesDir.path}${Platform.pathSeparator}$safeName');

  onPhaseChanged?.call('در حال دانلود نسخه جدید...');

  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 12)
    ..maxConnectionsPerHost = _parallelConnections + 2
    ..autoUncompress = false;

  try {
    final initialUri = Uri.parse(info.apkUrl);
    final probe =
        await _probeDownloadTarget(client, initialUri, info.apkSizeBytes);
    if (probe.totalBytes > _maxApkBytes) {
      throw const HttpException('حجم فایل دانلود بیش از حد مجاز است.');
    }

    var downloaded = false;
    if (probe.supportsRanges && probe.totalBytes >= _minParallelSizeBytes) {
      try {
        await _downloadParallelRanges(
          client: client,
          targetUri: probe.finalUri,
          totalBytes: probe.totalBytes,
          updatesDir: updatesDir,
          targetFile: targetFile,
          onProgress: onProgress,
        );
        downloaded = true;
      } catch (_) {
        // Clean partial target and fall back to single-stream download.
        try {
          if (targetFile.existsSync()) targetFile.deleteSync();
        } catch (_) {}
      }
    }

    if (!downloaded) {
      await _downloadSingleStream(
        client: client,
        targetUri: probe.finalUri,
        fallbackTotalBytes: probe.totalBytes,
        targetFile: targetFile,
        onProgress: onProgress,
      );
    }
  } finally {
    client.close(force: true);
  }

  // 2. Verify SHA-256 in a background isolate so UI never freezes at 100%.
  if (expectedSha256 != null) {
    onPhaseChanged?.call('در حال بررسی اصالت فایل دانلودشده (SHA-256)...');
    final actualSha256 = await compute(
      computeFileSha256InIsolate,
      targetFile.path,
    );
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
  final clean = filePath.trim();
  if (clean.isEmpty ||
      clean.contains('..') ||
      !clean.toLowerCase().endsWith('.apk')) {
    throw ArgumentError('Invalid cached APK file path.');
  }
  final status = await _updaterChannel.invokeMethod<String>(
    'installApk',
    {'filePath': clean},
  );
  return InstallAttemptResult(
    status: status ?? 'STARTED',
    filePath: clean,
  );
}
