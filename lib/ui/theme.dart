import 'package:material_ui/material_ui.dart';

import 'board_theme.dart';

ThemeData buildTakhtehTheme(BoardPalette palette) {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: palette.backgroundDeep,
    colorScheme: ColorScheme.dark(
      primary: palette.goldAccent,
      onPrimary: palette.woodDarkest,
      secondary: palette.emeraldHighlight,
      onSecondary: Colors.white,
      surface: palette.woodFrameDark,
      onSurface: palette.textCream,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: palette.goldAccent,
        foregroundColor: palette.woodDarkest,
        disabledBackgroundColor: palette.woodFrameMid.withValues(alpha: 0.55),
        disabledForegroundColor: palette.textMuted.withValues(alpha: 0.55),
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: 0.55),
        textStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );
}
