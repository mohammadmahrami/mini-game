import 'package:flutter/services.dart';

/// Manages automatic device orientation switching between the Portrait Hub
/// and Landscape games (such as Takht-e Jamshid).
class OrientationService {
  const OrientationService._();

  static Future<void> setPortrait() {
    return SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
    ]);
  }

  static Future<void> setLandscape() {
    return SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }
}
