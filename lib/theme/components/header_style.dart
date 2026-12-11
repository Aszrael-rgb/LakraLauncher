import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Cabecera: pestañas, búsqueda y resumen.
abstract final class HeaderStyle {
  static Color get accent =>
      LakraColors.accentInk; // subrayado con goteo y resumen
  static Color get text => LakraColors.fg; // pestaña activa y búsqueda
  static Color get tabHover => LakraColors.white;
  static Color get muted => LakraColors.fgDim;
  static Color get line => LakraColors.line;
  static Color get scrim => LakraColors.black; // degradado superior
  static Color get textShadow => LakraColors.black;
  static Color get brandOutline => LakraColors.bgDeep;
}
