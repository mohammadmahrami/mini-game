import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Curated accent color palettes for the Mini Game app shell & Hub.
/// Takht-e Jamshid's 4 native board themes remain independent and unaffected.
enum AppAccentId {
  royalGold('royal_gold', 'طلایی سلطنتی'),
  turquoiseBlue('turquoise_blue', 'آبی فیروزه‌ای'),
  emeraldGreen('emerald_green', 'سبز زمردی'),
  lilacPurple('lilac_purple', 'بنفش یاسی'),
  amberOrange('amber_orange', 'نارنجی کهربایی');

  const AppAccentId(this.storageKey, this.titleFa);

  final String storageKey;
  final String titleFa;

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
    royalGold,
    turquoiseBlue,
    emeraldGreen,
    lilacPurple,
    amberOrange,
  ];

  static AppAccentSpec of(AppAccentId id) {
    switch (id) {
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
  });

  factory AppResolvedColors.from(
    Brightness brightness,
    AppAccentId accentId, {
    bool amoledDark = false,
  }) {
    final spec = AppAccents.of(accentId);
    final isDark = brightness == Brightness.dark;
    if (isDark) {
      if (amoledDark) {
        return AppResolvedColors(
          isDark: true,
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
        );
      }
      return AppResolvedColors(
        isDark: true,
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
        textPrimary: const Color(0xFFF6F1E7),
        textMuted: const Color(0xFFCBBFA9),
        success: const Color(0xFF4CE09B),
        successBg: const Color(0xFF1F9D63).withValues(alpha: 0.24),
        danger: const Color(0xFFEF6457),
      );
    }
    return AppResolvedColors(
      isDark: false,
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
      textPrimary: const Color(0xFF1E1A16),
      textMuted: const Color(0xFF5D534A),
      success: const Color(0xFF0E7A48),
      successBg: const Color(0xFF159457).withValues(alpha: 0.14),
      danger: const Color(0xFFB82E22),
    );
  }

  final bool isDark;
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
      scope?.accentId ?? AppAccentId.royalGold,
      amoledDark: scope?.amoledDark ?? false,
    );
  }

  @override
  bool updateShouldNotify(covariant AppThemeScope oldWidget) =>
      oldWidget.themeMode != themeMode ||
      oldWidget.accentId != accentId ||
      oldWidget.amoledDark != amoledDark;
}
