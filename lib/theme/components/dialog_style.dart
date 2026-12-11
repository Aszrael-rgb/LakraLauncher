import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Diálogos propios (géneros, teclado, edición). El estilo común de botones y
/// campos de texto está en `theme/app_theme.dart`.
abstract final class DialogStyle {
  static Color get background => LakraColors.surface;
  static Color get border => LakraColors.line;
  static Color get title => LakraColors.fg;
  static Color get hint => LakraColors.fgDim;
  static Color get highlight => LakraColors.accentInk; // opción elegida
  static Color get field => LakraColors.surfaceLift;

  // Teclado en pantalla
  static Color get key => LakraColors.surfaceLift;
  static Color get keyLine => LakraColors.line;
  static Color get keySelected => LakraColors.accent;
  static Color get keySelectedInk => LakraColors.onAccent;
  static Color get keyInk => LakraColors.fg;
}
