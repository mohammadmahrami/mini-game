import '../../games/takht_e_jamshid/engine/engine.dart';

/// Per Mini Game v1.8.0 standard, ALL numeric displays use English digits (0-9)
/// in both Persian (RTL) and English (LTR) modes for crisp legibility.
String toPersianDigits(int value) => value.toString();

String playerLabel(Player player, {bool isEn = false}) {
  if (isEn) return player == Player.white ? 'White' : 'Black';
  return player == Player.white ? 'سفید' : 'مشکی';
}

int winTypePoints(WinType winType) {
  switch (winType) {
    case WinType.normal:
      return 1;
    case WinType.gammon:
      return 2;
    case WinType.backgammon:
      return 3;
  }
}

String winTypeTitle(WinType winType, {bool isEn = false}) {
  if (isEn) {
    switch (winType) {
      case WinType.normal:
        return 'Single Win';
      case WinType.gammon:
        return 'Gammon!';
      case WinType.backgammon:
        return 'Backgammon!';
    }
  }
  switch (winType) {
    case WinType.normal:
      return 'برد عادی';
    case WinType.gammon:
      return 'مارس!';
    case WinType.backgammon:
      return 'سگ‌مارس!';
  }
}

String winTypeDescription(WinType winType, {bool isEn = false}) {
  if (isEn) {
    switch (winType) {
      case WinType.normal:
        return 'Opponent bore off at least 1 checker (+1 pt).';
      case WinType.gammon:
        return 'Opponent bore off 0 checkers (+2 pts).';
      case WinType.backgammon:
        return 'Opponent bore off 0 and still had a checker on bar or home (+3 pts).';
    }
  }
  switch (winType) {
    case WinType.normal:
      return 'حریف حداقل یک مهره خارج کرده بود (+1 امتیاز).';
    case WinType.gammon:
      return 'حریف هیچ مهره‌ای خارج نکرده بود (+2 امتیاز).';
    case WinType.backgammon:
      return 'حریف هیچ مهره‌ای خارج نکرد و هنوز روی بار یا در خانه شما مهره داشت (+3 امتیاز).';
  }
}
