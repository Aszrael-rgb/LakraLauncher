import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Modo Big Picture.
abstract final class BigPictureStyle {
  // Barra superior
  static Color get badgeText => LakraColors.fg;
  static Color get clock => LakraColors.fgDim;
  static Color get pillSelected => LakraColors.accent;
  static Color get pillLine => LakraColors.accent;
  static Color get pillIdle => LakraColors.fgDim;

  // Portada central
  static Color get posterPaper => LakraColors.surface;
  static Color get posterShadow => LakraColors.black;
  static Color get fallbackIcon => LakraColors.fg;

  // Información y pie
  static Color get title => LakraColors.fg;
  static Color get tags => LakraColors.fg;
  static Color get bottomBar => LakraColors.bg;
}
