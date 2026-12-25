import 'dart:js_interop';

@JS('takhtehPlaySound')
external void _takhtehPlaySound(JSString type);

void playPlatformSound(String soundKey) {
  try {
    _takhtehPlaySound(soundKey.toJS);
  } catch (_) {
    // Safely ignore if Web Audio is unavailable.
  }
}
