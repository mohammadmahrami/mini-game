import 'package:flutter/services.dart';

const _soundChannel = MethodChannel('com.takhteh.persian_backgammon/sound');

void playPlatformSound(String soundKey) {
  try {
    _soundChannel.invokeMethod<void>('play', {'type': soundKey}).catchError((_) {});
  } catch (_) {
    // Ignore in unit/widget tests where platform channels are absent.
  }
}
