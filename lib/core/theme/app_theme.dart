import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Curated accent color palettes for the Mini Game app shell & Hub.
/// Takht-e Jamshid's 4 native board themes remain independent and unaffected.
enum AppAccentId {
  liquidBlue('liquid_blue', 'آبی کریستالی', 'Liquid Blue'),
  royalGold('royal_gold', 'طلایی سلطنتی', 'Royal Gold'),
  turquoiseBlue('turquoise_blue', 'آبی فیروزه‌ای', 'Turquoise'),
  emeraldGreen('emerald_green', 'سبز زمردی', 'Emerald'),
  lilacPurple('lilac_purple', 'بنفش یاسی', 'Lilac'),
  amberOrange('amber_orange', 'نارنجی کهربایی', 'Amber');

  const AppAccentId(this.storageKey, this.titleFa, this.titleEn);

  final String storageKey;
  final String titleFa;
  final String titleEn;

  String label({required bool isEn}) => isEn ? titleEn : titleFa;

  static AppAccentId fromStorageKey(String? raw) {
    for (final id in values) {
      if (id.storageKey == raw) return id;
    }
    return AppAccentId.royalGold;
  }
}

/// Converts [ThemeMode] to a stable storage key for [PrefsService].
String themeModeToStorageKey(ThemeMode mode) {
  switch (mode) {
    case ThemeMode.system:
      return 'system';
    case ThemeMode.dark:
      return 'dark';
    case ThemeMode.light:
      return 'light';
  }
}

/// Restores [ThemeMode] from storage, defaulting to [ThemeMode.system].
ThemeMode themeModeFromStorageKey(String? raw) {
  switch (raw) {
    case 'dark':
      return ThemeMode.dark;
    case 'light':
      return ThemeMode.light;
    case 'system':
    default:
      return ThemeMode.system;
  }
}

String themeModeTitleFa(ThemeMode mode) {
  switch (mode) {
    case ThemeMode.system:
      return 'سیستم';
    case ThemeMode.dark:
      return 'تاریک';
    case ThemeMode.light:
      return 'روشن';
  }
}

/// Raw color seeds for an [AppAccentId] across both dark and light modes.
class AppAccentSpec {
  const AppAccentSpec({
    required this.id,
    required this.swatch,
    required this.darkPrimary,
    required this.darkPrimaryBright,
    required this.darkOnPrimary,
    required this.lightPrimary,
    required this.lightPrimaryDeep,
    required this.lightOnPrimary,
    required this.darkBgTop,
    required this.darkBgBottom,
    required this.darkSurface,
    required this.darkSurfaceElevated,
    required this.lightBgTop,
    required this.lightBgBottom,
    required this.lightSurface,
    required this.lightSurfaceElevated,
  });

  final AppAccentId id;
  final Color swatch;

  final Color darkPrimary;
  final Color darkPrimaryBright;
  final Color darkOnPrimary;

  final Color lightPrimary;
  final Color lightPrimaryDeep;
  final Color lightOnPrimary;

  final Color darkBgTop;
  final Color darkBgBottom;
  final Color darkSurface;
  final Color darkSurfaceElevated;

  final Color lightBgTop;
  final Color lightBgBottom;
  final Color lightSurface;
  final Color lightSurfaceElevated;
}

class AppAccents {
  const AppAccents._();

  /// Reference iOS-style crystal ice-blue & electric cobalt Liquid Glass palette.
  static const AppAccentSpec liquidBlue = AppAccentSpec(
    id: AppAccentId.liquidBlue,
    swatch: Color(0xFF1A6EFF),
    darkPrimary: Color(0xFF1E6BFF),
    darkPrimaryBright: Color(0xFFA8D4FF),
    darkOnPrimary: Color(0xFFFFFFFF),
    lightPrimary: Color(0xFF0B52D6),
    lightPrimaryDeep: Color(0xFF07348A),
    lightOnPrimary: Color(0xFFFFFFFF),
    darkBgTop: Color(0xFF071530),
    darkBgBottom: Color(0xFF030A1A),
    darkSurface: Color(0xFF0B1C3D),
    darkSurfaceElevated: Color(0xFF122854),
    lightBgTop: Color(0xFFEEF4FF),
    lightBgBottom: Color(0xFFCBDDFF),
    lightSurface: Color(0xFFFFFFFF),
    lightSurfaceElevated: Color(0xFFE6EEFF),
  );

  static const AppAccentSpec royalGold = AppAccentSpec(
    id: AppAccentId.royalGold,
    swatch: Color(0xFFD9A648),
    darkPrimary: Color(0xFFD9A648),
    darkPrimaryBright: Color(0xFFF7DA8E),
    darkOnPrimary: Color(0xFF241108),
    lightPrimary: Color(0xFFA8741A),
    lightPrimaryDeep: Color(0xFF7D530D),
    lightOnPrimary: Color(0xFFFFFFFF),
    darkBgTop: Color(0xFF28160C),
    darkBgBottom: Color(0xFF120A05),
    darkSurface: Color(0xFF24150D),
    darkSurfaceElevated: Color(0xFF362013),
    lightBgTop: Color(0xFFFCF7EC),
    lightBgBottom: Color(0xFFF0E4CE),
    lightSurface: Color(0xFFFFFFFF),
    lightSurfaceElevated: Color(0xFFF6EFE0),
  );

  static const AppAccentSpec turquoiseBlue = AppAccentSpec(
    id: AppAccentId.turquoiseBlue,
    swatch: Color(0xFF1DA4AE),
    darkPrimary: Color(0xFF26B8C4),
    darkPrimaryBright: Color(0xFF8CECF2),
    darkOnPrimary: Color(0xFF052026),
    lightPrimary: Color(0xFF0E7480),
    lightPrimaryDeep: Color(0xFF0A545E),
    lightOnPrimary: Color(0xFFFFFFFF),
    darkBgTop: Color(0xFF0F2D36),
    darkBgBottom: Color(0xFF07171C),
    darkSurface: Color(0xFF0D252E),
    darkSurfaceElevated: Color(0xFF153742),
    lightBgTop: Color(0xFFF0F9FA),
    lightBgBottom: Color(0xFFDCF0F2),
    lightSurface: Color(0xFFFFFFFF),
    lightSurfaceElevated: Color(0xFFE7F5F6),
  );

  static const AppAccentSpec emeraldGreen = AppAccentSpec(
    id: AppAccentId.emeraldGreen,
    swatch: Color(0xFF21A669),
    darkPrimary: Color(0xFF2CC47E),
    darkPrimaryBright: Color(0xFF8FF5C5),
    darkOnPrimary: Color(0xFF072315),
    lightPrimary: Color(0xFF157A4B),
    lightPrimaryDeep: Color(0xFF0E5A36),
    lightOnPrimary: Color(0xFFFFFFFF),
    darkBgTop: Color(0xFF112C20),
    darkBgBottom: Color(0xFF081710),
    darkSurface: Color(0xFF0F251B),
    darkSurfaceElevated: Color(0xFF183829),
    lightBgTop: Color(0xFFF1FAF5),
    lightBgBottom: Color(0xFFDCEEE4),
    lightSurface: Color(0xFFFFFFFF),
    lightSurfaceElevated: Color(0xFFE7F5ED),
  );

  static const AppAccentSpec lilacPurple = AppAccentSpec(
    id: AppAccentId.lilacPurple,
    swatch: Color(0xFF8E6FE0),
    darkPrimary: Color(0xFFA78BFA),
    darkPrimaryBright: Color(0xFFDDD1FF),
    darkOnPrimary: Color(0xFF1E1242),
    lightPrimary: Color(0xFF6B46C1),
    lightPrimaryDeep: Color(0xFF4F2F99),
    lightOnPrimary: Color(0xFFFFFFFF),
    darkBgTop: Color(0xFF211838),
    darkBgBottom: Color(0xFF100B1C),
    darkSurface: Color(0xFF1B142E),
    darkSurfaceElevated: Color(0xFF281F42),
    lightBgTop: Color(0xFFF7F4FC),
    lightBgBottom: Color(0xFFEBE3F7),
    lightSurface: Color(0xFFFFFFFF),
    lightSurfaceElevated: Color(0xFFF1ECF9),
  );

  static const AppAccentSpec amberOrange = AppAccentSpec(
    id: AppAccentId.amberOrange,
    swatch: Color(0xFFE07A2B),
    darkPrimary: Color(0xFFF29346),
    darkPrimaryBright: Color(0xFFFFD0A3),
    darkOnPrimary: Color(0xFF2B1404),
    lightPrimary: Color(0xFFC25B12),
    lightPrimaryDeep: Color(0xFF8F4008),
    lightOnPrimary: Color(0xFFFFFFFF),
    darkBgTop: Color(0xFF2D1B0F),
    darkBgBottom: Color(0xFF150C06),
    darkSurface: Color(0xFF24160D),
    darkSurfaceElevated: Color(0xFF362114),
    lightBgTop: Color(0xFFFFF7F0),
    lightBgBottom: Color(0xFFF7E5D5),
    lightSurface: Color(0xFFFFFFFF),
    lightSurfaceElevated: Color(0xFFFBF0E6),
  );

  static const List<AppAccentSpec> all = [
    liquidBlue,
    royalGold,
    turquoiseBlue,
    emeraldGreen,
    lilacPurple,
    amberOrange,
  ];

  static AppAccentSpec of(AppAccentId id) {
    switch (id) {
      case AppAccentId.liquidBlue:
        return liquidBlue;
      case AppAccentId.royalGold:
        return royalGold;
      case AppAccentId.turquoiseBlue:
        return turquoiseBlue;
      case AppAccentId.emeraldGreen:
        return emeraldGreen;
      case AppAccentId.lilacPurple:
        return lilacPurple;
      case AppAccentId.amberOrange:
        return amberOrange;
    }
  }
}

/// Resolved, high-contrast color tokens for the current [Brightness] + [AppAccentId].
class AppResolvedColors {
  const AppResolvedColors({
    required this.isDark,
    required this.accentId,
    required this.accent,
    required this.accentStrong,
    required this.onAccent,
    required this.bgTop,
    required this.bgBottom,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceMuted,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textMuted,
    required this.success,
    required this.successBg,
    required this.danger,
    required this.ribbonDeep,
    required this.ribbonMid,
    required this.ribbonBright,
    required this.ribbonIridescent,
    required this.isAmoled,
  });

  factory AppResolvedColors.from(
    Brightness brightness,
    AppAccentId accentId, {
    bool amoledDark = false,
  }) {
    final spec = AppAccents.of(accentId);
    final isDark = brightness == Brightness.dark;
    final ribbon = _ribbonPalette(accentId, isDark: isDark);
    if (isDark) {
      if (amoledDark) {
        return AppResolvedColors(
          isDark: true,
          accentId: accentId,
          accent: spec.darkPrimary,
          accentStrong: spec.darkPrimaryBright,
          onAccent: spec.darkOnPrimary,
          bgTop: const Color(0xFF070709),
          bgBottom: const Color(0xFF000000),
          surface: const Color(0xFF0D0D10),
          surfaceElevated: const Color(0xFF18181D),
          surfaceMuted: const Color(0xFF121216),
          border: spec.darkPrimary.withValues(alpha: 0.34),
          borderStrong: spec.darkPrimaryBright.withValues(alpha: 0.72),
          textPrimary: const Color(0xFFF5F5F7),
          textMuted: const Color(0xFFB4B4BE),
          success: const Color(0xFF4CE09B),
          successBg: const Color(0xFF1F9D63).withValues(alpha: 0.24),
          danger: const Color(0xFFEF6457),
          ribbonDeep: ribbon.$1,
          ribbonMid: ribbon.$2,
          ribbonBright: ribbon.$3,
          ribbonIridescent: ribbon.$4,
          isAmoled: true,
        );
      }
      return AppResolvedColors(
        isDark: true,
        accentId: accentId,
        accent: spec.darkPrimary,
        accentStrong: spec.darkPrimaryBright,
        onAccent: spec.darkOnPrimary,
        bgTop: spec.darkBgTop,
        bgBottom: spec.darkBgBottom,
        surface: spec.darkSurface,
        surfaceElevated: spec.darkSurfaceElevated,
        surfaceMuted: Colors.black.withValues(alpha: 0.28),
        border: spec.darkPrimary.withValues(alpha: 0.35),
        borderStrong: spec.darkPrimaryBright.withValues(alpha: 0.72),
        textPrimary: const Color(0xFFF4F8FF),
        textMuted: const Color(0xFFB7C6DE),
        success: const Color(0xFF4CE09B),
        successBg: const Color(0xFF1F9D63).withValues(alpha: 0.24),
        danger: const Color(0xFFEF6457),
        ribbonDeep: ribbon.$1,
        ribbonMid: ribbon.$2,
        ribbonBright: ribbon.$3,
        ribbonIridescent: ribbon.$4,
        isAmoled: false,
      );
    }
    final isLiquidBlue = accentId == AppAccentId.liquidBlue;
    return AppResolvedColors(
      isDark: false,
      accentId: accentId,
      accent: spec.lightPrimary,
      accentStrong: spec.lightPrimaryDeep,
      onAccent: spec.lightOnPrimary,
      bgTop: spec.lightBgTop,
      bgBottom: spec.lightBgBottom,
      surface: spec.lightSurface,
      surfaceElevated: spec.lightSurfaceElevated,
      surfaceMuted: spec.lightPrimary.withValues(alpha: 0.08),
      border: spec.lightPrimary.withValues(alpha: 0.22),
      borderStrong: spec.lightPrimary.withValues(alpha: 0.58),
      textPrimary:
          isLiquidBlue ? const Color(0xFF0A1D42) : const Color(0xFF1E1A16),
      textMuted:
          isLiquidBlue ? const Color(0xFF3E557F) : const Color(0xFF5D534A),
      success: const Color(0xFF0E7A48),
      successBg: const Color(0xFF159457).withValues(alpha: 0.14),
      danger: const Color(0xFFB82E22),
      ribbonDeep: ribbon.$1,
      ribbonMid: ribbon.$2,
      ribbonBright: ribbon.$3,
      ribbonIridescent: ribbon.$4,
      isAmoled: false,
    );
  }

  static (Color, Color, Color, Color) _ribbonPalette(
    AppAccentId id, {
    required bool isDark,
  }) {
    switch (id) {
      case AppAccentId.liquidBlue:
        return isDark
            ? (
                const Color(0xFF0938B8),
                const Color(0xFF1B74FF),
                const Color(0xFF7CD0FF),
                const Color(0xFFAA7BFF),
              )
            : (
                const Color(0xFF003CC7),
                const Color(0xFF1C75FF),
                const Color(0xFF8BD0FF),
                const Color(0xFFE07AA4),
              );
      case AppAccentId.royalGold:
        return isDark
            ? (
                const Color(0xFF7A4B0E),
                const Color(0xFFD99A2E),
                const Color(0xFFFFE096),
                const Color(0xFFCC6848),
              )
            : (
                const Color(0xFFB57214),
                const Color(0xFFE2A83B),
                const Color(0xFFFFE6A8),
                const Color(0xFFE07F65),
              );
      case AppAccentId.turquoiseBlue:
        return isDark
            ? (
                const Color(0xFF085C6B),
                const Color(0xFF1CB9C9),
                const Color(0xFF8EF4F8),
                const Color(0xFF5C8CFF),
              )
            : (
                const Color(0xFF097B8C),
                const Color(0xFF28C3D4),
                const Color(0xFF9DF7FF),
                const Color(0xFF6B99FF),
              );
      case AppAccentId.emeraldGreen:
        return isDark
            ? (
                const Color(0xFF095936),
                const Color(0xFF22B874),
                const Color(0xFF92F7C6),
                const Color(0xFF3FA8C9),
              )
            : (
                const Color(0xFF0D7A4B),
                const Color(0xFF2DC982),
                const Color(0xFFA0FAD0),
                const Color(0xFF4BBAD9),
              );
      case AppAccentId.lilacPurple:
        return isDark
            ? (
                const Color(0xFF452499),
                const Color(0xFF8C63F5),
                const Color(0xFFD8C6FF),
                const Color(0xFFE073BA),
              )
            : (
                const Color(0xFF5A36B8),
                const Color(0xFF9772FA),
                const Color(0xFFE0D2FF),
                const Color(0xFFE882C4),
              );
      case AppAccentId.amberOrange:
        return isDark
            ? (
                const Color(0xFF8A3808),
                const Color(0xFFEB8432),
                const Color(0xFFFFCE9B),
                const Color(0xFFE05E7C),
              )
            : (
                const Color(0xFFC2520D),
                const Color(0xFFF49542),
                const Color(0xFFFFD8B0),
                const Color(0xFFE86F89),
              );
    }
  }

  final bool isDark;
  final bool isAmoled;
  final AppAccentId accentId;
  final Color accent;
  final Color accentStrong;
  final Color onAccent;
  final Color bgTop;
  final Color bgBottom;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceMuted;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textMuted;
  final Color success;
  final Color successBg;
  final Color danger;
  final Color ribbonDeep;
  final Color ribbonMid;
  final Color ribbonBright;
  final Color ribbonIridescent;
}

/// Builds a crisp Material 3 [ThemeData] with [kPersianFontFamily] (Vazirmatn)
/// for either [Brightness.light] or [Brightness.dark] and any [AppAccentId].
/// When [amoledDark] is true and [brightness] is dark, pure-black neutral
/// surfaces are used for AMOLED displays.
ThemeData buildAppTheme(
  Brightness brightness,
  AppAccentId accentId, {
  bool amoledDark = false,
}) {
  final c = AppResolvedColors.from(
    brightness,
    accentId,
    amoledDark: amoledDark,
  );
  final base =
      brightness == Brightness.dark ? ThemeData.dark() : ThemeData.light();
  final textTheme = base.textTheme.apply(
    fontFamily: kPersianFontFamily,
    bodyColor: c.textPrimary,
    displayColor: c.accentStrong,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: kPersianFontFamily,
    scaffoldBackgroundColor: c.bgBottom,
    textTheme: textTheme,
    colorScheme: brightness == Brightness.dark
        ? ColorScheme.dark(
            primary: c.accent,
            onPrimary: c.onAccent,
            secondary: c.success,
            onSecondary: Colors.white,
            surface: c.surface,
            onSurface: c.textPrimary,
            error: c.danger,
          )
        : ColorScheme.light(
            primary: c.accent,
            onPrimary: c.onAccent,
            secondary: c.success,
            onSecondary: Colors.white,
            surface: c.surface,
            onSurface: c.textPrimary,
            error: c.danger,
          ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        disabledBackgroundColor: c.surfaceElevated.withValues(alpha: 0.6),
        disabledForegroundColor: c.textMuted.withValues(alpha: 0.6),
        elevation: c.isDark ? 4 : 2,
        shadowColor: Colors.black.withValues(alpha: c.isDark ? 0.5 : 0.18),
        textStyle: const TextStyle(
          fontFamily: kPersianFontFamily,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );
}

/// InheritedWidget providing global Mini Game appearance ([ThemeMode],
/// [AppAccentId], and [amoledDark]) to the Hub, settings sheet, and dialogs.
class AppThemeScope extends InheritedWidget {
  const AppThemeScope({
    super.key,
    required this.themeMode,
    required this.accentId,
    required this.amoledDark,
    required this.onSelectThemeMode,
    required this.onSelectAccent,
    required this.onToggleAmoledDark,
    required super.child,
  });

  final ThemeMode themeMode;
  final AppAccentId accentId;
  final bool amoledDark;
  final ValueChanged<ThemeMode> onSelectThemeMode;
  final ValueChanged<AppAccentId> onSelectAccent;
  final ValueChanged<bool> onToggleAmoledDark;

  static AppThemeScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppThemeScope>();

  /// Resolves the active [AppResolvedColors] for the current [BuildContext],
  /// honoring `Theme.of(context).brightness` and [amoledDark].
  static AppResolvedColors colorsOf(BuildContext context) {
    final scope = maybeOf(context);
    final brightness = Theme.of(context).brightness;
    return AppResolvedColors.from(
      brightness,
      scope?.accentId ?? AppAccentId.liquidBlue,
      amoledDark: scope?.amoledDark ?? false,
    );
  }

  @override
  bool updateShouldNotify(covariant AppThemeScope oldWidget) =>
      oldWidget.themeMode != themeMode ||
      oldWidget.accentId != accentId ||
      oldWidget.amoledDark != amoledDark;
}
