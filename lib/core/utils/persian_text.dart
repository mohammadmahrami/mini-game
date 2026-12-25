import '../../games/takht_e_jamshid/engine/engine.dart';

const _persianDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

String toPersianDigits(int value) {
  final raw = value.toString();
  final buffer = StringBuffer();
  for (final codeUnit in raw.codeUnits) {
    if (codeUnit >= 48 && codeUnit <= 57) {
      buffer.write(_persianDigits[codeUnit - 48]);
    } else {
      buffer.writeCharCode(codeUnit);
    }
  }
  return buffer.toString();
}

String playerLabel(Player player) =>
    player == Player.white ? 'سفید' : 'مشکی';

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

String winTypeTitle(WinType winType) {
  switch (winType) {
    case WinType.normal:
      return 'برد عادی';
    case WinType.gammon:
      return 'مارس!';
    case WinType.backgammon:
      return 'سگ‌مارس!';
  }
}

String winTypeDescription(WinType winType) {
  switch (winType) {
    case WinType.normal:
      return 'حریف حداقل یک مهره خارج کرده بود (+۱ امتیاز).';
    case WinType.gammon:
      return 'حریف هیچ مهره‌ای خارج نکرده بود (+۲ امتیاز).';
    case WinType.backgammon:
      return 'حریف هیچ مهره‌ای خارج نکرد و هنوز روی بار یا در خانه شما مهره داشت (+۳ امتیاز).';
  }
}
