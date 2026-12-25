import 'package:flutter/services.dart';

import '../storage/prefs_service.dart';

/// Lightweight haptic feedback helper with user preference persistence.
class HapticsService {
  HapticsService._();

  static final HapticsService instance = HapticsService._();

  bool _enabled = true;
  bool get isEnabled => _enabled;

  Future<void> restoreState() async {
    _enabled = await PrefsService.instance.loadHapticsEnabled();
  }

  void setEnabled(bool enabled, {bool persist = true}) {
    _enabled = enabled;
    if (persist) {
      PrefsService.instance.saveHapticsEnabled(enabled);
    }
  }

  void toggle() => setEnabled(!_enabled);

  /// Subtle click for dice roll or button interaction.
  void lightTap() {
    if (!_enabled) return;
    HapticFeedback.lightImpact();
  }

  /// Stronger tap for hits/captures, snake bites, or climbing ladders.
  void impact() {
    if (!_enabled) return;
    HapticFeedback.mediumImpact();
  }

  /// Crisp celebration feedback on winning a match or game.
  void win() {
    if (!_enabled) return;
    HapticFeedback.heavyImpact();
  }
}
