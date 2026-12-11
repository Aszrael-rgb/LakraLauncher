import 'package:flutter/material.dart';

import 'palette.dart';
import 'typography.dart';

/// Tema oscuro con el color de la mascota elegida ([LakraColors.accent]).
ThemeData buildLakraTheme() {
  const fg = LakraColors.fg;
  final accent = LakraColors.accent;
  final line = BorderSide(color: LakraColors.line);
  const brightness = Brightness.dark;
  final base =
      ColorScheme.fromSeed(
        seedColor: accent,
        brightness: brightness,
        surface: LakraColors.surface,
      ).copyWith(
        primary: accent,
        onPrimary: LakraColors.onAccent,
        secondary: accent,
        onSurface: fg,
        outline: LakraColors.line,
      );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: base,
    scaffoldBackgroundColor: LakraColors.transparent,
    fontFamily: LakraFonts.ui,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: accent,
      selectionColor: accent.withValues(alpha: 0.35),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: LakraColors.surface,
      surfaceTintColor: LakraColors.transparent,
      shape: RoundedRectangleBorder(
        side: line,
        borderRadius: BorderRadius.circular(12),
      ),
      titleTextStyle: TextStyle(
        fontFamily: LakraFonts.poster,
        fontWeight: FontWeight.w900,
        fontSize: 28,
        color: fg,
        letterSpacing: 1.2,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: LakraColors.onAccent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(
          fontFamily: LakraFonts.poster,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: fg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: fg,
        side: BorderSide(color: accent.withValues(alpha: 0.6)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: fg),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: LakraColors.surfaceLift,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: line,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: line,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: accent, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: LakraColors.surfaceLift,
      selectedColor: accent,
      side: line,
      labelStyle: TextStyle(color: fg, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: LakraColors.surfaceLift,
      contentTextStyle: TextStyle(color: fg),
      behavior: SnackBarBehavior.floating,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: LakraColors.surfaceLift,
        border: Border.fromBorderSide(line),
      ),
      textStyle: TextStyle(
        fontFamily: LakraFonts.label,
        fontWeight: FontWeight.w600,
        color: fg,
        fontSize: LakraText.caption,
      ),
    ),
    listTileTheme: ListTileThemeData(selectedColor: accent, iconColor: fg),
    switchTheme: SwitchThemeData(
      trackOutlineColor: WidgetStatePropertyAll(fg.withValues(alpha: 0.4)),
    ),
  );
}
