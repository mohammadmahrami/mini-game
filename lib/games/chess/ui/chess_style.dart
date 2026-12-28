import 'package:material_ui/material_ui.dart';

/// Visual silhouette style for vector Chess pieces.
enum ChessPieceStyle {
  military('military', 'نظامی', 'Military'),
  classic('classic', 'کلاسیک', 'Classic'),
  modern('modern', 'مدرن', 'Modern'),
  royal('royal', 'سلطنتی', 'Royal');

  const ChessPieceStyle(this.storageKey, this.labelFa, this.labelEn);
  final String storageKey;
  final String labelFa;
  final String labelEn;

  static ChessPieceStyle fromStorageKey(String? raw) {
    for (final s in values) {
      if (s.storageKey == raw) return s;
    }
    return ChessPieceStyle.military;
  }
}

/// Color palette pair for light (White) and dark (Black) Chess pieces.
enum ChessPieceColorSet {
  ivoryEbony(
    storageKey: 'ivory_ebony',
    labelFa: 'عاج و آبنوس',
    labelEn: 'Ivory & Ebony',
    whiteTop: Color(0xFFFFFCF2),
    whiteBottom: Color(0xFFDCD2BC),
    whiteStroke: Color(0xFF3E3122),
    whiteHighlight: Color(0xFFFFFFFF),
    whiteDetail: Color(0xFF6B563E),
    blackTop: Color(0xFF474A52),
    blackBottom: Color(0xFF1A1C20),
    blackStroke: Color(0xFF0A0B0D),
    blackHighlight: Color(0xFF8A909E),
    blackDetail: Color(0xFFD9C398),
  ),
  goldNavy(
    storageKey: 'gold_navy',
    labelFa: 'طلا و لاجورد',
    labelEn: 'Gold & Navy',
    whiteTop: Color(0xFFFFEBA8),
    whiteBottom: Color(0xFFC9922B),
    whiteStroke: Color(0xFF4D3208),
    whiteHighlight: Color(0xFFFFF8DC),
    whiteDetail: Color(0xFF6E470B),
    blackTop: Color(0xFF2B4D8C),
    blackBottom: Color(0xFF102042),
    blackStroke: Color(0xFF070F21),
    blackHighlight: Color(0xFF7CA4E8),
    blackDetail: Color(0xFFF0CB6E),
  ),
  turquoiseBronze(
    storageKey: 'turquoise_bronze',
    labelFa: 'فیروزه و برنز',
    labelEn: 'Turquoise & Bronze',
    whiteTop: Color(0xFF8CE6E0),
    whiteBottom: Color(0xFF1B8C8A),
    whiteStroke: Color(0xFF0B3F40),
    whiteHighlight: Color(0xFFD6FAF8),
    whiteDetail: Color(0xFF0F5252),
    blackTop: Color(0xFF8E5B3C),
    blackBottom: Color(0xFF3E2212),
    blackStroke: Color(0xFF1F1007),
    blackHighlight: Color(0xFFC99672),
    blackDetail: Color(0xFFEBD0A7),
  ),
  silverOnyx(
    storageKey: 'silver_onyx',
    labelFa: 'نقره و انیکس',
    labelEn: 'Silver & Onyx',
    whiteTop: Color(0xFFF5F7FA),
    whiteBottom: Color(0xFFB5BEC9),
    whiteStroke: Color(0xFF2C3440),
    whiteHighlight: Color(0xFFFFFFFF),
    whiteDetail: Color(0xFF4C5766),
    blackTop: Color(0xFF3E4552),
    blackBottom: Color(0xFF111317),
    blackStroke: Color(0xFF050608),
    blackHighlight: Color(0xFF7E899C),
    blackDetail: Color(0xFFCBD5E1),
  ),
  pearlBurgundy(
    storageKey: 'pearl_burgundy',
    labelFa: 'مرمر و شرابی',
    labelEn: 'Pearl & Burgundy',
    whiteTop: Color(0xFFFFF8F5),
    whiteBottom: Color(0xFFE2D0C8),
    whiteStroke: Color(0xFF4F2B28),
    whiteHighlight: Color(0xFFFFFFFF),
    whiteDetail: Color(0xFF7A443F),
    blackTop: Color(0xFF9C2E43),
    blackBottom: Color(0xFF4A0E1B),
    blackStroke: Color(0xFF26050D),
    blackHighlight: Color(0xFFE0778B),
    blackDetail: Color(0xFFF7D5B4),
  );

  const ChessPieceColorSet({
    required this.storageKey,
    required this.labelFa,
    required this.labelEn,
    required this.whiteTop,
    required this.whiteBottom,
    required this.whiteStroke,
    required this.whiteHighlight,
    required this.whiteDetail,
    required this.blackTop,
    required this.blackBottom,
    required this.blackStroke,
    required this.blackHighlight,
    required this.blackDetail,
  });

  final String storageKey;
  final String labelFa;
  final String labelEn;
  final Color whiteTop;
  final Color whiteBottom;
  final Color whiteStroke;
  final Color whiteHighlight;
  final Color whiteDetail;
  final Color blackTop;
  final Color blackBottom;
  final Color blackStroke;
  final Color blackHighlight;
  final Color blackDetail;

  static ChessPieceColorSet fromStorageKey(String? raw) {
    for (final c in values) {
      if (c.storageKey == raw) return c;
    }
    return ChessPieceColorSet.ivoryEbony;
  }
}

/// Modern tournament-inspired board palettes for Chess.
enum ChessBoardTheme {
  classicWalnut(
    storageKey: 'walnut',
    labelFa: 'گردوی کلاسیک',
    labelEn: 'Classic Walnut',
    lightSquare: Color(0xFFEDE0C8),
    darkSquare: Color(0xFFA97B54),
    frameOuter: Color(0xFF4E3422),
    frameInner: Color(0xFF755035),
    frameTrim: Color(0xFFCFA76E),
    coordColor: Color(0xFFE8D5B7),
    selectedColor: Color(0xFF22C55E),
    lastMoveColor: Color(0xFFF4C542),
  ),
  modernEmerald(
    storageKey: 'emerald',
    labelFa: 'زمردی مدرن',
    labelEn: 'Modern Emerald',
    lightSquare: Color(0xFFECEFD8),
    darkSquare: Color(0xFF6F9456),
    frameOuter: Color(0xFF283724),
    frameInner: Color(0xFF3E5238),
    frameTrim: Color(0xFFB7C99E),
    coordColor: Color(0xFFDCE5CE),
    selectedColor: Color(0xFFFACC15),
    lastMoveColor: Color(0xFFEAB308),
  ),
  slatePro(
    storageKey: 'slate',
    labelFa: 'تخته‌سنگی',
    labelEn: 'Slate Pro',
    lightSquare: Color(0xFFE5ECF2),
    darkSquare: Color(0xFF6A839B),
    frameOuter: Color(0xFF25323E),
    frameInner: Color(0xFF3D5062),
    frameTrim: Color(0xFF9FB7CC),
    coordColor: Color(0xFFD6E2EC),
    selectedColor: Color(0xFF10B981),
    lastMoveColor: Color(0xFF38BDF8),
  ),
  persianTurquoise(
    storageKey: 'turquoise',
    labelFa: 'کاشی فیروزه',
    labelEn: 'Persian Turquoise',
    lightSquare: Color(0xFFF2ECE0),
    darkSquare: Color(0xFF4D8F94),
    frameOuter: Color(0xFF1A3A44),
    frameInner: Color(0xFF2A5865),
    frameTrim: Color(0xFFCFB17A),
    coordColor: Color(0xFFE2E8E6),
    selectedColor: Color(0xFF22C55E),
    lastMoveColor: Color(0xFFF5B841),
  ),
  midnightCharcoal(
    storageKey: 'midnight',
    labelFa: 'شامگاهی',
    labelEn: 'Midnight',
    lightSquare: Color(0xFFB8BEC9),
    darkSquare: Color(0xFF4D5563),
    frameOuter: Color(0xFF1B1F27),
    frameInner: Color(0xFF2D3340),
    frameTrim: Color(0xFFD4AF6A),
    coordColor: Color(0xFFC5CCD6),
    selectedColor: Color(0xFF34D399),
    lastMoveColor: Color(0xFFFBBF24),
  );

  const ChessBoardTheme({
    required this.storageKey,
    required this.labelFa,
    required this.labelEn,
    required this.lightSquare,
    required this.darkSquare,
    required this.frameOuter,
    required this.frameInner,
    required this.frameTrim,
    required this.coordColor,
    required this.selectedColor,
    required this.lastMoveColor,
  });

  final String storageKey;
  final String labelFa;
  final String labelEn;
  final Color lightSquare;
  final Color darkSquare;
  final Color frameOuter;
  final Color frameInner;
  final Color frameTrim;
  final Color coordColor;
  final Color selectedColor;
  final Color lastMoveColor;

  static ChessBoardTheme fromStorageKey(String? raw) {
    for (final t in values) {
      if (t.storageKey == raw) return t;
    }
    return ChessBoardTheme.modernEmerald;
  }
}

/// Bundled visual customization for Chess board & pieces.
class ChessVisualSettings {
  const ChessVisualSettings({
    this.pieceStyle = ChessPieceStyle.military,
    this.pieceColorSet = ChessPieceColorSet.ivoryEbony,
    this.boardTheme = ChessBoardTheme.modernEmerald,
  });

  final ChessPieceStyle pieceStyle;
  final ChessPieceColorSet pieceColorSet;
  final ChessBoardTheme boardTheme;

  ChessVisualSettings copyWith({
    ChessPieceStyle? pieceStyle,
    ChessPieceColorSet? pieceColorSet,
    ChessBoardTheme? boardTheme,
  }) =>
      ChessVisualSettings(
        pieceStyle: pieceStyle ?? this.pieceStyle,
        pieceColorSet: pieceColorSet ?? this.pieceColorSet,
        boardTheme: boardTheme ?? this.boardTheme,
      );
}
