import 'dart:convert';
import 'dart:io';

import '../update/update_models.dart';

const int _maxAnnouncementsBytes = 256 * 1024; // 256 KB safety cap

/// Fetches raw `announcements.json` on native platforms (Android/Desktop) with
/// strict HTTPS + GitHub repo allowlisting, redirect blocking, a size cap, and
/// a short timeout so offline launches are never blocked.
Future<String?> fetchAnnouncementsRaw(
  String url, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  if (!ReleaseUpdateInfo.isTrustedHttpsUrl(url)) return null;
  final uri = Uri.tryParse(url);
  if (uri == null) return null;
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final req = await client.getUrl(uri).timeout(timeout);
    req.followRedirects = false;
    req.headers.set(HttpHeaders.userAgentHeader, 'MiniGame-App');
    final res = await req.close().timeout(timeout);
    if (res.statusCode != 200) return null;
    if (res.contentLength > _maxAnnouncementsBytes) return null;

    final bytes = <int>[];
    await for (final chunk in res.timeout(timeout)) {
      if (bytes.length + chunk.length > _maxAnnouncementsBytes) return null;
      bytes.addAll(chunk);
    }
    return utf8.decode(bytes);
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}
