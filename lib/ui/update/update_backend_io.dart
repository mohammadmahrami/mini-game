import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'update_models.dart';

const _updaterChannel = MethodChannel('com.takhteh.persian_backgammon/updater');

const String kGitHubLatestReleaseUrl =
    'https://api.github.com/repos/mohammadmahrami/takht-e-jamshid/releases/latest';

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
    final request =
        await client.getUrl(Uri.parse(kGitHubLatestReleaseUrl)).timeout(timeout);
    request.headers.set(HttpHeaders.userAgentHeader, 'Takht-e-Jamshid-App');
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

/// Downloads [info.apkUrl] into `<cacheDir>/updates/<apkFileName>` and invokes
/// Android's FileProvider package installer. Returns `"STARTED"`,
/// `"PERMISSION_REQUIRED"`, or throws on failure.
Future<String> downloadAndInstallApk(
  ReleaseUpdateInfo info, {
  required void Function(double progress) onProgress,
}) async {
  final devInfo = await fetchDeviceUpdateInfo();
  final cachePath = devInfo?['cacheDir'] as String?;
  if (cachePath == null || cachePath.isEmpty) {
    throw StateError('مسیر حافظه کش دستگاه در دسترس نیست.');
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
  final targetFile = File('${updatesDir.path}${Platform.pathSeparator}$safeName');

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  try {
    final request = await client.getUrl(Uri.parse(info.apkUrl));
    request.headers.set(HttpHeaders.userAgentHeader, 'Takht-e-Jamshid-App');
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
        received += chunk.length;
        if (totalBytes > 0) {
          onProgress((received / totalBytes).clamp(0.0, 1.0));
        }
      }
      await sink.flush();
    } finally {
      await sink.close();
    }
    onProgress(1.0);
  } finally {
    client.close(force: true);
  }

  final status = await _updaterChannel.invokeMethod<String>(
    'installApk',
    {'filePath': targetFile.path},
  );
  return status ?? 'STARTED';
}
