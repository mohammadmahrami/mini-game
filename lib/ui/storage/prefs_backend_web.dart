import 'dart:js_interop';

@JS('takhtehPrefsGet')
external JSString? _takhtehPrefsGet(JSString key);

@JS('takhtehPrefsSet')
external void _takhtehPrefsSet(JSString key, JSString value);

Future<String?> readPrefString(String key) async {
  try {
    return _takhtehPrefsGet(key.toJS)?.toDart;
  } catch (_) {
    return null;
  }
}

Future<void> writePrefString(String key, String value) async {
  try {
    _takhtehPrefsSet(key.toJS, value.toJS);
  } catch (_) {}
}
