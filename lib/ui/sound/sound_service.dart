import '../storage/prefs_service.dart';
import 'sound_backend_io.dart'
    if (dart.library.js_interop) 'sound_backend_web.dart' as backend;

/// Game sound effect types for Persian Backgammon ("تخت جمشید").
enum GameSound {
  move('move'),
  dice('dice'),
  hit('hit'),
  bearOff('bearOff'),
  undo('undo'),
  win('win');

  const GameSound(this.key);
  final String key;
}

/// Lightweight, zero-dependency sound manager supporting persisted mute state
/// on both Web (Web Audio API) and Android (SoundPool).
class SoundService {
  SoundService._();

  static final SoundService instance = SoundService._();

  bool _isMuted = false;
  bool get isMuted => _isMuted;

  /// Restores saved mute state from [PrefsService].
  Future<void> restoreMuteState() async {
    _isMuted = await PrefsService.instance.loadIsMuted();
  }

  void toggleMute() {
    setMuted(!_isMuted);
  }

  void setMuted(bool muted, {bool persist = true}) {
    _isMuted = muted;
    if (persist) {
      PrefsService.instance.saveIsMuted(muted);
    }
  }

  void play(GameSound sound) {
    if (_isMuted) return;
    backend.playPlatformSound(sound.key);
  }
}
