import 'dart:convert';
import 'dart:io';

/// Fetches raw `announcements.json` on native platforms (Android/Desktop) with
/// a short timeout so offline launches are never blocked.
Future<String?> fetchAnnouncementsRaw(
  String url, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final req = await client.getUrl(Uri.parse(url)).timeout(timeout);
    req.headers.set(HttpHeaders.userAgentHeader, 'MiniGame-App');
    final res = await req.close().timeout(timeout);
    if (res.statusCode != 200) return null;
    return await res.transform(utf8.decoder).join().timeout(timeout);
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}
