import 'package:flutter/services.dart';

const _prefsChannel = MethodChannel('com.takhteh.persian_backgammon/prefs');
final Map<String, String> _memoryFallback = {};

Future<String?> readPrefString(String key) async {
  try {
    final result = await _prefsChannel.invokeMethod<String>('getString', {'key': key});
    return result ?? _memoryFallback[key];
  } catch (_) {
    return _memoryFallback[key];
  }
}

Future<void> writePrefString(String key, String value) async {
  _memoryFallback[key] = value;
  try {
    await _prefsChannel.invokeMethod<void>('setString', {
      'key': key,
      'value': value,
    });
  } catch (_) {
    // Fallback already stored in memory (e.g. unit/widget tests).
  }
}
