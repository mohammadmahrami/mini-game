import 'package:material_ui/material_ui.dart';

/// Available visual themes for "تخت جمشید".
enum BoardThemeId {
  classicWood('classic_wood'),
  persianTurquoise('persian_turquoise'),
  persepolisNight('persepolis_night'),
  ghahvekhanehGreen('ghahvekhaneh_green');

  const BoardThemeId(this.storageKey);
  final String storageKey;

  static BoardThemeId fromStorageKey(String? key) {
    for (final id in BoardThemeId.values) {
      if (id.storageKey == key) return id;
    }
    return BoardThemeId.classicWood;
  }
}

/// Customizable high-contrast dice color presets.
enum DiceColorId {
  classic('classic', 'عاجی'),
  rubyRed('ruby_red', 'قرمز'),
  royalBlue('royal_blue', 'آبی'),
  obsidianGold('obsidian_gold', 'مشکی-طلایی');

  const DiceColorId(this.storageKey, this.titleFa);

  final String storageKey;
  final String titleFa;

  static DiceColorId fromStorageKey(String? key) {
    for (final id in values) {
      if (id.storageKey == key) return id;
    }
    return DiceColorId.classic;
  }
}

/// Resolved gradient and pip colors for a die cube.
class DiceColorPalette {
  const DiceColorPalette({
    required this.top,
    required this.mid,
    required this.bottom,
    required this.pipColor,
    required this.onePipColor,
    required this.swatchColor,
  });

  final Color top;
  final Color mid;
  final Color bottom;
  final Color pipColor;
  final Color onePipColor;
  final Color swatchColor;
}

class DiceColors {
  const DiceColors._();

  static DiceColorPalette of(DiceColorId id, BoardPalette theme) {
    switch (id) {
      case DiceColorId.classic:
        return DiceColorPalette(
          top: theme.dieTop,
          mid: theme.dieMid,
          bottom: theme.dieBottom,
          pipColor: theme.diePipColor,
          onePipColor: theme.dieOnePipColor,
          swatchColor: const Color(0xFFF3E7CE),
        );
      case DiceColorId.rubyRed:
        return const DiceColorPalette(
          top: Color(0xFFE84C42),
          mid: Color(0xFFB5211D),
          bottom: Color(0xFF75100D),
          pipColor: Color(0xFFFFFDF8),
          onePipColor: Color(0xFFFFE082),
          swatchColor: Color(0xFFC62828),
        );
      case DiceColorId.royalBlue:
        return const DiceColorPalette(
          top: Color(0xFF428AE0),
          mid: Color(0xFF1C52A8),
          bottom: Color(0xFF0E2F6B),
          pipColor: Color(0xFFFFFFFF),
          onePipColor: Color(0xFFFFE082),
          swatchColor: Color(0xFF1E5BB8),
        );
      case DiceColorId.obsidianGold:
        return const DiceColorPalette(
          top: Color(0xFF444654),
          mid: Color(0xFF1F2028),
          bottom: Color(0xFF0A0B0F),
          pipColor: Color(0xFFFFE394),
          onePipColor: Color(0xFFFFB74D),
          swatchColor: Color(0xFF1F2028),
        );
    }
  }
}

/// Complete color and material palette for a Backgammon theme.
class BoardPalette {
  const BoardPalette({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.backgroundDeep,
    required this.backgroundWarm,
    required this.woodDarkest,
    required this.woodFrameDark,
    required this.woodFrameMid,
    required this.woodFrameHighlight,
    required this.boardSurfaceLight,
    required this.boardSurfaceMid,
    required this.boardSurfaceEdge,
    required this.triangleDarkTop,
    required this.triangleDarkBottom,
    required this.triangleLightTop,
    required this.triangleLightBottom,
    required this.triangleDarkStroke,
    required this.triangleLightStroke,
    required this.goldDark,
    required this.goldAccent,
    required this.goldBright,
    required this.khatamAccent1,
    required this.khatamAccent2,
    required this.khatamIvory,
    required this.emeraldHighlight,
    required this.emeraldBright,
    required this.hitHighlight,
    required this.ivoryHighlight,
    required this.ivoryBase,
    required this.ivoryShadow,
    required this.ivoryRim,
    required this.ebonyHighlight,
    required this.ebonyBase,
    required this.ebonyShadow,
    required this.ebonyRim,
    required this.dieTop,
    required this.dieMid,
    required this.dieBottom,
    required this.diePipColor,
    required this.dieOnePipColor,
    required this.textCream,
    required this.textMuted,
    required this.surfaceGrainDark,
    required this.surfaceGrainLight,
    required this.frameGrainDark,
    required this.frameGrainLight,
  });

  final BoardThemeId id;
  final String title;
  final String shortTitle;

  final Color backgroundDeep;
  final Color backgroundWarm;

  final Color woodDarkest;
  final Color woodFrameDark;
  final Color woodFrameMid;
  final Color woodFrameHighlight;

  final Color boardSurfaceLight;
  final Color boardSurfaceMid;
  final Color boardSurfaceEdge;

  final Color triangleDarkTop;
  final Color triangleDarkBottom;
  final Color triangleLightTop;
  final Color triangleLightBottom;
  final Color triangleDarkStroke;
  final Color triangleLightStroke;

  final Color goldDark;
  final Color goldAccent;
  final Color goldBright;
  final Color khatamAccent1;
  final Color khatamAccent2;
  final Color khatamIvory;

  final Color emeraldHighlight;
  final Color emeraldBright;
  final Color hitHighlight;

  final Color ivoryHighlight;
  final Color ivoryBase;
  final Color ivoryShadow;
  final Color ivoryRim;

  final Color ebonyHighlight;
  final Color ebonyBase;
  final Color ebonyShadow;
  final Color ebonyRim;

  final Color dieTop;
  final Color dieMid;
  final Color dieBottom;
  final Color diePipColor;
  final Color dieOnePipColor;

  final Color textCream;
  final Color textMuted;

  final Color surfaceGrainDark;
  final Color surfaceGrainLight;
  final Color frameGrainDark;
  final Color frameGrainLight;
}

class BoardThemes {
  const BoardThemes._();

  /// ۱) چوب کلاسیک خاتم‌کاری
  static const BoardPalette classicWood = BoardPalette(
    id: BoardThemeId.classicWood,
    title: 'چوب کلاسیک خاتم‌کاری',
    shortTitle: 'چوب خاتم',
    backgroundDeep: Color(0xFF140B06),
    backgroundWarm: Color(0xFF28160C),
    woodDarkest: Color(0xFF241108),
    woodFrameDark: Color(0xFF3C1F10),
    woodFrameMid: Color(0xFF562D17),
    woodFrameHighlight: Color(0xFF703D21),
    boardSurfaceLight: Color(0xFFF0DFBE),
    boardSurfaceMid: Color(0xFFE6CE9F),
    boardSurfaceEdge: Color(0xFFD5B682),
    triangleDarkTop: Color(0xFF6B2D14),
    triangleDarkBottom: Color(0xFF471B0A),
    triangleLightTop: Color(0xFFD8B079),
    triangleLightBottom: Color(0xFFB8884E),
    triangleDarkStroke: Color(0x6BD9A648),
    triangleLightStroke: Color(0x6B3C1F10),
    goldDark: Color(0xFF9E7022),
    goldAccent: Color(0xFFD9A648),
    goldBright: Color(0xFFF7DA8E),
    khatamAccent1: Color(0xFF289691),
    khatamAccent2: Color(0xFF8B251C),
    khatamIvory: Color(0xFFF3E4C6),
    emeraldHighlight: Color(0xFF21A669),
    emeraldBright: Color(0xFF4CE09B),
    hitHighlight: Color(0xFFD94436),
    ivoryHighlight: Color(0xFFFFFFFF),
    ivoryBase: Color(0xFFF2E4C8),
    ivoryShadow: Color(0xFFBFA274),
    ivoryRim: Color(0xFF8C6E45),
    ebonyHighlight: Color(0xFF6B6975),
    ebonyBase: Color(0xFF212026),
    ebonyShadow: Color(0xFF0A090D),
    ebonyRim: Color(0xFF5A5147),
    dieTop: Color(0xFFFFFDF8),
    dieMid: Color(0xFFF3E7CE),
    dieBottom: Color(0xFFD5BF98),
    diePipColor: Color(0xFF241108),
    dieOnePipColor: Color(0xFF8B251C),
    textCream: Color(0xFFF8ECD6),
    textMuted: Color(0xFFD6BC93),
    surfaceGrainDark: Color(0x1E5A2E14),
    surfaceGrainLight: Color(0x1CFFF6E0),
    frameGrainDark: Color(0x281B0B04),
    frameGrainLight: Color(0x12D9A648),
  );

  /// ۲) فیروزه‌ای ایرانی
  static const BoardPalette persianTurquoise = BoardPalette(
    id: BoardThemeId.persianTurquoise,
    title: 'فیروزه‌ای ایرانی',
    shortTitle: 'فیروزه‌ای',
    backgroundDeep: Color(0xFF07191E),
    backgroundWarm: Color(0xFF10333C),
    woodDarkest: Color(0xFF0A2229),
    woodFrameDark: Color(0xFF113944),
    woodFrameMid: Color(0xFF1A5260),
    woodFrameHighlight: Color(0xFF246A7A),
    boardSurfaceLight: Color(0xFFEDF4F2),
    boardSurfaceMid: Color(0xFFDBEAE6),
    boardSurfaceEdge: Color(0xFFC2DCD6),
    triangleDarkTop: Color(0xFF13737C),
    triangleDarkBottom: Color(0xFF0B4E56),
    triangleLightTop: Color(0xFFD8B986),
    triangleLightBottom: Color(0xFFB89259),
    triangleDarkStroke: Color(0x80F0CE7D),
    triangleLightStroke: Color(0x660F3944),
    goldDark: Color(0xFF9C762B),
    goldAccent: Color(0xFFE0B456),
    goldBright: Color(0xFFFBE29A),
    khatamAccent1: Color(0xFF2BC4BE),
    khatamAccent2: Color(0xFF184E77),
    khatamIvory: Color(0xFFF4F8F7),
    emeraldHighlight: Color(0xFF1EA870),
    emeraldBright: Color(0xFF55E8AA),
    hitHighlight: Color(0xFFE04B3E),
    ivoryHighlight: Color(0xFFFFFFFF),
    ivoryBase: Color(0xFFF6F2E9),
    ivoryShadow: Color(0xFFC7C2B4),
    ivoryRim: Color(0xFF7B8E8D),
    ebonyHighlight: Color(0xFF3E6378),
    ebonyBase: Color(0xFF152936),
    ebonyShadow: Color(0xFF08121A),
    ebonyRim: Color(0xFF548899),
    dieTop: Color(0xFFFFFFFF),
    dieMid: Color(0xFFECF3F1),
    dieBottom: Color(0xFFC5D8D4),
    diePipColor: Color(0xFF0D2B33),
    dieOnePipColor: Color(0xFF13737C),
    textCream: Color(0xFFF2FAF8),
    textMuted: Color(0xFFAAD0CC),
    surfaceGrainDark: Color(0x160E4B54),
    surfaceGrainLight: Color(0x1EFFFFFF),
    frameGrainDark: Color(0x24041317),
    frameGrainLight: Color(0x162BC4BE),
  );

  /// ۳) شب تخت جمشید (سنگ تیره و طلایی)
  static const BoardPalette persepolisNight = BoardPalette(
    id: BoardThemeId.persepolisNight,
    title: 'شب تخت جمشید',
    shortTitle: 'شب جمشید',
    backgroundDeep: Color(0xFF0B0C10),
    backgroundWarm: Color(0xFF1A1B22),
    woodDarkest: Color(0xFF111217),
    woodFrameDark: Color(0xFF1E2028),
    woodFrameMid: Color(0xFF2C2E39),
    woodFrameHighlight: Color(0xFF3D3F4C),
    boardSurfaceLight: Color(0xFF383A44),
    boardSurfaceMid: Color(0xFF2C2E37),
    boardSurfaceEdge: Color(0xFF21222A),
    triangleDarkTop: Color(0xFF554A3D),
    triangleDarkBottom: Color(0xFF39322A),
    triangleLightTop: Color(0xFFC99B42),
    triangleLightBottom: Color(0xFF966E24),
    triangleDarkStroke: Color(0x75E8BF68),
    triangleLightStroke: Color(0x75FBE29D),
    goldDark: Color(0xFF9C7220),
    goldAccent: Color(0xFFE3B652),
    goldBright: Color(0xFFFFE394),
    khatamAccent1: Color(0xFFE3B652),
    khatamAccent2: Color(0xFF7D2E25),
    khatamIvory: Color(0xFFF2E6CE),
    emeraldHighlight: Color(0xFF22AE72),
    emeraldBright: Color(0xFF56ECA9),
    hitHighlight: Color(0xFFE64E40),
    ivoryHighlight: Color(0xFFFFFDF5),
    ivoryBase: Color(0xFFF0E1BD),
    ivoryShadow: Color(0xFFB59A66),
    ivoryRim: Color(0xFFD9AE52),
    ebonyHighlight: Color(0xFF5F6170),
    ebonyBase: Color(0xFF1B1C22),
    ebonyShadow: Color(0xFF07070A),
    ebonyRim: Color(0xFFC29B47),
    dieTop: Color(0xFFFFFBF0),
    dieMid: Color(0xFFEEDDBB),
    dieBottom: Color(0xFFC5AE7F),
    diePipColor: Color(0xFF16171C),
    dieOnePipColor: Color(0xFF9E2B22),
    textCream: Color(0xFFFAF1DC),
    textMuted: Color(0xFFC9BEA8),
    surfaceGrainDark: Color(0x260A0B0E),
    surfaceGrainLight: Color(0x14E3B652),
    frameGrainDark: Color(0x30050608),
    frameGrainLight: Color(0x14FFE394),
  );

  /// ۴) سبز نمدی قهوه‌خانه‌ای
  static const BoardPalette ghahvekhanehGreen = BoardPalette(
    id: BoardThemeId.ghahvekhanehGreen,
    title: 'سبز نمدی قهوه‌خانه‌ای',
    shortTitle: 'سبز نمدی',
    backgroundDeep: Color(0xFF0A1912),
    backgroundWarm: Color(0xFF153023),
    woodDarkest: Color(0xFF231309),
    woodFrameDark: Color(0xFF3E2212),
    woodFrameMid: Color(0xFF57311B),
    woodFrameHighlight: Color(0xFF6E3F23),
    boardSurfaceLight: Color(0xFF1D6242),
    boardSurfaceMid: Color(0xFF154E34),
    boardSurfaceEdge: Color(0xFF0E3925),
    triangleDarkTop: Color(0xFF8C2620),
    triangleDarkBottom: Color(0xFF5C1511),
    triangleLightTop: Color(0xFFEAD7B0),
    triangleLightBottom: Color(0xFFC8AF7F),
    triangleDarkStroke: Color(0x70E6BE6C),
    triangleLightStroke: Color(0x6026140A),
    goldDark: Color(0xFFA07424),
    goldAccent: Color(0xFFDDA949),
    goldBright: Color(0xFFF8DD8F),
    khatamAccent1: Color(0xFF278D5C),
    khatamAccent2: Color(0xFF9C2922),
    khatamIvory: Color(0xFFF4E6C8),
    emeraldHighlight: Color(0xFF2AC47E),
    emeraldBright: Color(0xFF6EF5B6),
    hitHighlight: Color(0xFFF05444),
    ivoryHighlight: Color(0xFFFFFFFF),
    ivoryBase: Color(0xFFF4E8CE),
    ivoryShadow: Color(0xFFC2A87B),
    ivoryRim: Color(0xFF8C724A),
    ebonyHighlight: Color(0xFF64666E),
    ebonyBase: Color(0xFF1E1F23),
    ebonyShadow: Color(0xFF09090B),
    ebonyRim: Color(0xFF63584C),
    dieTop: Color(0xFFFFFDF8),
    dieMid: Color(0xFFF4E8D0),
    dieBottom: Color(0xFFD4BE98),
    diePipColor: Color(0xFF1C1008),
    dieOnePipColor: Color(0xFF9C2922),
    textCream: Color(0xFFF7EEDB),
    textMuted: Color(0xFFCBD4C2),
    surfaceGrainDark: Color(0x18072014),
    surfaceGrainLight: Color(0x12A7E8C3),
    frameGrainDark: Color(0x281B0B04),
    frameGrainLight: Color(0x12DDA949),
  );

  static const List<BoardPalette> all = [
    classicWood,
    persianTurquoise,
    persepolisNight,
    ghahvekhanehGreen,
  ];

  static BoardPalette of(BoardThemeId id) {
    switch (id) {
      case BoardThemeId.classicWood:
        return classicWood;
      case BoardThemeId.persianTurquoise:
        return persianTurquoise;
      case BoardThemeId.persepolisNight:
        return persepolisNight;
      case BoardThemeId.ghahvekhanehGreen:
        return ghahvekhanehGreen;
    }
  }
}

/// InheritedWidget providing the active [BoardPalette], [DiceColorId], and
/// switchers to the entire widget tree without prop drilling.
class BoardThemeScope extends InheritedWidget {
  const BoardThemeScope({
    super.key,
    required this.palette,
    required this.onSelectTheme,
    this.diceColorId = DiceColorId.classic,
    this.onSelectDiceColor,
    required super.child,
  });

  final BoardPalette palette;
  final ValueChanged<BoardThemeId> onSelectTheme;
  final DiceColorId diceColorId;
  final ValueChanged<DiceColorId>? onSelectDiceColor;

  static BoardPalette of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<BoardThemeScope>();
    return scope?.palette ?? BoardThemes.classicWood;
  }

  static DiceColorId diceColorOf(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<BoardThemeScope>();
    return scope?.diceColorId ?? DiceColorId.classic;
  }

  static BoardThemeScope? maybeScope(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BoardThemeScope>();

  @override
  bool updateShouldNotify(covariant BoardThemeScope oldWidget) =>
      oldWidget.palette.id != palette.id ||
      oldWidget.diceColorId != diceColorId;
}
