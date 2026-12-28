import 'dart:convert';
import 'dart:io';

const int _maxAnnouncementsBytes = 256 * 1024; // 256 KB safety cap

/// Fetches raw `announcements.json` on native platforms (Android/Desktop) with
/// HTTPS enforcement, a size cap, and a short timeout so offline launches are
/// never blocked.
Future<String?> fetchAnnouncementsRaw(
  String url, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme.toLowerCase() != 'https' || uri.host.isEmpty) {
    return null;
  }
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final req = await client.getUrl(uri).timeout(timeout);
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
