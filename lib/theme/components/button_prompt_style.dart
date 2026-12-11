import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/palette.dart';

/// Indicaciones de botones del mando y teclas.
abstract final class ButtonPromptStyle {
  static const buttonA = Color(0xFF3FA34D);
  static Color get buttonB => LakraColors.fg;
  static const buttonX = Color(0xFF2F6FD6);
  static Color get buttonY => LakraColors.fg;
  static Color get otherButton => LakraColors.surfaceLift;

  static Color get glyphOnLight => LakraColors.onFg;
  static Color get glyphOnDark => LakraColors.white;

  /// Borde y texto según el fondo en el que se dibujan.
  static Color get onDarkSurface => LakraColors.fgDim;
  static Color get onLightSurface => LakraColors.onFg;
  static Color get outline => LakraColors.fg.withValues(alpha: 0.25);

  // Teclas del teclado (ALT, SPACE…)
  static Color get keyBorder => LakraColors.fg.withValues(alpha: 0.4);
  static Color get keyInk => LakraColors.fg;
}
