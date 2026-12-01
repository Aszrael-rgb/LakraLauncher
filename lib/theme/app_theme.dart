import 'package:flutter/material.dart';

import 'palette.dart';
import 'typography.dart';

/// Fondo del texto seleccionado.
const _textSelection = Color(0x55FFD100);

/// Tema claro "papel y calle": diálogos de papel con borde de tinta, botones
/// planos con sombra dura y tipografía de cartel en los títulos.
ThemeData buildLakraTheme() {
  const ink = LakraColors.ink;
  final base =
      ColorScheme.fromSeed(
        seedColor: LakraColors.red,
        brightness: Brightness.light,
        surface: LakraColors.paper,
      ).copyWith(
        primary: ink,
        onPrimary: LakraColors.white,
        secondary: LakraColors.red,
        onSurface: ink,
        outline: ink,
      );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: base,
    scaffoldBackgroundColor: Colors.transparent,
    fontFamily: LakraFonts.ui,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: LakraColors.red,
      selectionColor: _textSelection,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: LakraColors.paper,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: ink, width: 2.5),
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      titleTextStyle: const TextStyle(
        fontFamily: LakraFonts.poster,
        fontSize: 24,
        color: ink,
        letterSpacing: 1,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ink,
        foregroundColor: LakraColors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
        textStyle: const TextStyle(
          fontFamily: LakraFonts.poster,
          letterSpacing: 1,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: ink),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        side: const BorderSide(color: ink, width: 1.6),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: ink),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: LakraColors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: ink, width: 1.6),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: ink, width: 1.6),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: LakraColors.red, width: 2.2),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: LakraColors.white,
      selectedColor: LakraColors.yellow,
      side: const BorderSide(color: ink, width: 1.4),
      labelStyle: const TextStyle(color: ink, fontWeight: FontWeight.w700),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: ink,
      contentTextStyle: TextStyle(color: LakraColors.white),
      behavior: SnackBarBehavior.floating,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: ink,
        borderRadius: BorderRadius.circular(2),
      ),
      textStyle: const TextStyle(
        fontFamily: LakraFonts.label,
        color: LakraColors.white,
        fontSize: LakraText.caption,
      ),
    ),
    listTileTheme: const ListTileThemeData(
      selectedColor: LakraColors.red,
      iconColor: ink,
    ),
    switchTheme: SwitchThemeData(
      trackOutlineColor: const WidgetStatePropertyAll(ink),
    ),
  );
}
